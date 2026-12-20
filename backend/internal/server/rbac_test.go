package server_test

import (
	"context"
	"net/http/httptest"
	"slices"
	"testing"

	connect "connectrpc.com/connect/v2"
	"connectrpc.com/connect/v2/connecthttp"
	"google.golang.org/protobuf/types/known/fieldmaskpb"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/password"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

func roleClient(ts *httptest.Server, token string) adminaxisv1connect.RoleServiceClient {
	c := connect.NewClient(connecthttp.NewTransport(ts.Client(), ts.URL), func(next connect.ClientFunc) connect.ClientFunc {
		return func(ctx context.Context, spec connect.Spec) (connect.ClientStream, error) {
			info, _ := connect.CallInfoForClientContext(ctx)
			info.RequestHeader().Set("Authorization", "Bearer "+token)
			return next(ctx, spec)
		}
	})
	return adminaxisv1connect.NewRoleServiceClient(c)
}

const pw = "test-password-123"

func person(t *testing.T, name string, groups ...string) directory.User {
	t.Helper()
	h, err := password.Hash(pw)
	if err != nil {
		t.Fatal(err)
	}
	return directory.User{Username: name, PasswordHash: h, Groups: groups}
}

func mask(paths ...string) *fieldmaskpb.FieldMask { return &fieldmaskpb.FieldMask{Paths: paths} }

func createRole(t *testing.T, rc adminaxisv1connect.RoleServiceClient, name string, perms ...string) {
	t.Helper()
	if _, err := rc.CreateRole(t.Context(), &adminaxisv1.CreateRoleRequest{Role: &adminaxisv1.Role{Name: name, Permissions: perms}}); err != nil {
		t.Fatalf("CreateRole(%s): %v", name, err)
	}
}

func TestBuiltinRoles(t *testing.T) {
	ts := newTestServer(t, person(t, "piotr", rbac.AdminRole))
	rc := roleClient(ts, login(t, ts, adminUser, adminPass))

	list, err := rc.ListRoles(t.Context(), &adminaxisv1.ListRolesRequest{})
	if err != nil {
		t.Fatal(err)
	}
	var names []string
	for _, r := range list.GetRoles() {
		names = append(names, r.GetName())
		if !r.GetBuiltin() || r.GetAllPermissions() != (r.GetName() != rbac.UserRole) {
			t.Errorf("%s: builtin=%v all=%v", r.GetName(), r.GetBuiltin(), r.GetAllPermissions())
		}
	}
	if !slices.Equal(names, []string{rbac.SuperAdmin, rbac.AdminRole, rbac.UserRole}) || list.GetRoles()[1].GetMemberCount() != 1 {
		t.Fatalf("roles = %v", list.GetRoles())
	}
	perms, err := rc.ListPermissions(t.Context(), &adminaxisv1.ListPermissionsRequest{})
	if err != nil || perms.GetModules()[0].GetId() != "users" || len(perms.GetModules()[0].GetPermissions()) != 10 {
		t.Fatalf("ListPermissions = %v, %v", perms, err)
	}
	if r, err := rc.GetRole(t.Context(), &adminaxisv1.GetRoleRequest{Name: "superadmin"}); err != nil || r.GetRole().GetName() != rbac.SuperAdmin {
		t.Fatalf("GetRole(superadmin) = %v, %v", r, err)
	}

	_, err = rc.UpdateRole(t.Context(), &adminaxisv1.UpdateRoleRequest{Name: rbac.SuperAdmin, Role: &adminaxisv1.Role{Description: "x"}, UpdateMask: mask("description")})
	wantCode(t, err, connect.CodeFailedPrecondition)
	_, err = rc.UpdateRole(t.Context(), &adminaxisv1.UpdateRoleRequest{Name: rbac.AdminRole, Role: &adminaxisv1.Role{Name: "AABoss"}, UpdateMask: mask("name")})
	wantCode(t, err, connect.CodeFailedPrecondition)
	for _, name := range []string{rbac.SuperAdmin, rbac.AdminRole} {
		_, err = rc.DeleteRole(t.Context(), &adminaxisv1.DeleteRoleRequest{Name: name, Force: true})
		wantCode(t, err, connect.CodeFailedPrecondition)
	}
	for _, bad := range []*adminaxisv1.Role{
		{Name: "Kierownicy"}, {Name: "SuperAdmin"}, {Name: "AA"}, {Name: "AA User"},
		{Name: "AAAll", AllPermissions: true},
		{Name: "AAOdd", Permissions: []string{"nextcloud.admin"}},
	} {
		_, err = rc.CreateRole(t.Context(), &adminaxisv1.CreateRoleRequest{Role: bad})
		wantCode(t, err, connect.CodeInvalidArgument)
	}
	_, err = rc.CreateRole(t.Context(), &adminaxisv1.CreateRoleRequest{Role: &adminaxisv1.Role{Name: "AAADMIN"}})
	wantCode(t, err, connect.CodeAlreadyExists)

	// Only SuperAdmin edits AAAdmin. Narrowed, it takes effect at once.
	piotr := roleClient(ts, login(t, ts, "piotr", pw))
	_, err = piotr.UpdateRole(t.Context(), &adminaxisv1.UpdateRoleRequest{Name: rbac.AdminRole, Role: &adminaxisv1.Role{Description: "x"}, UpdateMask: mask("description")})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = rc.UpdateRole(t.Context(), &adminaxisv1.UpdateRoleRequest{Name: rbac.AdminRole,
		Role: &adminaxisv1.Role{Permissions: []string{rbac.UsersView, rbac.RolesView}}, UpdateMask: mask("all_permissions", "permissions")})
	if err != nil {
		t.Fatal(err)
	}
	_, err = piotr.CreateRole(t.Context(), &adminaxisv1.CreateRoleRequest{Role: &adminaxisv1.Role{Name: "AAX"}})
	wantCode(t, err, connect.CodePermissionDenied)
	if _, err := piotr.ListRoles(t.Context(), &adminaxisv1.ListRolesRequest{}); err != nil {
		t.Fatalf("piotr ListRoles after narrowing: %v", err)
	}
}

func TestCustomRoleGrantsOnlyItsPermissions(t *testing.T) {
	ts := newTestServer(t)
	adminToken := login(t, ts, adminUser, adminPass)
	_, adminUsers := clients(ts, adminToken)
	createRole(t, roleClient(ts, adminToken), "AARegistrar", rbac.UsersCreate, rbac.UsersView)

	created, err := adminUsers.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{Username: "jan", Password: "temp-" + pw, Roles: []string{"AARegistrar"}, GivenName: "Jan", Surname: "Kowalski", Email: "jan@firma.lan"})
	if err != nil || !slices.Equal(created.GetUser().GetRoles(), []string{"AARegistrar"}) {
		t.Fatalf("CreateUser(jan) = %v, %v", created, err)
	}
	activate(t, ts, "jan", "temp-"+pw, pw)
	authClient, _ := clients(ts, "")
	res, err := authClient.Login(t.Context(), &adminaxisv1.LoginRequest{Username: "jan", Password: pw})
	if err != nil || !slices.Equal(res.GetPermissions(), []string{rbac.UsersView, rbac.UsersCreate}) {
		t.Fatalf("Login(jan) permissions = %v, %v", res.GetPermissions(), err)
	}
	janAuth, janUsers := clients(ts, res.GetSessionToken())
	if who, err := janAuth.WhoAmI(t.Context(), &adminaxisv1.WhoAmIRequest{}); err != nil || len(who.GetPermissions()) != 2 {
		t.Fatalf("WhoAmI = %v, %v", who, err)
	}
	if _, err := janUsers.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{}); err != nil {
		t.Fatal(err)
	}
	if _, err := janUsers.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{Username: "ola", Password: pw, GivenName: "Test", Surname: "Osoba", Email: "test@firma.lan"}); err != nil {
		t.Fatal(err)
	}
	_, err = janUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: "ola", Roles: []string{"AARegistrar"}})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = roleClient(ts, res.GetSessionToken()).ListRoles(t.Context(), &adminaxisv1.ListRolesRequest{})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = directoryClient(ts, res.GetSessionToken()).ConfigureDirectory(t.Context(), &adminaxisv1.ConfigureDirectoryRequest{
		Source: &adminaxisv1.ConfigureDirectoryRequest_Internal{Internal: &adminaxisv1.InternalDirectory{}},
	})
	wantCode(t, err, connect.CodePermissionDenied)
}

