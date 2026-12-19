// Package users implements adminaxis.v1.UserService on top of a
// directory.Directory. Permissions are checked by the auth interceptor;
// which roles the caller may grant is checked here.
package users

import (
	"context"
	"errors"
	"log/slog"
	"net/mail"
	"regexp"
	"slices"
	"strings"
	"time"

	connect "connectrpc.com/connect/v2"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
	"github.com/BioNature/adminaxis/backend/internal/loginpattern"
	"github.com/BioNature/adminaxis/backend/internal/principal"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// usernameRE matches valid usernames: they must also be valid LDAP uid values
// and Kubernetes-friendly names later on.
// maxFieldLen limits the descriptive fields of a new account.
const maxFieldLen = 128

var phoneRE = regexp.MustCompile(`^\+?[0-9 ()-]{3,32}$`)

var usernameRE = regexp.MustCompile(`^[a-z][a-z0-9._-]{0,31}$`)

// Service implements UserService.
type Service struct {
	dir      directory.Directory
	roles    rbac.Store
	settings *dirsettings.Store
	audit    audit.Log
	log      *slog.Logger
	now      func() time.Time
}

var _ adminaxisv1connect.UserServiceHandler = (*Service)(nil)

// NewService returns a UserService backed by dir.
func NewService(dir directory.Directory, roles rbac.Store, settings *dirsettings.Store, log audit.Log, logger *slog.Logger) *Service {
	if log == nil {
		log = &audit.Memory{}
	}
	return &Service{dir: dir, roles: roles, settings: settings, audit: log, log: logger, now: time.Now}
}

// requireManagedHere refuses changes when AdminAxis cannot change accounts
// in the chosen directory: not chosen yet, or external OpenLDAP (later).
func (s *Service) requireManagedHere() error {
	switch s.settings.Get().Mode {
	case dirsettings.Internal, dirsettings.ActiveDirectory:
		return nil
	case dirsettings.Unconfigured:
		return connect.NewError(connect.CodeFailedPrecondition, "user directory not configured")
	default:
		return connect.NewError(connect.CodeFailedPrecondition,
			"accounts are managed in the external directory, not in AdminAxis")
	}
}

// roleDefinitions returns the defined roles, or an Unavailable error.
func (s *Service) roleDefinitions(ctx context.Context) ([]rbac.Role, error) {
	defs, err := s.roles.List(ctx)
	if err != nil {
		s.log.ErrorContext(ctx, "list roles failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "role store unavailable")
	}
	return defs, nil
}

// definedRoles maps requested role names (any letter case) to the defined
// roles, without duplicates.
func definedRoles(defs []rbac.Role, names []string) ([]rbac.Role, error) {
	var out []rbac.Role
	for _, n := range names {
		r, ok := rbac.Find(defs, n)
		if !ok {
			var known []string
			for _, d := range defs {
				known = append(known, d.Name)
			}
			return nil, connect.Errorf(connect.CodeInvalidArgument, "unknown role %q (defined: %v)", n, known)
		}
		if !slices.ContainsFunc(out, func(x rbac.Role) bool { return x.Name == r.Name }) {
			out = append(out, r)
		}
	}
	return out, nil
}

// mayGrant checks that the caller may give or take away role r.
func mayGrant(ctx context.Context, r rbac.Role) error {
	p, ok := principal.From(ctx)
	if !ok {
		return connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
	}
	if p.Access.MayGrant(r) {
		return nil
	}
	if r.Name == rbac.AdminRole {
		return connect.NewError(connect.CodePermissionDenied, "role AAAdmin can be granted or taken away only by SuperAdmin (account 0)")
	}
	return connect.Errorf(connect.CodePermissionDenied, "you may not grant or take away role %q: it has permissions you do not have", r.Name)
}

func names(rs []rbac.Role) []string {
	out := make([]string, 0, len(rs))
	for _, r := range rs {
		out = append(out, r.Name)
	}
	return out
}

func (s *Service) ListUsers(ctx context.Context, _ *adminaxisv1.ListUsersRequest) (*adminaxisv1.ListUsersResponse, error) {
	defs, err := s.roleDefinitions(ctx)
	if err != nil {
		return nil, err
	}
	list, err := s.dir.ListUsers(ctx)
	partial := err != nil && errors.Is(err, directory.ErrExternalUnavailable) && len(list) > 0
	if err != nil {
		s.log.ErrorContext(ctx, "list users failed", "err", err)
		if !partial {
			return nil, connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
		}
	}
	res := &adminaxisv1.ListUsersResponse{Users: make([]*adminaxisv1.User, 0, len(list)), DirectoryUnavailable: partial}
	for _, u := range list {
		res.Users = append(res.Users, ToProto(u, rbac.Resolve(u.AccountZero, u.Groups, defs)))
	}
	return res, nil
}

// answer returns the user as stored now, with roles resolved.
func (s *Service) answer(ctx context.Context, u directory.User) (*adminaxisv1.User, error) {
	defs, err := s.roleDefinitions(ctx)
	if err != nil {
		return nil, err
	}
	return ToProto(u, rbac.Resolve(u.AccountZero, u.Groups, defs)), nil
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
		return nil, connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
	}
	out, err := s.answer(ctx, u)
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.GetUserResponse{User: out}, nil
}

func (s *Service) CreateUser(ctx context.Context, req *adminaxisv1.CreateUserRequest) (*adminaxisv1.CreateUserResponse, error) {
	if err := s.requireManagedHere(); err != nil {
		return nil, err
	}
	defs, err := s.roleDefinitions(ctx)
	if err != nil {
		return nil, err
	}
	grant, err := definedRoles(defs, req.GetRoles())
	if err != nil {
		return nil, err
	}
	for _, r := range grant {
		if err := mayGrant(ctx, r); err != nil {
			return nil, err
		}
	}
	if len(grant) > 0 && req.GetNoRole() {
		return nil, connect.NewError(connect.CodeInvalidArgument, "no_role cannot be combined with roles")
	}
	// New accounts get the self-service role by default. It is the rule,
	// not the caller's choice, so it is not checked against their rights.
	if len(grant) == 0 && !req.GetNoRole() {
		if r, ok := rbac.Find(defs, rbac.UserRole); ok {
			grant = []rbac.Role{r}
		}
	}
	if !usernameRE.MatchString(req.GetUsername()) {
		return nil, connect.NewError(connect.CodeInvalidArgument,
			"username must start with a lowercase letter and contain only a-z, 0-9, '.', '_' or '-' (max 32 characters)")
	}
	email := strings.TrimSpace(req.GetEmail())
	if email == "" {
		email = s.settings.Get().Email(req.GetUsername()) // made automatically, when set
	}
	if strings.TrimSpace(req.GetGivenName()) == "" || strings.TrimSpace(req.GetSurname()) == "" || email == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, "given_name, surname and email are required")
	}
	if _, err := mail.ParseAddress(email); err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, "email is not a valid address")
	}
	if err := checkFields(map[string]string{
		directory.FieldDisplayName: req.GetDisplayName(), directory.FieldGivenName: req.GetGivenName(), directory.FieldSurname: req.GetSurname(),
		directory.FieldMobile: req.GetMobile(), directory.FieldTitle: req.GetTitle(), directory.FieldDepartment: req.GetDepartment(),
		directory.FieldCompany: req.GetCompany(),
	}); err != nil {
		return nil, err
	}
	if err := s.checkPassword(ctx, req.GetPassword()); err != nil {
		return nil, err
	}
	ad := s.settings.Get().Mode == dirsettings.ActiveDirectory
	if req.GetContainer() != "" && !ad {
		return nil, connect.NewError(connect.CodeInvalidArgument, "container is only for Active Directory")
	}
	if ad && len(req.GetUsername()) > dirsettings.ActiveDirectory.MaxUsername() {
		return nil, connect.NewError(connect.CodeInvalidArgument, "username in Active Directory has at most 20 characters")
	}
	display := strings.TrimSpace(req.GetDisplayName())
	if display == "" {
		display = strings.TrimSpace(strings.TrimSpace(req.GetGivenName()) + " " + strings.TrimSpace(req.GetSurname()))
	}
	u := directory.User{
		Username:    req.GetUsername(),
		DisplayName: display,
		Email:       email,
		GivenName:   strings.TrimSpace(req.GetGivenName()),
		Surname:     strings.TrimSpace(req.GetSurname()),
		Mobile:      strings.TrimSpace(req.GetMobile()),
		Title:       strings.TrimSpace(req.GetTitle()),
		Department:  strings.TrimSpace(req.GetDepartment()),
		Company:     strings.TrimSpace(req.GetCompany()),
		Password:    req.GetPassword(),
		Container:   strings.Trim(strings.TrimSpace(req.GetContainer()), "/"),
		Groups:      names(grant),
		CreatedAt:   s.now().UTC(),
		// Set by an administrator: changed by the person at the first login.
		MustChangePassword: true,
	}
	if err := s.dir.CreateUser(ctx, u); err != nil {
		return nil, s.dirError(ctx, "create user", u.Username, err)
	}
	s.record(ctx, "user.create", u.Username, "role: "+strings.Join(u.Groups, ", ")+containerNote(u.Container))
	created, err := s.dir.GetUser(ctx, u.Username)
	if err != nil {
		created = u // created, but could not be read back: answer with what we sent
	}
	return &adminaxisv1.CreateUserResponse{User: ToProto(created, rbac.Resolve(false, created.Groups, defs))}, nil
}

