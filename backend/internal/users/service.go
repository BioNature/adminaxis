// Package users implements adminaxis.v1.UserService on top of a
// directory.Directory. Authorization is done by the auth interceptor, not
// here.
package users

import (
	"context"
	"errors"
	"log/slog"
	"net/mail"
	"regexp"
	"time"

	connect "connectrpc.com/connect/v2"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
	"github.com/BioNature/adminaxis/backend/internal/password"
)

// usernameRE matches valid usernames: they must also be valid LDAP uid values
// and Kubernetes-friendly names later on.
var usernameRE = regexp.MustCompile(`^[a-z][a-z0-9._-]{0,31}$`)

// Service implements UserService.
type Service struct {
	dir      directory.Directory
	settings *dirsettings.Store
	log      *slog.Logger
	now      func() time.Time
}

var _ adminaxisv1connect.UserServiceHandler = (*Service)(nil)

// NewService returns a UserService backed by dir.
func NewService(dir directory.Directory, settings *dirsettings.Store, log *slog.Logger) *Service {
	return &Service{dir: dir, settings: settings, log: log, now: time.Now}
}

// requireManagedHere refuses changes to accounts kept in an external
// directory (modes 2 and 3 read people only, without copies).
func (s *Service) requireManagedHere() error {
	if s.settings.Get().Mode != dirsettings.Internal {
		return connect.NewError(connect.CodeFailedPrecondition,
			"accounts are managed in the external directory, not in AdminAxis")
	}
	return nil
}

func validateRoles(roles []string) error {
	for _, r := range roles {
		if !directory.IsKnownRole(r) {
			return connect.Errorf(connect.CodeInvalidArgument, "unknown role %q (known: %v)", r, directory.KnownRoles)
		}
	}
	return nil
}

func (s *Service) ListUsers(ctx context.Context, _ *adminaxisv1.ListUsersRequest) (*adminaxisv1.ListUsersResponse, error) {
	list, err := s.dir.ListUsers(ctx)
	if err != nil {
		s.log.ErrorContext(ctx, "list users failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "user directory unavailable")
	}
	res := &adminaxisv1.ListUsersResponse{Users: make([]*adminaxisv1.User, 0, len(list))}
	for _, u := range list {
		res.Users = append(res.Users, ToProto(u))
	}
	return res, nil
}

func (s *Service) GetUser(ctx context.Context, req *adminaxisv1.GetUserRequest) (*adminaxisv1.GetUserResponse, error) {
	if req.GetUsername() == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, "username is required")
	}
	u, err := s.dir.GetUser(ctx, req.GetUsername())
	if errors.Is(err, directory.ErrNotFound) {
		return nil, connect.Errorf(connect.CodeNotFound, "user %q not found", req.GetUsername())
	}
	if err != nil {
		s.log.ErrorContext(ctx, "get user failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "user directory unavailable")
	}
	return &adminaxisv1.GetUserResponse{User: ToProto(u)}, nil
}

func (s *Service) CreateUser(ctx context.Context, req *adminaxisv1.CreateUserRequest) (*adminaxisv1.CreateUserResponse, error) {
	if err := s.requireManagedHere(); err != nil {
		return nil, err
	}
	if err := validateRoles(req.GetRoles()); err != nil {
		return nil, err
	}
	if !usernameRE.MatchString(req.GetUsername()) {
		return nil, connect.NewError(connect.CodeInvalidArgument,
			"username must start with a lowercase letter and contain only a-z, 0-9, '.', '_' or '-' (max 32 characters)")
	}
	if req.GetEmail() != "" {
		if _, err := mail.ParseAddress(req.GetEmail()); err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, "email is not a valid address")
		}
	}
	if len([]rune(req.GetPassword())) < password.MinLength {
		return nil, connect.Errorf(connect.CodeInvalidArgument, "password must have at least %d characters", password.MinLength)
	}
	hash, err := password.Hash(req.GetPassword())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, "could not hash password").WithCause(err)
	}
	u := directory.User{
		Username:     req.GetUsername(),
		DisplayName:  req.GetDisplayName(),
		Email:        req.GetEmail(),
		PasswordHash: hash,
		Roles:        req.GetRoles(),
		CreatedAt:    s.now().UTC(),
	}
	err = s.dir.CreateUser(ctx, u)
	if errors.Is(err, directory.ErrAlreadyExists) {
		return nil, connect.Errorf(connect.CodeAlreadyExists, "user %q already exists", u.Username)
	}
	if err != nil {
		s.log.ErrorContext(ctx, "create user failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "user directory unavailable")
	}
	s.log.InfoContext(ctx, "user created", "user", u.Username, "roles", u.Roles)
	created, err := s.dir.GetUser(ctx, u.Username)
	if err != nil {
		created = u // created, but could not be read back: answer with what we sent
	}
	return &adminaxisv1.CreateUserResponse{User: ToProto(created)}, nil
}

func (s *Service) UpdateUserRoles(ctx context.Context, req *adminaxisv1.UpdateUserRolesRequest) (*adminaxisv1.UpdateUserRolesResponse, error) {
	if err := s.requireManagedHere(); err != nil {
		return nil, err
	}
	if err := validateRoles(req.GetRoles()); err != nil {
		return nil, err
	}
	u, err := s.dir.GetUser(ctx, req.GetUsername())
	if errors.Is(err, directory.ErrNotFound) {
		return nil, connect.Errorf(connect.CodeNotFound, "user %q not found", req.GetUsername())
	}
	if err != nil {
		s.log.ErrorContext(ctx, "get user failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "user directory unavailable")
	}
	if u.AccountZero {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "account 0 always has every permission; its roles cannot be changed")
	}
	if err := s.dir.SetRoles(ctx, u.Username, req.GetRoles()); err != nil {
		s.log.ErrorContext(ctx, "set roles failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "user directory unavailable")
	}
	u, err = s.dir.GetUser(ctx, u.Username)
	if err != nil {
		return nil, connect.NewError(connect.CodeUnavailable, "user directory unavailable")
	}
	s.log.InfoContext(ctx, "user roles changed", "user", u.Username, "roles", u.Roles)
	return &adminaxisv1.UpdateUserRolesResponse{User: ToProto(u)}, nil
}

// ToProto converts a directory user to its API form. The password hash is
// never included.
func ToProto(u directory.User) *adminaxisv1.User {
	out := &adminaxisv1.User{
		Username:    u.Username,
		DisplayName: u.DisplayName,
		Email:       u.Email,
		Roles:       u.Roles,
		AccountZero: u.AccountZero,
	}
	if !u.CreatedAt.IsZero() {
		out.CreateTime = timestamppb.New(u.CreatedAt)
	}
	return out
}