func TestNoPrivilegeEscalation(t *testing.T) {
	ts := newTestServer(t, person(t, "ewa", "AARoleManager"), person(t, "piotr", rbac.AdminRole), person(t, "ola"))
	admin := roleClient(ts, login(t, ts, adminUser, adminPass))
	createRole(t, admin, "AARoleManager", rbac.UsersView, rbac.UsersSetRoles, rbac.RolesView, rbac.RolesManage)
	createRole(t, admin, "AAViewer", rbac.UsersView)
	createRole(t, admin, "AARegistrar", rbac.UsersView, rbac.UsersCreate)

	ewaToken := login(t, ts, "ewa", pw)
	ewa := roleClient(ts, ewaToken)
	_, ewaUsers := clients(ts, ewaToken)
	// ewa may hand out what she has, nothing more.
	if _, err := ewaUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: "ola", Roles: []string{"AAViewer"}}); err != nil {
		t.Fatal(err)
	}
	for _, roles := range [][]string{{"AAViewer", "AARegistrar"}, {"AAViewer", rbac.AdminRole}} {
		_, err := ewaUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: "ola", Roles: roles})
		wantCode(t, err, connect.CodePermissionDenied)
	}
	// ...and cannot take away a role with more permissions either.
	_, err := ewaUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: "piotr"})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = ewa.CreateRole(t.Context(), &adminaxisv1.CreateRoleRequest{Role: &adminaxisv1.Role{Name: "AAMine", Permissions: []string{rbac.UsersCreate}}})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = ewa.UpdateRole(t.Context(), &adminaxisv1.UpdateRoleRequest{Name: "AAViewer", Role: &adminaxisv1.Role{Permissions: []string{rbac.UsersView, rbac.UsersCreate}}, UpdateMask: mask("permissions")})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = ewa.DeleteRole(t.Context(), &adminaxisv1.DeleteRoleRequest{Name: "AARegistrar"})
	wantCode(t, err, connect.CodePermissionDenied)
	createRole(t, ewa, "AAReader", rbac.UsersView)

	// AAAdmin (piotr) may do everything except what is SuperAdmin's.
	piotrToken := login(t, ts, "piotr", pw)
	_, piotrUsers := clients(ts, piotrToken)
	if _, err := piotrUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: "ola", Roles: []string{"AARegistrar"}}); err != nil {
		t.Fatal(err)
	}
	_, err = piotrUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: "ola", Roles: []string{rbac.AdminRole}})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = piotrUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: "piotr"})
	wantCode(t, err, connect.CodePermissionDenied) // taking AAAdmin away is SuperAdmin's too
}

