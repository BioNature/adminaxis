package server_test

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"path/filepath"
	"slices"
	"strings"
	"testing"
	"time"

	connect "connectrpc.com/connect/v2"
	"connectrpc.com/connect/v2/connecthttp"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/auth"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
	"github.com/BioNature/adminaxis/backend/internal/password"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
	"github.com/BioNature/adminaxis/backend/internal/server"
)

const (
	adminUser = "admin"
	adminPass = "account-zero-password"
)

// newTestServer starts the real handler over HTTP/2 + TLS with account 0 and
// the internal user directory already chosen (mode 1).
func newTestServer(t *testing.T, extra ...directory.User) *httptest.Server {
	return newServer(t, true, extra...)
}

func newServer(t *testing.T, configured bool, extra ...directory.User) *httptest.Server {
	t.Helper()
	return newServerWith(t, configured, nil, extra...)
}

// newServerWith is newServer with a chance to change the configuration.
func newServerWith(t *testing.T, configured bool, tweak func(*server.Config), extra ...directory.User) *httptest.Server {
	t.Helper()
	hash, err := password.Hash(adminPass)
	if err != nil {
		t.Fatal(err)
	}
	dir := directory.NewMemory(append([]directory.User{{
		Username: adminUser, DisplayName: "Konto 0", PasswordHash: hash, AccountZero: true, CreatedAt: time.Now(),
	}}, extra...)...)
	settings, err := dirsettings.Open(filepath.Join(t.TempDir(), "directory.json"))
	if err != nil {
		t.Fatal(err)
	}
	if configured {
		if _, err := settings.Configure(dirsettings.Settings{Mode: dirsettings.Internal}, time.Now()); err != nil {
			t.Fatal(err)
		}
	}
	log := slog.New(slog.NewTextHandler(io.Discard, nil))
	cfg := server.Config{Directory: dir, Settings: settings, Logger: log}
	if tweak != nil {
		tweak(&cfg)
	}
	ts := httptest.NewUnstartedServer(server.NewHandler(cfg))
	ts.EnableHTTP2 = true
	ts.StartTLS()
	t.Cleanup(ts.Close)
	return ts
}

// clients returns API clients; a non-empty token is sent as a Bearer header.
func clients(ts *httptest.Server, token string) (adminaxisv1connect.AuthServiceClient, adminaxisv1connect.UserServiceClient) {
	var interceptors []connect.ClientInterceptor
	if token != "" {
		interceptors = append(interceptors, func(next connect.ClientFunc) connect.ClientFunc {
			return func(ctx context.Context, spec connect.Spec) (connect.ClientStream, error) {
				info, _ := connect.CallInfoForClientContext(ctx)
				info.RequestHeader().Set("Authorization", "Bearer "+token)
				return next(ctx, spec)
			}
		})
	}
	c := connect.NewClient(connecthttp.NewTransport(ts.Client(), ts.URL), interceptors...)
	return adminaxisv1connect.NewAuthServiceClient(c), adminaxisv1connect.NewUserServiceClient(c)
}

func login(t *testing.T, ts *httptest.Server, user, pass string) string {
	t.Helper()
	authClient, _ := clients(ts, "")
	res, err := authClient.Login(t.Context(), &adminaxisv1.LoginRequest{Username: user, Password: pass})
	if err != nil {
		t.Fatalf("Login(%s): %v", user, err)
	}
	return res.GetSessionToken()
}

// activate changes the temporary password of a new account, as its owner
// does at the first login.
func activate(t *testing.T, ts *httptest.Server, user, temp, pw string) {
	t.Helper()
	authClient, _ := clients(ts, "")
	_, err := authClient.Login(t.Context(), &adminaxisv1.LoginRequest{Username: user, Password: temp})
	if connect.CodeOf(err) != connect.CodeFailedPrecondition {
		t.Fatalf("Login(%s) with temporary password: %v; want failed_precondition", user, err)
	}
	if _, err := authClient.ChangePassword(t.Context(), &adminaxisv1.ChangePasswordRequest{Username: user, CurrentPassword: temp, NewPassword: pw}); err != nil {
		t.Fatalf("ChangePassword(%s): %v", user, err)
	}
}

func wantCode(t *testing.T, err error, want connect.Code) {
	t.Helper()
	if got := connect.CodeOf(err); got != want {
		t.Fatalf("error code = %v (err: %v); want %v", got, err, want)
	}
}

