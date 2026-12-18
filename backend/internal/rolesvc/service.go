// Package rolesvc implements adminaxis.v1.RoleService: the permission
// catalogue and editing roles (docs/architektura/plan-backendu.md, section 7,
// "Uprawnienia – model RBAC"). Permissions to call it are checked by the auth
// interceptor; the rules about which roles the caller may touch are here.
package rolesvc

import (
	"context"
	"errors"
	"log/slog"
	"slices"
	"strings"
	"unicode/utf8"

	connect "connectrpc.com/connect/v2"
	"google.golang.org/protobuf/types/known/timestamppb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
	"github.com/BioNature/adminaxis/backend/internal/principal"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// maxDescription is the longest role description, in characters.
const maxDescription = 500

// Service implements RoleService.
type Service struct {
	roles    rbac.Store
	dir      directory.Directory
	settings *dirsettings.Store
	log      *slog.Logger
}

var _ adminaxisv1connect.RoleServiceHandler = (*Service)(nil)

// NewService returns a RoleService.
func NewService(roles rbac.Store, dir directory.Directory, settings *dirsettings.Store, log *slog.Logger) *Service {
	return &Service{roles: roles, dir: dir, settings: settings, log: log}
}

// superAdminRole describes account 0's role. It is not stored anywhere.
func superAdminRole() *adminaxisv1.Role {
	return &adminaxisv1.Role{
		Name:           rbac.SuperAdmin,
		Description:    "Konto 0 – wszystkie uprawnienia oraz operacje zastrzeżone (tryb bazy użytkowników, rola AAAdmin, operacje serwisowe). Nie można go nadać.",
		AllPermissions: true,
		Builtin:        true,
		MemberCount:    1,
	}
}

func isSuperAdmin(name string) bool { return strings.EqualFold(name, rbac.SuperAdmin) }

func (s *Service) ListPermissions(context.Context, *adminaxisv1.ListPermissionsRequest) (*adminaxisv1.ListPermissionsResponse, error) {
	res := &adminaxisv1.ListPermissionsResponse{}
	for _, m := range rbac.Modules {
		pm := &adminaxisv1.Module{Id: m.ID, DisplayName: m.Title}
		for _, p := range m.Permissions {
			pm.Permissions = append(pm.Permissions, &adminaxisv1.Permission{Id: p.ID, DisplayName: p.Title})
		}
		res.Modules = append(res.Modules, pm)
	}
	return res, nil
}

func (s *Service) definitions(ctx context.Context) ([]rbac.Role, error) {
	defs, err := s.roles.List(ctx)
	if err != nil {
		s.log.ErrorContext(ctx, "list roles failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "role store unavailable")
	}
	return defs, nil
}

// view is what the directory says about the roles: how many people each
// has and whether its group exists.
type view struct {
	count func(role string) int32
	state func(role string) adminaxisv1.RoleGroupState
	// unavailable: the external directory did not answer; counts are 0 and
	// states unknown, so that the definitions can still be shown.
	unavailable bool
}

func (s *Service) directoryView(ctx context.Context) (view, error) {
	external := s.settings.Get().Mode.External()
	users, err := s.dir.ListUsers(ctx)
	var names []string
	if err == nil && external {
		if gl, ok := s.dir.(directory.GroupLister); ok {
			names, err = gl.GroupNames(ctx)
		}
	}
	if err != nil {
		s.log.ErrorContext(ctx, "reading the directory failed", "err", err)
		if !errors.Is(err, directory.ErrExternalUnavailable) {
			return view{}, connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
		}
		return view{
			count:       func(string) int32 { return 0 },
			state:       func(string) adminaxisv1.RoleGroupState { return adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_UNKNOWN },
			unavailable: true,
		}, nil
	}
	return view{
		count: func(role string) int32 {
			var n int32
			for _, u := range users {
				if !u.AccountZero && u.HasGroup(role) {
					n++
				}
			}
			return n
		},
		state: func(role string) adminaxisv1.RoleGroupState {
			switch {
			case !external:
				return adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_MANAGED
			case slices.ContainsFunc(names, func(n string) bool { return strings.EqualFold(n, role) }):
				return adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_EXISTS
			default:
				return adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_MISSING
			}
		},
	}, nil
}

func (v view) role(r rbac.Role) *adminaxisv1.Role {
	out := toProto(r, v.count(r.Name))
	out.GroupState = v.state(r.Name)
	return out
}

func toProto(r rbac.Role, members int32) *adminaxisv1.Role {
	out := &adminaxisv1.Role{
		Name:           r.Name,
		Description:    r.Description,
		AllPermissions: r.AllPermissions,
		Builtin:        r.Builtin,
		MemberCount:    members,
	}
	if !r.AllPermissions {
		out.Permissions = r.Permissions
	}
	if !r.CreatedAt.IsZero() {
		out.CreateTime = timestamppb.New(r.CreatedAt)
	}
	if !r.UpdatedAt.IsZero() {
		out.UpdateTime = timestamppb.New(r.UpdatedAt)
	}
	return out
}

func (s *Service) ListRoles(ctx context.Context, _ *adminaxisv1.ListRolesRequest) (*adminaxisv1.ListRolesResponse, error) {
	defs, err := s.definitions(ctx)
	if err != nil {
		return nil, err
	}
	v, err := s.directoryView(ctx)
	if err != nil {
		return nil, err
	}
	res := &adminaxisv1.ListRolesResponse{Roles: []*adminaxisv1.Role{superAdminRole()}, DirectoryUnavailable: v.unavailable}
	for _, r := range defs {
		res.Roles = append(res.Roles, v.role(r))
	}
	return res, nil
}

// find returns the stored role called name.
func (s *Service) find(ctx context.Context, name string) (rbac.Role, error) {
	defs, err := s.definitions(ctx)
	if err != nil {
		return rbac.Role{}, err
	}
	r, ok := rbac.Find(defs, name)
	if !ok {
		return rbac.Role{}, connect.Errorf(connect.CodeNotFound, "role %q not found", name)
	}
	return r, nil
}

// answer returns the stored role called name with its member count.
func (s *Service) answer(ctx context.Context, name string) (*adminaxisv1.Role, bool, error) {
	r, err := s.find(ctx, name)
	if err != nil {
		return nil, false, err
	}
	v, err := s.directoryView(ctx)
	if err != nil {
		return nil, false, err
	}
	return v.role(r), v.unavailable, nil
}

func (s *Service) GetRole(ctx context.Context, req *adminaxisv1.GetRoleRequest) (*adminaxisv1.GetRoleResponse, error) {
	if isSuperAdmin(req.GetName()) {
		return &adminaxisv1.GetRoleResponse{Role: superAdminRole()}, nil
	}
	r, unavailable, err := s.answer(ctx, req.GetName())
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.GetRoleResponse{Role: r, DirectoryUnavailable: unavailable}, nil
}

func callerAccess(ctx context.Context) (principal.Principal, error) {
	p, ok := principal.From(ctx)
	if !ok {
		return p, connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
	}
	return p, nil
}

func validateName(name string) error {
	if isSuperAdmin(name) || !rbac.ValidRoleName(name) {
		return connect.NewError(connect.CodeInvalidArgument, `role name must be "AA" followed by 1-30 letters or digits, e.g. AARegistrar`)
	}
	return nil
}

func validateDescription(d string) error {
	if utf8.RuneCountInString(d) > maxDescription {
		return connect.Errorf(connect.CodeInvalidArgument, "description is longer than %d characters", maxDescription)
	}
	return nil
}

func validatePermissions(ps []string) ([]string, error) {
	known, unknown := rbac.NormalizePermissions(ps)
	if len(unknown) > 0 {
		return nil, connect.Errorf(connect.CodeInvalidArgument, "unknown permission %q (see ListPermissions)", unknown[0])
	}
	return known, nil
}

// errBeyondOwn refuses edits that would let the caller hand out (or take
// away) permissions they do not have themselves.
func errBeyondOwn(role string) error {
	return connect.Errorf(connect.CodePermissionDenied, "role %q has permissions you do not have", role)
}

func (s *Service) CreateRole(ctx context.Context, req *adminaxisv1.CreateRoleRequest) (*adminaxisv1.CreateRoleResponse, error) {
	p, err := callerAccess(ctx)
	if err != nil {
		return nil, err
	}
	in := req.GetRole()
	if err := validateName(in.GetName()); err != nil {
		return nil, err
	}
	if in.GetAllPermissions() {
		return nil, connect.NewError(connect.CodeInvalidArgument, "only the built-in roles have all permissions; choose permissions instead")
	}
	if err := validateDescription(in.GetDescription()); err != nil {
		return nil, err
	}
	perms, err := validatePermissions(in.GetPermissions())
	if err != nil {
		return nil, err
	}
	if !p.Access.HasAll(perms) {
		return nil, errBeyondOwn(in.GetName())
	}
	r := rbac.Role{Name: in.GetName(), Description: in.GetDescription(), Permissions: perms}
	err = s.roles.Create(ctx, r)
	if errors.Is(err, rbac.ErrExists) {
		return nil, connect.Errorf(connect.CodeAlreadyExists, "role %q already exists", r.Name)
	}
	if err != nil {
		s.log.ErrorContext(ctx, "create role failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "role store unavailable")
	}
	s.log.InfoContext(ctx, "role created", "role", r.Name, "permissions", perms, "by", p.User.Username)
	out, _, err := s.answer(ctx, r.Name)
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.CreateRoleResponse{Role: out}, nil
}

var updatable = []string{"name", "description", "permissions", "all_permissions"}

func (s *Service) UpdateRole(ctx context.Context, req *adminaxisv1.UpdateRoleRequest) (*adminaxisv1.UpdateRoleResponse, error) {
	p, err := callerAccess(ctx)
	if err != nil {
		return nil, err
	}
	paths := req.GetUpdateMask().GetPaths()
	if len(paths) == 0 {
		return nil, connect.NewError(connect.CodeInvalidArgument, "update_mask is required (name, description, permissions, all_permissions)")
	}
	for _, path := range paths {
		if !slices.Contains(updatable, path) {
			return nil, connect.Errorf(connect.CodeInvalidArgument, "field %q cannot be changed", path)
		}
	}
	if isSuperAdmin(req.GetName()) {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "SuperAdmin is the role of account 0 and cannot be changed")
	}
	old, err := s.find(ctx, req.GetName())
	if err != nil {
		return nil, err
	}
	if strings.EqualFold(old.Name, rbac.AdminRole) && !p.Access.SuperAdmin {
		return nil, connect.Errorf(connect.CodePermissionDenied, "role %s can be changed only by SuperAdmin (account 0)", old.Name)
	}
	in := req.GetRole()
	upd := old
	for _, path := range paths {
		switch path {
		case "name":
			if old.Builtin && in.GetName() != old.Name {
				return nil, connect.NewError(connect.CodeFailedPrecondition, "built-in roles cannot be renamed")
			}
			if err := validateName(in.GetName()); err != nil {
				return nil, err
			}
			upd.Name = in.GetName()
		case "description":
			if err := validateDescription(in.GetDescription()); err != nil {
				return nil, err
			}
			upd.Description = in.GetDescription()
		case "permissions":
			if upd.Permissions, err = validatePermissions(in.GetPermissions()); err != nil {
				return nil, err
			}
		case "all_permissions":
			if in.GetAllPermissions() && !strings.EqualFold(old.Name, rbac.AdminRole) {
				return nil, connect.NewError(connect.CodeInvalidArgument, "only the built-in roles have all permissions; choose permissions instead")
			}
			upd.AllPermissions = in.GetAllPermissions()
		}
	}
	if upd.AllPermissions {
		upd.Permissions = nil
	}
	if !p.Access.HasAll(old.Granted()) || !p.Access.HasAll(upd.Granted()) {
		return nil, errBeyondOwn(old.Name)
	}
	renamed := upd.Name != old.Name
	internal := s.settings.Get().Mode == dirsettings.Internal
	if renamed && internal {
		// The group is renamed first, so its members keep the role.
		err := s.dir.RenameGroup(ctx, old.Name, upd.Name)
		if errors.Is(err, directory.ErrAlreadyExists) {
			return nil, connect.Errorf(connect.CodeAlreadyExists, "a directory group named %q already exists", upd.Name)
		}
		if err != nil {
			s.log.ErrorContext(ctx, "rename role group failed", "err", err)
			return nil, connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
		}
	}
	err = s.roles.Update(ctx, old.Name, upd)
	if err != nil && renamed && internal {
		if rerr := s.dir.RenameGroup(ctx, upd.Name, old.Name); rerr != nil {
			s.log.ErrorContext(ctx, "could not undo role group rename", "from", upd.Name, "to", old.Name, "err", rerr)
		}
	}
	switch {
	case errors.Is(err, rbac.ErrExists):
		return nil, connect.Errorf(connect.CodeAlreadyExists, "role %q already exists", upd.Name)
	case errors.Is(err, rbac.ErrNotFound):
		return nil, connect.Errorf(connect.CodeNotFound, "role %q not found", old.Name)
	case err != nil:
		s.log.ErrorContext(ctx, "update role failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "role store unavailable")
	}
	s.log.InfoContext(ctx, "role changed", "role", old.Name, "name", upd.Name, "permissions", upd.Granted(), "by", p.User.Username)
	out, _, err := s.answer(ctx, upd.Name)
	if err != nil {
		return nil, err
	}
	return &adminaxisv1.UpdateRoleResponse{Role: out}, nil
}

func (s *Service) DeleteRole(ctx context.Context, req *adminaxisv1.DeleteRoleRequest) (*adminaxisv1.DeleteRoleResponse, error) {
	p, err := callerAccess(ctx)
	if err != nil {
		return nil, err
	}
	if isSuperAdmin(req.GetName()) {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "built-in roles cannot be deleted")
	}
	r, err := s.find(ctx, req.GetName())
	if err != nil {
		return nil, err
	}
	if r.Builtin {
		return nil, connect.NewError(connect.CodeFailedPrecondition, "built-in roles cannot be deleted")
	}
	if !p.Access.HasAll(r.Granted()) {
		return nil, errBeyondOwn(r.Name)
	}
	v, err := s.directoryView(ctx)
	if err != nil {
		return nil, err
	}
	if v.unavailable && !req.GetForce() {
		return nil, connect.Errorf(connect.CodeFailedPrecondition, "the directory does not answer, so it is unknown who has role %q; delete with force to delete it anyway", r.Name)
	}
	if n := v.count(r.Name); n > 0 && !req.GetForce() {
		return nil, connect.Errorf(connect.CodeFailedPrecondition, "role %q has %d members; delete with force to take it away from them", r.Name, n)
	}
	// The definition goes first: from that moment the role grants nothing.
	if err := s.roles.Delete(ctx, r.Name); err != nil && !errors.Is(err, rbac.ErrNotFound) {
		s.log.ErrorContext(ctx, "delete role failed", "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "role store unavailable")
	}
	if s.settings.Get().Mode == dirsettings.Internal {
		if err := s.dir.DeleteGroup(ctx, r.Name); err != nil {
			// Harmless: a group without a role definition grants nothing.
			s.log.WarnContext(ctx, "role deleted but its group was not", "role", r.Name, "err", err)
		}
	}
	s.log.InfoContext(ctx, "role deleted", "role", r.Name, "by", p.User.Username)
	return &adminaxisv1.DeleteRoleResponse{}, nil
}