func TestRenameDeleteAndUndefinedGroups(t *testing.T) {
	ts := newTestServer(t, person(t, "jan", "AAViewer"), person(t, "tom", "AAGosc", "Ksiegowosc"))
	adminToken := login(t, ts, adminUser, adminPass)
	admin := roleClient(ts, adminToken)
	_, adminUsers := clients(ts, adminToken)
	authClient, _ := clients(ts, "")

	// A group without a role definition gives nothing, but is shown.
	_, err := authClient.Login(t.Context(), &adminaxisv1.LoginRequest{Username: "tom", Password: pw})
	wantCode(t, err, connect.CodePermissionDenied)
	got, err := adminUsers.GetUser(t.Context(), &adminaxisv1.GetUserRequest{Username: "tom"})
	if err != nil || !slices.Equal(got.GetUser().GetUndefinedRoleGroups(), []string{"AAGosc"}) || len(got.GetUser().GetRoles()) != 0 {
		t.Fatalf("tom = %v, %v", got, err)
	}
	createRole(t, admin, "AAGosc", rbac.UsersView)
	login(t, ts, "tom", pw)

	createRole(t, admin, "AAViewer", rbac.UsersView)
	janToken := login(t, ts, "jan", pw)
	_, janUsers := clients(ts, janToken)

	// Renamed, the role stays with its members.
	upd, err := admin.UpdateRole(t.Context(), &adminaxisv1.UpdateRoleRequest{Name: "AAViewer",
		Role: &adminaxisv1.Role{Name: "AAReader", Description: "Podgląd"}, UpdateMask: mask("name", "description")})
	if err != nil || upd.GetRole().GetName() != "AAReader" || upd.GetRole().GetMemberCount() != 1 {
		t.Fatalf("rename = %v, %v", upd, err)
	}
	if _, err := janUsers.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{}); err != nil {
		t.Fatalf("jan after rename: %v", err)
	}
	_, err = admin.UpdateRole(t.Context(), &adminaxisv1.UpdateRoleRequest{Name: "AAReader", Role: &adminaxisv1.Role{Name: "AAGosc"}, UpdateMask: mask("name")})
	wantCode(t, err, connect.CodeAlreadyExists)
	_, err = admin.UpdateRole(t.Context(), &adminaxisv1.UpdateRoleRequest{Name: "AAReader", Role: &adminaxisv1.Role{}, UpdateMask: mask("builtin")})
	wantCode(t, err, connect.CodeInvalidArgument)

	// Deleting a role in use needs force; its members lose it at once.
	_, err = admin.DeleteRole(t.Context(), &adminaxisv1.DeleteRoleRequest{Name: "AAReader"})
	wantCode(t, err, connect.CodeFailedPrecondition)
	if _, err := admin.DeleteRole(t.Context(), &adminaxisv1.DeleteRoleRequest{Name: "aareader", Force: true}); err != nil {
		t.Fatal(err)
	}
	_, err = janUsers.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{})
	wantCode(t, err, connect.CodeUnauthenticated)
	if j, _ := adminUsers.GetUser(t.Context(), &adminaxisv1.GetUserRequest{Username: "jan"}); len(j.GetUser().GetRoles())+len(j.GetUser().GetUndefinedRoleGroups()) != 0 {
		t.Fatalf("jan after delete = %v", j.GetUser())
	}
	// Setting roles keeps groups AdminAxis does not define.
	if _, err := admin.DeleteRole(t.Context(), &adminaxisv1.DeleteRoleRequest{Name: "AAGosc", Force: true}); err != nil {
		t.Fatal(err)
	}
	createRole(t, admin, "AAViewer", rbac.UsersView)
	if _, err := adminUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: "tom", Roles: []string{"AAViewer"}}); err != nil {
		t.Fatal(err)
	}
}