func TestLoginSuccess(t *testing.T) {
	ts := newTestServer(t)
	authClient, _ := clients(ts, "")

	ctx, info := connect.NewClientContext(t.Context())
	res, err := authClient.Login(ctx, &adminaxisv1.LoginRequest{Username: adminUser, Password: adminPass})
	if err != nil {
		t.Fatal(err)
	}
	if len(res.GetSessionToken()) < 40 {
		t.Errorf("session token too short: %q", res.GetSessionToken())
	}
	if res.GetUser().GetUsername() != adminUser {
		t.Errorf("user = %q; want %q", res.GetUser().GetUsername(), adminUser)
	}
	if !res.GetExpireTime().AsTime().After(time.Now()) {
		t.Errorf("expire_time %v is not in the future", res.GetExpireTime().AsTime())
	}
	cookie := info.ResponseHeader().Get("Set-Cookie")
	for _, part := range []string{auth.CookieName + "=" + res.GetSessionToken(), "HttpOnly", "Secure", "SameSite=Strict"} {
		if !strings.Contains(cookie, part) {
			t.Errorf("Set-Cookie %q lacks %q", cookie, part)
		}
	}
}

func TestLoginFailure(t *testing.T) {
	ts := newTestServer(t)
	authClient, _ := clients(ts, "")
	for _, tc := range []struct{ name, user, pass string }{
		{"wrong password", adminUser, "wrong-password"},
		{"unknown user", "nobody", adminPass},
	} {
		t.Run(tc.name, func(t *testing.T) {
			_, err := authClient.Login(t.Context(), &adminaxisv1.LoginRequest{Username: tc.user, Password: tc.pass})
			wantCode(t, err, connect.CodeUnauthenticated)
			// Both cases must look the same to the caller.
			var ce *connect.Error
			if !errors.As(err, &ce) || ce.Message() != "invalid username or password" {
				t.Errorf("message = %v; want the generic credentials message", err)
			}
		})
	}
	_, err := authClient.Login(t.Context(), &adminaxisv1.LoginRequest{Username: adminUser})
	wantCode(t, err, connect.CodeInvalidArgument)
}

func TestListUsersWithoutSession(t *testing.T) {
	ts := newTestServer(t)
	_, userClient := clients(ts, "")
	_, err := userClient.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{})
	wantCode(t, err, connect.CodeUnauthenticated)

	_, userClient = clients(ts, "made-up-token")
	_, err = userClient.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{})
	wantCode(t, err, connect.CodeUnauthenticated)
}

func TestListUsersWithBearer(t *testing.T) {
	ts := newTestServer(t)
	_, userClient := clients(ts, login(t, ts, adminUser, adminPass))
	res, err := userClient.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{})
	if err != nil {
		t.Fatal(err)
	}
	if len(res.GetUsers()) != 1 || res.GetUsers()[0].GetUsername() != adminUser {
		t.Fatalf("users = %v; want only %q", res.GetUsers(), adminUser)
	}
}

