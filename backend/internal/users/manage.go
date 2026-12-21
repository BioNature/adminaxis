package users

import (
	"context"
	"errors"
	"fmt"
	"net/mail"
	"slices"
	"strings"

	connect "connectrpc.com/connect/v2"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/password"
	"github.com/BioNature/adminaxis/backend/internal/principal"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// Account management (docs/architektura/plan-backendu.md, section 7,
// "Zarządzanie kontami i samoobsługa"). The interceptor checks the
// permission of each method; here: whom the caller may change.

func (s *Service) manager() directory.Manager { return directory.AsManager(s.dir) }

// record writes the change to the audit log and the service log.
func (s *Service) record(ctx context.Context, action, target, details string) {
	actor := caller(ctx)
	s.log.InfoContext(ctx, "account change", "action", action, "user", target, "by", actor, "details", details)
	if err := s.audit.Record(ctx, audit.Entry{Actor: actor, Action: action, Target: target, Details: details}); err != nil {
		s.log.ErrorContext(ctx, "audit log write failed", "err", err, "action", action, "user", target)
	}
}

func containerNote(c string) string {
	if c == "" {
		return ""
	}
	return "; jednostka: " + c
}

// errNeedsEncryption: passwords are not set over plain LDAP.
const errNeedsEncryption = "passwords cannot be set over an unencrypted directory connection (LDAP): switch the connection to LDAPS"

// dirError turns a directory error into an API error.
func (s *Service) dirError(ctx context.Context, op, username string, err error) error {
	switch {
	case errors.Is(err, directory.ErrNotFound):
		return connect.Errorf(connect.CodeNotFound, "user %q not found", username)
	case errors.Is(err, directory.ErrAlreadyExists):
		return connect.Errorf(connect.CodeAlreadyExists, "user %q already exists", username)
	case errors.Is(err, directory.ErrProtected):
		return connect.Errorf(connect.CodePermissionDenied, "account %q is protected: AdminAxis does not change account 0, the service account or privileged directory accounts", username)
	case errors.Is(err, directory.ErrNotDisabled):
		return connect.Errorf(connect.CodeFailedPrecondition, "account %q must be disabled before it is deleted", username)
	case errors.Is(err, directory.ErrPasswordPolicy):
		return connect.NewError(connect.CodeInvalidArgument, "password does not meet the domain password policy")
	case errors.Is(err, directory.ErrInvalidCredentials):
		return connect.NewError(connect.CodeInvalidArgument, "current password is wrong")
	case errors.Is(err, directory.ErrNoContainer):
		return connect.NewError(connect.CodeInvalidArgument, "no such organizational unit in the start branch")
	case errors.Is(err, directory.ErrGroupMissing):
		name := strings.TrimSpace(strings.TrimPrefix(err.Error(), directory.ErrGroupMissing.Error()+":"))
		return connect.Errorf(connect.CodeFailedPrecondition, "group %s does not exist in the directory: create it in the start branch", name)
	case errors.Is(err, directory.ErrWriteDenied):
		s.log.ErrorContext(ctx, op+" refused by the directory", "user", username, "err", err)
		return connect.NewError(connect.CodeFailedPrecondition, "the service account may not make this change in the directory: run the delegation script")
	case errors.Is(err, directory.ErrNotManaged):
		return connect.NewError(connect.CodeFailedPrecondition, "accounts are managed in the external directory, not in AdminAxis")
	case errors.Is(err, directory.ErrNeedsEncryption):
		return connect.NewError(connect.CodeFailedPrecondition, errNeedsEncryption)
	}
	s.log.ErrorContext(ctx, op+" failed", "user", username, "err", err)
	return connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
}

// target reads the account to change and checks the caller may change it:
// not account 0, not oneself (for blocking operations), only SuperAdmin
// changes people with AAAdmin, and nobody changes a person who has
// permissions the caller lacks (no gaining rights through someone else's
// account).
func (s *Service) target(ctx context.Context, username string, self bool) (directory.User, error) {
	if username == "" {
		return directory.User{}, connect.NewError(connect.CodeInvalidArgument, "username is required")
	}
	p, ok := principal.From(ctx)
	if !ok {
		return directory.User{}, connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
	}
	if err := s.requireManagedHere(); err != nil {
		return directory.User{}, err
	}
	u, err := s.dir.GetUser(ctx, username)
	if err != nil {
		return directory.User{}, s.dirError(ctx, "get user", username, err)
	}
	if u.AccountZero {
		return directory.User{}, connect.NewError(connect.CodePermissionDenied, "account 0 is not changed here (password: adminaxis ldap reset-admin-password on the server)")
	}
	if !self && strings.EqualFold(u.Username, p.User.Username) {
		return directory.User{}, connect.NewError(connect.CodeFailedPrecondition, "you cannot do this to your own account")
	}
	defs, err := s.roleDefinitions(ctx)
	if err != nil {
		return directory.User{}, err
	}
	their := rbac.Resolve(false, u.Groups, defs)
	if p.Access.SuperAdmin {
		return u, nil
	}
	if slices.Contains(their.Roles, rbac.AdminRole) {
		return directory.User{}, connect.NewError(connect.CodePermissionDenied, "accounts with role AAAdmin can be changed only by SuperAdmin (account 0)")
	}
	if !p.Access.HasAll(their.Permissions()) {
		return directory.User{}, connect.Errorf(connect.CodePermissionDenied, "%s has permissions you do not have; you cannot change this account", u.Username)
	}
	return u, nil
}

func (s *Service) answerFresh(ctx context.Context, username string) (*adminaxisv1.User, error) {
	u, err := s.dir.GetUser(ctx, username)
	if err != nil {
		return nil, s.dirError(ctx, "get user", username, err)
	}
	return s.answer(ctx, u)
}

// checkFields validates descriptive fields.
func checkFields(fields map[string]string) error {
	for field, v := range fields {
		if len([]rune(v)) > maxFieldLen || strings.ContainsAny(v, "\r\n") {
			return connect.Errorf(connect.CodeInvalidArgument, "%s must be one line of at most %d characters", field, maxFieldLen)
		}
	}
	if v := strings.TrimSpace(fields[directory.FieldMobile]); v != "" && !phoneRE.MatchString(v) {
		return connect.NewError(connect.CodeInvalidArgument, "mobile may contain only digits, spaces, '+', '-' and parentheses")
	}
	if v := strings.TrimSpace(fields[directory.FieldEmail]); v != "" {
		if _, err := mail.ParseAddress(v); err != nil {
			return connect.NewError(connect.CodeInvalidArgument, "email is not a valid address")
		}
	}
	return nil
}

// checkPassword applies the AdminAxis minimum; the directory checks its own
// policy when the password is set.
func (s *Service) checkPassword(ctx context.Context, pw string) error {
	minLen := password.MinLength
	if p, err := s.manager().PasswordPolicy(ctx); err == nil && p.MinLength > minLen {
		minLen = p.MinLength
	}
	if len([]rune(pw)) < minLen {
		return connect.Errorf(connect.CodeInvalidArgument, "password must have at least %d characters", minLen)
	}
	return nil
}

func (s *Service) UpdateUser(ctx context.Context, req *adminaxisv1.UpdateUserRequest) (*adminaxisv1.UpdateUserResponse, error) {
	paths := req.GetUpdateMask().GetPaths()
	if len(paths) == 0 {
		return nil, connect.NewError(connect.CodeInvalidArgument, "update_mask is required")
	}
	in := req.GetUser()
	values := map[string]string{
		directory.FieldDisplayName: in.GetDisplayName(), directory.FieldGivenName: in.GetGivenName(),
		directory.FieldSurname: in.GetSurname(), directory.FieldEmail: in.GetEmail(),
		directory.FieldMobile: in.GetMobile(), directory.FieldTitle: in.GetTitle(),
		directory.FieldDepartment: in.GetDepartment(), directory.FieldCompany: in.GetCompany(),
	}
	ch := directory.Changes{}
	for _, p := range paths {
		v, ok := values[p]
		if !ok {
			return nil, connect.Errorf(connect.CodeInvalidArgument, "field %q cannot be changed (allowed: %s)", p, strings.Join(directory.EditableFields, ", "))
		}
		ch[p] = strings.TrimSpace(v)
	}
	if v, ok := ch[directory.FieldDisplayName]; ok && v == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, "display_name cannot be empty")
	}
	if err := checkFields(ch); err != nil {
		return nil, err
	}
	u, err := s.target(ctx, req.GetUsername(), true)
	if err != nil {
		return nil, err
	}
	if err := s.manager().UpdateUser(ctx, u.Username, ch); err != nil {
		return nil, s.dirError(ctx, "update user", u.Username, err)
	}
	var changed []string
	for _, f := range directory.EditableFields {
		if v, ok := ch[f]; ok {
			changed = append(changed, fmt.Sprintf("%s=%q", f, v))
		}
	}
	s.record(ctx, "user.update", u.Username, strings.Join(changed, ", "))
	out, err := s.answerFresh(ctx, u.Username)
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.UpdateUserResponse{User: out}, nil
}