func (s *Service) ProposeUsername(ctx context.Context, req *adminaxisv1.ProposeUsernameRequest) (*adminaxisv1.ProposeUsernameResponse, error) {
	if err := s.requireManagedHere(); err != nil {
		return nil, err
	}
	st := s.settings.Get()
	taken := func(ctx context.Context, name string) (bool, error) { return directory.UsernameTaken(ctx, s.dir, name) }
	name, repeated, err := st.Pattern().Propose(ctx, req.GetGivenName(), req.GetSurname(), st.Mode.MaxUsername(), taken)
	switch {
	case errors.Is(err, loginpattern.ErrNoName):
		return nil, connect.NewError(connect.CodeInvalidArgument, "the name has no letters to make a login of")
	case errors.Is(err, loginpattern.ErrNoFreeLogin):
		return nil, connect.NewError(connect.CodeFailedPrecondition, "no free login found for this name: type one")
	case err != nil:
		return nil, s.dirError(ctx, "propose username", req.GetSurname(), err)
	}
	return &adminaxisv1.ProposeUsernameResponse{Username: name, Repeated: repeated}, nil
}

func (s *Service) UpdateUserRoles(ctx context.Context, req *adminaxisv1.UpdateUserRolesRequest) (*adminaxisv1.UpdateUserRolesResponse, error) {
	if err := s.requireManagedHere(); err != nil {
		return nil, err
	}
	defs, err := s.roleDefinitions(ctx)
	if err != nil {
		return nil, err
	}
	want, err := definedRoles(defs, req.GetRoles())
	if err != nil {
		return nil, err
	}
	u, err := s.dir.GetUser(ctx, req.GetUsername())
	if errors.Is(err, directory.ErrNotFound) {
		return nil, connect.Errorf(connect.CodeNotFound, "user %q not found", req.GetUsername())
	}
	if err != nil {
		s.log.ErrorContext(ctx, "get user failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
	}
	if u.AccountZero {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "account 0 always has every permission; its roles cannot be changed")
	}
	// Every role added or taken away must be one the caller may grant.
	have := rbac.Resolve(false, u.Groups, defs)
	for _, r := range defs {
		had, wants := slices.Contains(have.Roles, r.Name), slices.ContainsFunc(want, func(x rbac.Role) bool { return x.Name == r.Name })
		if had != wants {
			if err := mayGrant(ctx, r); err != nil {
				return nil, err
			}
		}
	}
	// "AA…" groups without a role definition are not AdminAxis's to remove.
	groups := append(names(want), have.UndefinedGroups...)
	if err := s.dir.SetGroups(ctx, u.Username, groups); err != nil {
		return nil, s.dirError(ctx, "set roles", u.Username, err)
	}
	u, err = s.dir.GetUser(ctx, u.Username)
	if err != nil {
		return nil, connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
	}
	after := rbac.Resolve(false, u.Groups, defs)
	s.record(ctx, "user.set_roles", u.Username, "role: "+strings.Join(after.Roles, ", "))
	return &adminaxisv1.UpdateUserRolesResponse{User: ToProto(u, after)}, nil
}

// caller names the logged-in user for the log.
func caller(ctx context.Context) string {
	if p, ok := principal.From(ctx); ok {
		return p.User.Username
	}
	return ""
}

// ToProto converts a directory user and their resolved access to the API
// form. The password hash is never included.
func ToProto(u directory.User, access rbac.Access) *adminaxisv1.User {
	out := &adminaxisv1.User{
		Username:            u.Username,
		DisplayName:         u.DisplayName,
		Email:               u.Email,
		Roles:               access.Roles,
		AccountZero:         u.AccountZero,
		UndefinedRoleGroups: access.UndefinedGroups,
		Disabled:            u.Disabled,
		Permissions:         access.Permissions(),
		DirectoryId:         u.ID,
		GivenName:           u.GivenName,
		Surname:             u.Surname,
		Mobile:              u.Mobile,
		Title:               u.Title,
		Department:          u.Department,
		Company:             u.Company,
		PasswordMustChange:  u.MustChangePassword,
	}
	if !u.CreatedAt.IsZero() {
		out.CreateTime = timestamppb.New(u.CreatedAt)
	}
	return out
}