// TestCurlStyleJSON calls the API the way the README's curl examples do:
// plain POST/GET with JSON, session in a cookie or a Bearer header.
func TestCurlStyleJSON(t *testing.T) {
	ts := newTestServer(t)
	hc := ts.Client()

	post := func(path, body string, header http.Header) *http.Response {
		t.Helper()
		req, _ := http.NewRequest(http.MethodPost, ts.URL+path, strings.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		for k, v := range header {
			req.Header[k] = v
		}
		res, err := hc.Do(req)
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(func() { res.Body.Close() })
		return res
	}

	res := post("/adminaxis.v1.AuthService/Login", `{"username":"admin","password":"`+adminPass+`"}`, nil)
	if res.StatusCode != http.StatusOK {
		t.Fatalf("Login status = %d", res.StatusCode)
	}
	var loginRes struct {
		SessionToken string `json:"sessionToken"`
	}
	if err := json.NewDecoder(res.Body).Decode(&loginRes); err != nil || loginRes.SessionToken == "" {
		t.Fatalf("Login body: %v, token %q", err, loginRes.SessionToken)
	}
	cookies := res.Cookies()

	// No session: Connect maps unauthenticated to HTTP 401 with a JSON error.
	res = post("/adminaxis.v1.UserService/ListUsers", `{}`, nil)
	if res.StatusCode != http.StatusUnauthorized {
		t.Fatalf("ListUsers without session: status %d; want 401", res.StatusCode)
	}
	var errBody struct{ Code string }
	_ = json.NewDecoder(res.Body).Decode(&errBody)
	if errBody.Code != "unauthenticated" {
		t.Errorf("error code = %q; want unauthenticated", errBody.Code)
	}

	// Session from the cookie (web panel).
	h := http.Header{}
	for _, c := range cookies {
		h.Add("Cookie", c.Name+"="+c.Value)
	}
	res = post("/adminaxis.v1.UserService/ListUsers", `{}`, h)
	body, _ := io.ReadAll(res.Body)
	if res.StatusCode != http.StatusOK || !strings.Contains(string(body), `"username":"admin"`) {
		t.Fatalf("ListUsers with cookie: status %d, body %s", res.StatusCode, body)
	}

	// Side-effect-free reads also work over GET.
	req, _ := http.NewRequest(http.MethodGet, ts.URL+"/adminaxis.v1.UserService/ListUsers?encoding=json&message=%7B%7D", nil)
	req.Header.Set("Authorization", "Bearer "+loginRes.SessionToken)
	getRes, err := hc.Do(req)
	if err != nil {
		t.Fatal(err)
	}
	defer getRes.Body.Close()
	if getRes.StatusCode != http.StatusOK {
		t.Fatalf("GET ListUsers status = %d", getRes.StatusCode)
	}
}

func TestCreateUserAndPermissions(t *testing.T) {
	ts := newTestServer(t)
	_, adminUsers := clients(ts, login(t, ts, adminUser, adminPass))

	created, err := adminUsers.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{
		GivenName: "Test", Surname: "Osoba",
		Username: "jan", DisplayName: "Jan Kowalski", Email: "jan@firma.lan", Password: "jan-temporary-1", NoRole: true,
	})
	if err != nil {
		t.Fatal(err)
	}
	if created.GetUser().GetUsername() != "jan" || created.GetUser().GetCreateTime() == nil {
		t.Fatalf("created user = %v", created.GetUser())
	}

	_, err = adminUsers.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{Username: "jan", Password: "another-password-1", GivenName: "Test", Surname: "Osoba", Email: "test@firma.lan"})
	wantCode(t, err, connect.CodeAlreadyExists)

	for _, bad := range []*adminaxisv1.CreateUserRequest{
		{Username: "Jan", Password: "long-enough-password", GivenName: "Test", Surname: "Osoba", Email: "test@firma.lan"},
		{Username: "ola", Password: "short", GivenName: "Test", Surname: "Osoba", Email: "test@firma.lan"},
		{Username: "ola", Password: "long-enough-password", Email: "not an email", GivenName: "Test", Surname: "Osoba"},
		{Username: "ola", Password: "long-enough-password", Mobile: "call me", GivenName: "Test", Surname: "Osoba", Email: "test@firma.lan"},
		{Username: "ola", Password: "long-enough-password", Title: "two\nlines", GivenName: "Test", Surname: "Osoba", Email: "test@firma.lan"},
		{Username: "ola", Password: "long-enough-password", Company: strings.Repeat("x", 129), GivenName: "Test", Surname: "Osoba", Email: "test@firma.lan"},
	} {
		_, err = adminUsers.CreateUser(t.Context(), bad)
		wantCode(t, err, connect.CodeInvalidArgument)
	}

	got, err := adminUsers.GetUser(t.Context(), &adminaxisv1.GetUserRequest{Username: "jan"})
	if err != nil || got.GetUser().GetDisplayName() != "Jan Kowalski" {
		t.Fatalf("GetUser(jan) = %v, %v", got, err)
	}
	// Details; the display name defaults to "given name surname".
	ewa, err := adminUsers.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{
		Email:    "test@firma.lan",
		Username: "ewa", Password: "ewa-password-123", GivenName: "Ewa", Surname: "Zielińska",
		Mobile: "+48 600 100 200", Title: "Księgowa", Department: "Księgowość", Company: "Firma Sp. z o.o.",
	})
	if err != nil {
		t.Fatal(err)
	}
	if u := ewa.GetUser(); u.GetDisplayName() != "Ewa Zielińska" || u.GetGivenName() != "Ewa" || u.GetSurname() != "Zielińska" ||
		u.GetMobile() != "+48 600 100 200" || u.GetTitle() != "Księgowa" || u.GetDepartment() != "Księgowość" || u.GetCompany() != "Firma Sp. z o.o." {
		t.Fatalf("created ewa = %v", u)
	}
	_, err = adminUsers.GetUser(t.Context(), &adminaxisv1.GetUserRequest{Username: "nobody"})
	wantCode(t, err, connect.CodeNotFound)

	// Without a role jan exists (visible) but cannot log in.
	if created.GetUser().GetRoles() != nil {
		t.Errorf("jan roles = %v; want none", created.GetUser().GetRoles())
	}
	// The password set by an administrator is temporary: jan changes it first.
	authClient, _ := clients(ts, "")
	if !created.GetUser().GetPasswordMustChange() {
		t.Error("new account: password_must_change = false")
	}
	_, err = authClient.Login(t.Context(), &adminaxisv1.LoginRequest{Username: "jan", Password: "jan-temporary-1"})
	wantCode(t, err, connect.CodeFailedPrecondition)
	activate(t, ts, "jan", "jan-temporary-1", "jan-password-123")
	_, err = authClient.Login(t.Context(), &adminaxisv1.LoginRequest{Username: "jan", Password: "jan-password-123"})
	wantCode(t, err, connect.CodePermissionDenied)

	// Unknown roles and account 0's roles are refused.
	_, err = adminUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: "jan", Roles: []string{"AAMagic"}})
	wantCode(t, err, connect.CodeInvalidArgument)
	_, err = adminUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: adminUser})
	wantCode(t, err, connect.CodeFailedPrecondition)

	// With AAAdmin (any letter case) jan logs in and can create users.
	upd, err := adminUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: "jan", Roles: []string{"aaadmin"}})
	if err != nil || !slices.Equal(upd.GetUser().GetRoles(), []string{rbac.AdminRole}) {
		t.Fatalf("UpdateUserRoles = %v, %v", upd, err)
	}
	_, janUsers := clients(ts, login(t, ts, "jan", "jan-password-123"))
	list, err := janUsers.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{})
	if err != nil {
		t.Fatal(err)
	}
	names := []string{}
	for _, u := range list.GetUsers() {
		names = append(names, u.GetUsername())
		if u.GetUsername() == adminUser && !u.GetAccountZero() {
			t.Error("admin not marked as account 0")
		}
	}
	if !slices.Equal(names, []string{"admin", "ewa", "jan"}) {
		t.Errorf("users = %v; want [admin ewa jan]", names)
	}
	// Only SuperAdmin grants AAAdmin.
	_, err = janUsers.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{Username: "ola", Password: "ola-password-123", Roles: []string{rbac.AdminRole}})
	wantCode(t, err, connect.CodePermissionDenied)
	ola, err := janUsers.CreateUser(t.Context(), &adminaxisv1.CreateUserRequest{Username: "ola", Password: "ola-password-123", GivenName: "Test", Surname: "Osoba", Email: "test@firma.lan"})
	if err != nil || !slices.Equal(ola.GetUser().GetRoles(), []string{rbac.UserRole}) {
		t.Fatalf("CreateUser(ola) by jan = %v, %v", ola, err)
	}

	// Taking the role away ends jan's session at once.
	if _, err := adminUsers.UpdateUserRoles(t.Context(), &adminaxisv1.UpdateUserRolesRequest{Username: "jan"}); err != nil {
		t.Fatal(err)
	}
	_, err = janUsers.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{})
	wantCode(t, err, connect.CodeUnauthenticated)
}

