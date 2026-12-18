package server_test

import (
	"errors"
	"io"
	"log/slog"
	"net/http/httptest"
	"path/filepath"
	"testing"
	"time"

	connect "connectrpc.com/connect/v2"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
	"github.com/BioNature/adminaxis/backend/internal/password"
	"github.com/BioNature/adminaxis/backend/internal/server"
)

// TestExternalDirectoryDown: in mode 2 with the controller unreachable,
// account 0 still logs in and sees the roles and itself; people get a clear
// error and nothing is deleted.
func TestExternalDirectoryDown(t *testing.T) {
	hash, _ := password.Hash(adminPass)
	internal := directory.NewMemory(directory.User{Username: adminUser, PasswordHash: hash, AccountZero: true})
	settings, _ := dirsettings.Open(filepath.Join(t.TempDir(), "directory.json"))
	// A closed local port: the controller "does not answer".
	if _, err := settings.Configure(dirsettings.Settings{Mode: dirsettings.ActiveDirectory, AD: &dirsettings.ADConfig{
		Addr: "127.0.0.1:1", ServerName: "dc", BaseDN: "DC=firma,DC=lan", BindUser: "svc", BindPassword: "x",
	}}, time.Now()); err != nil {
		t.Fatal(err)
	}
	ts := httptest.NewUnstartedServer(server.NewHandler(server.Config{Directory: internal, Settings: settings,
		Logger: slog.New(slog.NewTextHandler(io.Discard, nil))}))
	ts.EnableHTTP2 = true
	ts.StartTLS()
	t.Cleanup(ts.Close)

	auth, _ := clients(ts, "")
	_, err := auth.Login(t.Context(), &adminaxisv1.LoginRequest{Username: "anna", Password: "haslo-anny-1"})
	wantCode(t, err, connect.CodeUnavailable)
	var ce *connect.Error
	if !errors.As(err, &ce) || ce.Message() != "external directory unavailable" {
		t.Fatalf("login error = %v", err)
	}

	token := login(t, ts, adminUser, adminPass)
	_, users := clients(ts, token)
	ul, err := users.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{})
	if err != nil || !ul.GetDirectoryUnavailable() || len(ul.GetUsers()) != 1 || !ul.GetUsers()[0].GetAccountZero() {
		t.Fatalf("ListUsers = %v, %v", ul, err)
	}
	rc := roleClient(ts, token)
	rl, err := rc.ListRoles(t.Context(), &adminaxisv1.ListRolesRequest{})
	if err != nil || !rl.GetDirectoryUnavailable() || len(rl.GetRoles()) != 2 ||
		rl.GetRoles()[1].GetGroupState() != adminaxisv1.RoleGroupState_ROLE_GROUP_STATE_UNKNOWN {
		t.Fatalf("ListRoles = %v, %v", rl, err)
	}
	if _, err := rc.CreateRole(t.Context(), &adminaxisv1.CreateRoleRequest{Role: &adminaxisv1.Role{Name: "AAPodglad", Permissions: []string{"users.view"}}}); err != nil {
		t.Fatal(err)
	}
	// Who has the role is unknown, so deleting needs force.
	_, err = rc.DeleteRole(t.Context(), &adminaxisv1.DeleteRoleRequest{Name: "AAPodglad"})
	wantCode(t, err, connect.CodeFailedPrecondition)
	if _, err := rc.DeleteRole(t.Context(), &adminaxisv1.DeleteRoleRequest{Name: "AAPodglad", Force: true}); err != nil {
		t.Fatal(err)
	}
	me, err := users.GetUser(t.Context(), &adminaxisv1.GetUserRequest{Username: adminUser})
	if err != nil || len(me.GetUser().GetPermissions()) == 0 {
		t.Fatalf("GetUser(admin) = %v, %v", me, err)
	}
}