// Target checks that the caller may change the account (not account 0,
// not one's own, role and permission rules) and returns it.
func (s *Service) Target(ctx context.Context, username string) (directory.User, error) {
	return s.target(ctx, username, false)
}

func (s *Service) ResetUserPassword(ctx context.Context, req *adminaxisv1.ResetUserPasswordRequest) (*adminaxisv1.ResetUserPasswordResponse, error) {
	// Owner's decision (21.12.2026): no temporary passwords from an
	// administrator any more; the person gets a link by e-mail instead.
	if !req.GetPermanent() {
		return nil, connect.NewError(connect.CodeFailedPrecondition,
			"temporary passwords were replaced by links sent by e-mail; a password set here must be the person's own (permanent)")
	}
	u, err := s.target(ctx, req.GetUsername(), false)
	if err != nil {
		return nil, err
	}
	if err := s.checkPassword(ctx, req.GetPassword()); err != nil {
		return nil, err
	}
	if err := s.manager().SetPassword(ctx, u.Username, req.GetPassword(), false); err != nil {
		return nil, s.dirError(ctx, "reset password", u.Username, err)
	}
	s.record(ctx, "user.reset_password", u.Username, "hasło stałe (wpisane przez osobę)")
	return &adminaxisv1.ResetUserPasswordResponse{}, nil
}