func TestUnconfiguredDirectory(t *testing.T) {
	hash, _ := password.Hash("ewa-password-123")
	ts := newServer(t, false, directory.User{Username: "ewa", PasswordHash: hash, Groups: []string{rbac.AdminRole}})

	// Only account 0 can log in, even if another account has a role.
	authClient, _ := clients(ts, "")
	_, err := authClient.Login(t.Context(), &adminaxisv1.LoginRequest{Username: "ewa", Password: "ewa-password-123"})
	wantCode(t, err, connect.CodePermissionDenied)

	token := login(t, ts, adminUser, adminPass)
	_, adminUsers := clients(ts, token)
	_, err = adminUsers.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{})
	wantCode(t, err, connect.CodeFailedPrecondition)

	dirClient := directoryClient(ts, token)
	st, err := dirClient.GetDirectorySettings(t.Context(), &adminaxisv1.GetDirectorySettingsRequest{})
	if err != nil || st.GetSettings().GetMode() != adminaxisv1.DirectoryMode_DIRECTORY_MODE_UNSPECIFIED ||
		!slices.Equal(st.GetSettings().GetAvailableRoles(), []string{rbac.AdminRole, rbac.UserRole}) {
		t.Fatalf("GetDirectorySettings = %v, %v", st, err)
	}
	_, err = dirClient.ConfigureDirectory(t.Context(), &adminaxisv1.ConfigureDirectoryRequest{})
	wantCode(t, err, connect.CodeInvalidArgument)

	// validate_only checks and saves nothing.
	internal := &adminaxisv1.ConfigureDirectoryRequest_Internal{Internal: &adminaxisv1.InternalDirectory{}}
	ad := &adminaxisv1.ConfigureDirectoryRequest_ActiveDirectory{ActiveDirectory: &adminaxisv1.ActiveDirectory{
		Address: "127.0.0.1:1", BaseDn: "DC=firma,DC=lan", BindUser: "svc@firma.lan", BindPassword: "p"}}
	if v, err := dirClient.ConfigureDirectory(t.Context(), &adminaxisv1.ConfigureDirectoryRequest{Source: internal, ValidateOnly: true}); err != nil ||
		v.GetSettings().GetMode() != adminaxisv1.DirectoryMode_DIRECTORY_MODE_UNSPECIFIED {
		t.Fatalf("validate internal = %v, %v", v, err)
	}
	_, err = dirClient.ConfigureDirectory(t.Context(), &adminaxisv1.ConfigureDirectoryRequest{Source: ad, ValidateOnly: true})
	wantCode(t, err, connect.CodeFailedPrecondition) // nothing listens there
	if st, _ := dirClient.GetDirectorySettings(t.Context(), &adminaxisv1.GetDirectorySettingsRequest{}); st.GetSettings().GetMode() != adminaxisv1.DirectoryMode_DIRECTORY_MODE_UNSPECIFIED {
		t.Fatalf("validate_only saved something: %v", st)
	}

	res, err := dirClient.ConfigureDirectory(t.Context(), &adminaxisv1.ConfigureDirectoryRequest{
		Source: &adminaxisv1.ConfigureDirectoryRequest_Internal{Internal: &adminaxisv1.InternalDirectory{}},
	})
	if err != nil || res.GetSettings().GetMode() != adminaxisv1.DirectoryMode_DIRECTORY_MODE_INTERNAL || res.GetSettings().GetConfigureTime() == nil {
		t.Fatalf("ConfigureDirectory = %v, %v", res, err)
	}
	_, err = dirClient.ConfigureDirectory(t.Context(), &adminaxisv1.ConfigureDirectoryRequest{
		Source: &adminaxisv1.ConfigureDirectoryRequest_Internal{Internal: &adminaxisv1.InternalDirectory{}},
	})
	wantCode(t, err, connect.CodeFailedPrecondition)
	// Also when only testing, and before connecting to the controller.
	_, err = dirClient.ConfigureDirectory(t.Context(), &adminaxisv1.ConfigureDirectoryRequest{Source: ad, ValidateOnly: true})
	if ce := new(connect.Error); !errors.As(err, &ce) || !strings.Contains(ce.Message(), "already configured") {
		t.Fatalf("validate after configure = %v", err)
	}

	// Now everything works, and ewa can log in.
	if _, err := adminUsers.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{}); err != nil {
		t.Fatal(err)
	}
	login(t, ts, "ewa", "ewa-password-123")
}

