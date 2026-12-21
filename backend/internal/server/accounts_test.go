package server_test

import (
	"testing"

	connect "connectrpc.com/connect/v2"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// Account management in mode 1: change data, temporary password,
// disable/enable, delete only when disabled, and who may change whom.
func TestAccountManagement(t *testing.T) {
	ts := newTestServer(t,
		person(t, "jan", "AAHelpdesk"), person(t, "ewa", "AAStaff"),
		person(t, "piotr", rbac.AdminRole), person(t, "ola", "AARoleAdmin"))
	adminToken := login(t, ts, adminUser, adminPass)
	rc := roleClient(ts, adminToken)
	createRole(t, rc, "AAHelpdesk", rbac.UsersView, rbac.UsersEdit, rbac.UsersPassword, rbac.UsersDisable, rbac.UsersDelete)
	createRole(t, rc, "AAStaff", rbac.UsersView)
	createRole(t, rc, "AARoleAdmin", rbac.UsersView, rbac.RolesManage)

	authClient, _ := clients(ts, "")
	_, jan := clients(ts, login(t, ts, "jan", pw))

	// Change data; fields outside the mask stay.
	upd, err := jan.UpdateUser(t.Context(), &adminaxisv1.UpdateUserRequest{Username: "ewa",
		User:       &adminaxisv1.User{GivenName: "Ewa", Surname: "Wiśniewska", Mobile: "+48 600 000 001", Title: "ignored"},
		UpdateMask: mask("given_name", "surname", "mobile")})
	if err != nil {
		t.Fatal(err)
	}
	if u := upd.GetUser(); u.GetGivenName() != "Ewa" || u.GetSurname() != "Wiśniewska" || u.GetMobile() != "+48 600 000 001" || u.GetTitle() != "" {
		t.Fatalf("updated ewa = %v", u)
	}
	_, err = jan.UpdateUser(t.Context(), &adminaxisv1.UpdateUserRequest{Username: "ewa", User: &adminaxisv1.User{}, UpdateMask: mask("username")})
	wantCode(t, err, connect.CodeInvalidArgument)
	_, err = jan.UpdateUser(t.Context(), &adminaxisv1.UpdateUserRequest{Username: "ewa", User: &adminaxisv1.User{Mobile: "abc"}, UpdateMask: mask("mobile")})
	wantCode(t, err, connect.CodeInvalidArgument)

	// Reset: a temporary password, changed by ewa at the next login.
	_, err = jan.ResetUserPassword(t.Context(), &adminaxisv1.ResetUserPasswordRequest{Username: "ewa", Password: "short"})
	wantCode(t, err, connect.CodeInvalidArgument)
	if _, err := jan.ResetUserPassword(t.Context(), &adminaxisv1.ResetUserPasswordRequest{Username: "ewa", Password: "ewa-temporary-1"}); err != nil {
		t.Fatal(err)
	}
	_, err = authClient.ChangePassword(t.Context(), &adminaxisv1.ChangePasswordRequest{Username: "ewa", CurrentPassword: "wrong-password-1", NewPassword: "ewa-password-123"})
	wantCode(t, err, connect.CodeUnauthenticated)
	_, err = authClient.ChangePassword(t.Context(), &adminaxisv1.ChangePasswordRequest{Username: "ewa", CurrentPassword: "ewa-temporary-1", NewPassword: "short"})
	wantCode(t, err, connect.CodeInvalidArgument)
	activate(t, ts, "ewa", "ewa-temporary-1", "ewa-password-123")
	login(t, ts, "ewa", "ewa-password-123")

	// A permanent password (typed by the person): no change required, also
	// after a temporary one.
	if _, err := jan.ResetUserPassword(t.Context(), &adminaxisv1.ResetUserPasswordRequest{Username: "ewa", Password: "ewa-temporary-2"}); err != nil {
		t.Fatal(err)
	}
	if _, err := jan.ResetUserPassword(t.Context(), &adminaxisv1.ResetUserPasswordRequest{Username: "ewa", Password: "ewa-own-password-1", Permanent: true}); err != nil {
		t.Fatal(err)
	}
	if g, err := jan.GetUser(t.Context(), &adminaxisv1.GetUserRequest{Username: "ewa"}); err != nil || g.GetUser().GetPasswordMustChange() {
		t.Fatalf("after a permanent password: %v, %v", g, err)
	}
	login(t, ts, "ewa", "ewa-own-password-1")
	_, err = jan.ResetUserPassword(t.Context(), &adminaxisv1.ResetUserPasswordRequest{Username: "ewa", Password: "short", Permanent: true})
	wantCode(t, err, connect.CodeInvalidArgument)
	if _, err := jan.ResetUserPassword(t.Context(), &adminaxisv1.ResetUserPasswordRequest{Username: "ewa", Password: "ewa-password-123", Permanent: true}); err != nil {
		t.Fatal(err)
	}

	// Delete needs a disabled account; a disabled account cannot log in.
	_, err = jan.DeleteUser(t.Context(), &adminaxisv1.DeleteUserRequest{Username: "ewa"})
	wantCode(t, err, connect.CodeFailedPrecondition)
	dis, err := jan.DisableUser(t.Context(), &adminaxisv1.DisableUserRequest{Username: "ewa"})
	if err != nil || !dis.GetUser().GetDisabled() {
		t.Fatalf("DisableUser(ewa) = %v, %v", dis, err)
	}
	_, err = authClient.Login(t.Context(), &adminaxisv1.LoginRequest{Username: "ewa", Password: "ewa-password-123"})
	wantCode(t, err, connect.CodePermissionDenied)
	if en, err := jan.EnableUser(t.Context(), &adminaxisv1.EnableUserRequest{Username: "ewa"}); err != nil || en.GetUser().GetDisabled() {
		t.Fatalf("EnableUser(ewa) = %v, %v", en, err)
	}
	login(t, ts, "ewa", "ewa-password-123")
	if _, err := jan.DisableUser(t.Context(), &adminaxisv1.DisableUserRequest{Username: "ewa"}); err != nil {
		t.Fatal(err)
	}
	if _, err := jan.DeleteUser(t.Context(), &adminaxisv1.DeleteUserRequest{Username: "ewa"}); err != nil {
		t.Fatal(err)
	}
	_, err = jan.GetUser(t.Context(), &adminaxisv1.GetUserRequest{Username: "ewa"})
	wantCode(t, err, connect.CodeNotFound)

	// Who may be changed: not oneself (blocking), not account 0, not
	// AAAdmin holders (SuperAdmin only), not people with more permissions.
	_, err = jan.DisableUser(t.Context(), &adminaxisv1.DisableUserRequest{Username: "jan"})
	wantCode(t, err, connect.CodeFailedPrecondition)
	_, err = jan.ResetUserPassword(t.Context(), &adminaxisv1.ResetUserPasswordRequest{Username: adminUser, Password: "new-password-123"})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = jan.DisableUser(t.Context(), &adminaxisv1.DisableUserRequest{Username: "piotr"})
	wantCode(t, err, connect.CodePermissionDenied)
	_, err = jan.ResetUserPassword(t.Context(), &adminaxisv1.ResetUserPasswordRequest{Username: "ola", Password: "new-password-123"})
	wantCode(t, err, connect.CodePermissionDenied)

	// A permission is needed for each operation.
	_, staff := clients(ts, login(t, ts, "ola", pw))
	_, err = staff.DisableUser(t.Context(), &adminaxisv1.DisableUserRequest{Username: "jan"})
	wantCode(t, err, connect.CodePermissionDenied)

	// SuperAdmin may change an AAAdmin holder.
	_, admin := clients(ts, adminToken)
	if _, err := admin.DisableUser(t.Context(), &adminaxisv1.DisableUserRequest{Username: "piotr"}); err != nil {
		t.Fatal(err)
	}

	// The policy is public (shown before a password is typed).
	pol, err := authClient.GetPasswordPolicy(t.Context(), &adminaxisv1.GetPasswordPolicyRequest{})
	if err != nil || pol.GetMinLength() < 12 {
		t.Fatalf("GetPasswordPolicy = %v, %v", pol, err)
	}
}

// New accounts get AAUser by default: they log in and change their own
// mobile and password, nothing else.
func TestSelfService(t *testing.T) {
	ts := newTestServer(t)
	adminToken := login(t, ts, adminUser, adminPass)
	_, admin := clients(ts, adminToken)
	created, err := admin.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{Username: "kasia", Password: "kasia-temporary-1", GivenName: "Test", Surname: "Osoba", Email: "test@firma.lan"})
	if err != nil || len(created.GetUser().GetRoles()) != 1 || created.GetUser().GetRoles()[0] != rbac.UserRole {
		t.Fatalf("CreateUser(kasia) = %v, %v", created, err)
	}
	_, err = admin.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{Username: "x", Password: "x-temporary-123", NoRole: true, Roles: []string{rbac.UserRole}})
	wantCode(t, err, connect.CodeInvalidArgument)

	activate(t, ts, "kasia", "kasia-temporary-1", "kasia-password-123")
	authClient, kasia := clients(ts, login(t, ts, "kasia", "kasia-password-123"))
	res, err := kasia.UpdateMyProfile(t.Context(), &adminaxisv1.UpdateMyProfileRequest{
		User: &adminaxisv1.User{Mobile: "+48 500 600 700", Title: "Szefowa"}, UpdateMask: mask("mobile")})
	if err != nil || res.GetUser().GetMobile() != "+48 500 600 700" || res.GetUser().GetTitle() != "" {
		t.Fatalf("UpdateMyProfile = %v, %v", res, err)
	}
	_, err = kasia.UpdateMyProfile(t.Context(), &adminaxisv1.UpdateMyProfileRequest{User: &adminaxisv1.User{Title: "Szefowa"}, UpdateMask: mask("title")})
	wantCode(t, err, connect.CodeInvalidArgument)
	_, err = kasia.UpdateMyProfile(t.Context(), &adminaxisv1.UpdateMyProfileRequest{User: &adminaxisv1.User{Mobile: "zły"}, UpdateMask: mask("mobile")})
	wantCode(t, err, connect.CodeInvalidArgument)
	// Nothing of the administrators' tools.
	_, err = kasia.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{})
	wantCode(t, err, connect.CodePermissionDenied)
	// Own password: the current one proves it is her.
	if _, err := authClient.ChangePassword(t.Context(), &adminaxisv1.ChangePasswordRequest{Username: "kasia", CurrentPassword: "kasia-password-123", NewPassword: "kasia-password-456"}); err != nil {
		t.Fatal(err)
	}
	login(t, ts, "kasia", "kasia-password-456")

	// Without self.edit_mobile in AAUser the mobile cannot be changed.
	rc := roleClient(ts, adminToken)
	if _, err := rc.UpdateRole(t.Context(), &adminaxisv1.UpdateRoleRequest{Name: rbac.UserRole, Role: &adminaxisv1.Role{}, UpdateMask: mask("permissions")}); err != nil {
		t.Fatal(err)
	}
	_, kasia = clients(ts, login(t, ts, "kasia", "kasia-password-456"))
	_, err = kasia.UpdateMyProfile(t.Context(), &adminaxisv1.UpdateMyProfileRequest{User: &adminaxisv1.User{Mobile: "+48 1"}, UpdateMask: mask("mobile")})
	wantCode(t, err, connect.CodePermissionDenied)
}
