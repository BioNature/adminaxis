package auth

import (
	"context"
	"errors"
	"log/slog"
	"net/http"

	connect "connectrpc.com/connect/v2"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/password"
	"github.com/BioNature/adminaxis/backend/internal/users"
)

// Service implements AuthService.
type Service struct {
	sessions *Sessions
	dir      directory.Directory
	log      *slog.Logger
}

var _ adminaxisv1connect.AuthServiceHandler = (*Service)(nil)

// NewService returns an AuthService.
func NewService(sessions *Sessions, dir directory.Directory, log *slog.Logger) *Service {
	return &Service{sessions: sessions, dir: dir, log: log}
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
	user, err := s.dir.GetUser(ctx, req.GetUsername())
	switch {
	case errors.Is(err, directory.ErrNotFound):
		password.VerifyDummy(req.GetPassword()) // same timing as a real check
		s.log.WarnContext(ctx, "login failed", "user", req.GetUsername(), "reason", "unknown user")
		return nil, errBadCredentials()
	case err != nil:
		s.log.ErrorContext(ctx, "directory lookup failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "user directory unavailable")
	}
	ok, err := password.Verify(req.GetPassword(), user.PasswordHash)
	if err != nil {
		s.log.ErrorContext(ctx, "stored password hash is malformed", "user", user.Username, "err", err)
		return nil, errBadCredentials()
	}
	if !ok {
		s.log.WarnContext(ctx, "login failed", "user", user.Username, "reason", "wrong password")
		return nil, errBadCredentials()
	}

	token, expires, err := s.sessions.Create(user.Username)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, "could not create session").WithCause(err)
	}
	if info, ok := connect.CallInfoForServerContext(ctx); ok {
		info.ResponseHeader().Add("Set-Cookie", sessionCookie(token, int(s.sessions.ttl.Seconds())))
	}
	s.log.InfoContext(ctx, "login", "user", user.Username)
	return &adminaxisv1.LoginResponse{
		SessionToken: token,
		ExpireTime:   timestamppb.New(expires),
		User:         users.ToProto(user),
	}, nil
}

func (s *Service) Logout(ctx context.Context, _ *adminaxisv1.LogoutRequest) (*adminaxisv1.LogoutResponse, error) {
	p, ok := PrincipalFromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
	}
	s.sessions.Delete(p.Token)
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
	return &adminaxisv1.WhoAmIResponse{User: users.ToProto(p.User)}, nil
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