func (s *Service) setDisabled(ctx context.Context, username string, disabled bool) (*adminaxisv1.User, error) {
	u, err := s.target(ctx, username, false)
	if err != nil {
		return nil, err
	}
	if err := s.manager().SetDisabled(ctx, u.Username, disabled); err != nil {
		return nil, s.dirError(ctx, "change account state", u.Username, err)
	}
	action := "user.enable"
	if disabled {
		action = "user.disable"
	}
	s.record(ctx, action, u.Username, "")
	return s.answerFresh(ctx, u.Username)
}

func (s *Service) DisableUser(ctx context.Context, req *adminaxisv1.DisableUserRequest) (*adminaxisv1.DisableUserResponse, error) {
	u, err := s.setDisabled(ctx, req.GetUsername(), true)
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.DisableUserResponse{User: u}, nil
}

func (s *Service) EnableUser(ctx context.Context, req *adminaxisv1.EnableUserRequest) (*adminaxisv1.EnableUserResponse, error) {
	u, err := s.setDisabled(ctx, req.GetUsername(), false)
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.EnableUserResponse{User: u}, nil
}

func (s *Service) DeleteUser(ctx context.Context, req *adminaxisv1.DeleteUserRequest) (*adminaxisv1.DeleteUserResponse, error) {
	u, err := s.target(ctx, req.GetUsername(), false)
	if err != nil {
		return nil, err
	}
	if !u.Disabled {
		return nil, connect.Errorf(connect.CodeFailedPrecondition, "account %q must be disabled before it is deleted", u.Username)
	}
	if err := s.manager().DeleteUser(ctx, u.Username); err != nil {
		return nil, s.dirError(ctx, "delete user", u.Username, err)
	}
	s.record(ctx, "user.delete", u.Username, u.DisplayName)
	return &adminaxisv1.DeleteUserResponse{}, nil
}

func (s *Service) ListUserContainers(ctx context.Context, _ *adminaxisv1.ListUserContainersRequest) (*adminaxisv1.ListUserContainersResponse, error) {
	cs, err := s.manager().Containers(ctx)
	if err != nil && !errors.Is(err, directory.ErrNotManaged) {
		return nil, s.dirError(ctx, "list containers", "", err)
	}
	return &adminaxisv1.ListUserContainersResponse{Containers: cs}, nil
}

// selfFields are the fields a person may change on their own account, and
// the permission each needs.
var selfFields = map[string]string{directory.FieldMobile: rbac.SelfMobile}

func (s *Service) UpdateMyProfile(ctx context.Context, req *adminaxisv1.UpdateMyProfileRequest) (*adminaxisv1.UpdateMyProfileResponse, error) {
	p, ok := principal.From(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
	}
	if p.User.AccountZero {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "account 0 has no profile to change")
	}
	paths := req.GetUpdateMask().GetPaths()
	if len(paths) == 0 {
		return nil, connect.NewError(connect.CodeInvalidArgument, "update_mask is required")
	}
	ch := directory.Changes{}
	for _, path := range paths {
		perm, ok := selfFields[path]
		if !ok {
			return nil, connect.Errorf(connect.CodeInvalidArgument, "field %q cannot be changed by yourself", path)
		}
		if !p.Access.Has(perm) {
			return nil, connect.Errorf(connect.CodePermissionDenied, "permission %q required", perm)
		}
	}
	ch[directory.FieldMobile] = strings.TrimSpace(req.GetUser().GetMobile())
	if err := checkFields(ch); err != nil {
		return nil, err
	}
	if err := s.requireManagedHere(); err != nil {
		return nil, err
	}
	name := p.User.Username
	if err := s.manager().UpdateUser(ctx, name, ch); err != nil {
		return nil, s.dirError(ctx, "update own profile", name, err)
	}
	s.record(ctx, "self.update", name, fmt.Sprintf("mobile=%q", ch[directory.FieldMobile]))
	out, err := s.answerFresh(ctx, name)
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.UpdateMyProfileResponse{User: out}, nil
}