func directoryClient(ts *httptest.Server, token string) adminaxisv1connect.DirectoryServiceClient {
	c := connect.NewClient(connecthttp.NewTransport(ts.Client(), ts.URL), func(next connect.ClientFunc) connect.ClientFunc {
		return func(ctx context.Context, spec connect.Spec) (connect.ClientStream, error) {
			info, _ := connect.CallInfoForClientContext(ctx)
			info.RequestHeader().Set("Authorization", "Bearer "+token)
			return next(ctx, spec)
		}
	})
	return adminaxisv1connect.NewDirectoryServiceClient(c)
}

func TestWhoAmIAndLogout(t *testing.T) {
	ts := newTestServer(t)
	token := login(t, ts, adminUser, adminPass)
	authClient, userClient := clients(ts, token)

	who, err := authClient.WhoAmI(t.Context(), &adminaxisv1.WhoAmIRequest{})
	if err != nil || who.GetUser().GetUsername() != adminUser {
		t.Fatalf("WhoAmI = %v, %v", who, err)
	}
	if _, err := authClient.Logout(t.Context(), &adminaxisv1.LogoutRequest{}); err != nil {
		t.Fatal(err)
	}
	_, err = userClient.ListUsers(t.Context(), &adminaxisv1.ListUsersRequest{})
	wantCode(t, err, connect.CodeUnauthenticated)
}

func TestHealth(t *testing.T) {
	ts := newTestServer(t)
	res, err := ts.Client().Get(ts.URL + server.HealthPath)
	if err != nil {
		t.Fatal(err)
	}
	defer res.Body.Close()
	if res.StatusCode != http.StatusOK {
		t.Fatalf("health status = %d", res.StatusCode)
	}
	if res.ProtoMajor != 2 {
		t.Errorf("protocol = %s; want HTTP/2", res.Proto)
	}
}
