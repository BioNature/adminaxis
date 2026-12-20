package auth

import (
	"context"
	"errors"
	"log/slog"
	"net/http"

	connect "connectrpc.com/connect/v2"
	"google.golang.org/protobuf/types/known/durationpb"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/password"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
	"github.com/BioNature/adminaxis/backend/internal/users"
)

// Service implements AuthService.
type Service struct {
	sessions SessionStore
	dir      directory.Directory
	roles    rbac.Store
	state    DirectoryState
	audit    audit.Log
	log      *slog.Logger
}

// DirectoryState tells whether the user directory mode has been chosen.
type DirectoryState interface {
	Configured() bool
}

var _ adminaxisv1connect.AuthServiceHandler = (*Service)(nil)

// NewService returns an AuthService.
func NewService(sessions SessionStore, dir directory.Directory, roles rbac.Store, state DirectoryState, log *slog.Logger) *Service {
	return &Service{sessions: sessions, dir: dir, roles: roles, state: state, log: log}
}

// WithAudit records password changes in the change log.
func (s *Service) WithAudit(a audit.Log) *Service { s.audit = a; return s }

// PasswordChangeRequired is Login's message for a temporary password.
const PasswordChangeRequired = "password_change_required"

// loginRefusal says why a user with a correct password still may not log in,
// or returns nil. The password was right, so naming the reason leaks nothing.
func loginRefusal(u directory.User, access rbac.Access, state DirectoryState) error {
	if !state.Configured() && !u.AccountZero {
		return connect.NewError(connect.CodePermissionDenied, "user directory not configured yet: only account 0 can log in")
	}
	if u.Disabled {
		return connect.NewError(connect.CodePermissionDenied, "account disabled")
	}
	if !access.CanLogIn() {
		return connect.NewError(connect.CodePermissionDenied, "account has no AdminAxis role")
	}
	return nil
}

// errBadCredentials is the same for an unknown user and a wrong password, so
// the response does not reveal which usernames exist.
func errBadCredentials() error {
	return connect.NewError(connect.CodeUnauthenticated, "invalid username or password")
}

func (s *Service) Login(ctx context.Context, req *adminaxisv1.LoginRequest) (*adminaxisv1.LoginResponse, error) {
	if req.GetUsername() == "" || req.GetPassword() == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, "username and password are required")
	}
	user, err := s.dir.Authenticate(ctx, req.GetUsername(), req.GetPassword())
	switch {
	case errors.Is(err, directory.ErrInvalidCredentials):
		s.log.WarnContext(ctx, "login failed", "user", req.GetUsername())
		return nil, errBadCredentials()
	// The external directory checked the password before saying why it
	// still refuses (a locked account is reported regardless, as AD does).
	case errors.Is(err, directory.ErrAccountDisabled):
		s.log.WarnContext(ctx, "login refused", "user", req.GetUsername(), "reason", "disabled")
		return nil, connect.NewError(connect.CodePermissionDenied, "account disabled")
	case errors.Is(err, directory.ErrAccountLocked):
		s.log.WarnContext(ctx, "login refused", "user", req.GetUsername(), "reason", "locked")
		return nil, connect.NewError(connect.CodePermissionDenied, "account locked")
	case errors.Is(err, directory.ErrPasswordMustChange):
		s.log.WarnContext(ctx, "login refused", "user", req.GetUsername(), "reason", "password must change")
		// The password was right: the client asks for a new one
		// (AuthService.ChangePassword) and logs in with it.
		return nil, connect.NewError(connect.CodeFailedPrecondition, PasswordChangeRequired)
	case err != nil:
		s.log.ErrorContext(ctx, "directory unavailable during login", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
	}
	access, err := ResolveAccess(ctx, user, s.roles)
	if err != nil {
		s.log.ErrorContext(ctx, "role store unavailable during login", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "role store unavailable")
	}
	if err := loginRefusal(user, access, s.state); err != nil {
		s.log.WarnContext(ctx, "login refused", "user", user.Username, "reason", err.Error())
		return nil, err
	}

	token, expires, err := s.sessions.Create(ctx, user.Username)
	if err != nil {
		s.log.ErrorContext(ctx, "could not create session", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "session store unavailable")
	}
	if info, ok := connect.CallInfoForServerContext(ctx); ok {
		info.ResponseHeader().Add("Set-Cookie", sessionCookie(token, int(s.sessions.TTL().Seconds())))
	}
	s.log.InfoContext(ctx, "login", "user", user.Username, "roles", access.Roles)
	return &adminaxisv1.LoginResponse{
		SessionToken: token,
		ExpireTime:   timestamppb.New(expires),
		User:         users.ToProto(user, access),
		Permissions:  access.Permissions(),
	}, nil
}

func (s *Service) Logout(ctx context.Context, _ *adminaxisv1.LogoutRequest) (*adminaxisv1.LogoutResponse, error) {
	p, ok := PrincipalFromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
	}
	if err := s.sessions.Delete(ctx, p.Token); err != nil {
		s.log.ErrorContext(ctx, "could not end session", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "session store unavailable")
	}
	if info, ok := connect.CallInfoForServerContext(ctx); ok {
		info.ResponseHeader().Add("Set-Cookie", sessionCookie("", -1))
	}
	s.log.InfoContext(ctx, "logout", "user", p.User.Username)
	return &adminaxisv1.LogoutResponse{}, nil
}

func (s *Service) WhoAmI(ctx context.Context, _ *adminaxisv1.WhoAmIRequest) (*adminaxisv1.WhoAmIResponse, error) {
	p, ok := PrincipalFromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
	}
	return &adminaxisv1.WhoAmIResponse{User: users.ToProto(p.User, p.Access), Permissions: p.Access.Permissions()}, nil
}

// sessionCookie builds the Set-Cookie value. maxAge < 0 deletes the cookie.
// HttpOnly keeps it away from page scripts, Secure sends it only over TLS,
// SameSite=Strict blocks it on requests started by other sites.
func sessionCookie(token string, maxAge int) string {
	c := &http.Cookie{
		Name:     CookieName,
		Value:    token,
		Path:     "/",
		MaxAge:   maxAge,
		HttpOnly: true,
		Secure:   true,
		SameSite: http.SameSiteStrictMode,
	}
	return c.String()
}

// ChangePassword changes a person's own password. The current password
// proves who it is (it also works for a temporary password, which Login
// refuses), so no session is needed.
func (s *Service) ChangePassword(ctx context.Context, req *adminaxisv1.ChangePasswordRequest) (*adminaxisv1.ChangePasswordResponse, error) {
	name, oldPw, newPw := req.GetUsername(), req.GetCurrentPassword(), req.GetNewPassword()
	if name == "" || oldPw == "" || newPw == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, "username, current and new password are required")
	}
	if newPw == oldPw {
		return nil, connect.NewError(connect.CodeInvalidArgument, "new password must differ from the current one")
	}
	m := directory.AsManager(s.dir)
	policy := passwordPolicy(ctx, m)
	if len([]rune(newPw)) < policy.MinLength {
		return nil, connect.Errorf(connect.CodeInvalidArgument, "password must have at least %d characters", policy.MinLength)
	}
	err := m.ChangePassword(ctx, name, oldPw, newPw)
	switch {
	case err == nil:
	case errors.Is(err, directory.ErrInvalidCredentials), errors.Is(err, directory.ErrNotFound):
		s.log.WarnContext(ctx, "password change failed", "user", name)
		return nil, errBadCredentials()
	case errors.Is(err, directory.ErrAccountDisabled):
		return nil, connect.NewError(connect.CodePermissionDenied, "account disabled")
	case errors.Is(err, directory.ErrAccountLocked):
		return nil, connect.NewError(connect.CodePermissionDenied, "account locked")
	case errors.Is(err, directory.ErrPasswordPolicy):
		return nil, connect.NewError(connect.CodeInvalidArgument, "password does not meet the domain password policy")
	case errors.Is(err, directory.ErrProtected), errors.Is(err, directory.ErrNotManaged):
		return nil, connect.NewError(connect.CodeFailedPrecondition, "this password cannot be changed in AdminAxis")
	case errors.Is(err, directory.ErrNeedsEncryption):
		return nil, connect.NewError(connect.CodeFailedPrecondition, "passwords cannot be set over an unencrypted directory connection (LDAP): switch the connection to LDAPS")
	case errors.Is(err, directory.ErrWriteDenied):
		s.log.ErrorContext(ctx, "password change refused by the directory", "user", name, "err", err)
		return nil, connect.NewError(connect.CodeFailedPrecondition, "the directory refused the change")
	default:
		s.log.ErrorContext(ctx, "password change failed", "user", name, "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
	}
	s.log.InfoContext(ctx, "password changed by its owner", "user", name)
	if s.audit != nil {
		_ = s.audit.Record(ctx, audit.Entry{Actor: name, Action: "user.change_password", Target: name})
	}
	return &adminaxisv1.ChangePasswordResponse{}, nil
}

func passwordPolicy(ctx context.Context, m directory.Manager) directory.PasswordPolicy {
	p, err := m.PasswordPolicy(ctx)
	if err != nil {
		p = directory.PasswordPolicy{}
	}
	p.MinLength = max(p.MinLength, password.MinLength)
	return p
}

func (s *Service) GetPasswordPolicy(ctx context.Context, _ *adminaxisv1.GetPasswordPolicyRequest) (*adminaxisv1.GetPasswordPolicyResponse, error) {
	p := passwordPolicy(ctx, directory.AsManager(s.dir))
	res := &adminaxisv1.GetPasswordPolicyResponse{MinLength: int32(p.MinLength), Complexity: p.Complexity, History: int32(p.History)}
	if p.MinAge > 0 {
		res.MinAge = durationpb.New(p.MinAge)
	}
	return res, nil
}
