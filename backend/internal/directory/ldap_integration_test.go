package directory

import (
	"context"
	"crypto/x509"
	"errors"
	"os"
	"os/exec"
	"path/filepath"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/go-ldap/ldap/v3"

	"github.com/BioNature/adminaxis/backend/internal/password"
	"github.com/BioNature/adminaxis/backend/internal/pki"
)

// TestLDAPIntegration runs the real AdminAxis OpenLDAP image. It is skipped
// unless ADMINAXIS_TEST_LDAP_IMAGE names the image, e.g.
//
//	ADMINAXIS_TEST_LDAP_IMAGE=localhost/adminaxis-openldap:dev go test ./internal/directory/
//
// The container engine is podman or docker (ADMINAXIS_TEST_ENGINE overrides).
func TestLDAPIntegration(t *testing.T) {
	image := os.Getenv("ADMINAXIS_TEST_LDAP_IMAGE")
	if image == "" {
		t.Skip("ADMINAXIS_TEST_LDAP_IMAGE not set")
	}
	engine := os.Getenv("ADMINAXIS_TEST_ENGINE")
	if engine == "" {
		engine = "podman"
		if _, err := exec.LookPath(engine); err != nil {
			engine = "docker"
		}
	}

	const (
		base       = "dc=adminaxis,dc=internal"
		serverName = "openldap.adminaxis-system.svc"
		servicePW  = "service-password-for-tests"
	)
	ca, err := pki.EnsureCA(filepath.Join(t.TempDir(), "ca"))
	if err != nil {
		t.Fatal(err)
	}
	certPEM, keyPEM, err := ca.Issue([]string{serverName}, 24*time.Hour)
	if err != nil {
		t.Fatal(err)
	}
	tlsDir := t.TempDir()
	for name, data := range map[string][]byte{"tls.crt": certPEM, "tls.key": keyPEM, "ca.crt": ca.CertPEM} {
		// Readable by the container's unprivileged ldap user.
		if err := os.WriteFile(filepath.Join(tlsDir, name), data, 0o644); err != nil {
			t.Fatal(err)
		}
	}
	if err := os.Chmod(tlsDir, 0o755); err != nil {
		t.Fatal(err)
	}
	serviceHash, err := password.Hash(servicePW)
	if err != nil {
		t.Fatal(err)
	}

	// Same limits as in k3s: containerd allows a huge number of open files
	// and the pod has a 256 MiB memory limit (slapd was once OOM-killed).
	out, err := exec.Command(engine, "run", "-d", "--rm", "-p", "127.0.0.1::1636",
		"--ulimit", "nofile=1048576:1048576", "--memory", "256m",
		"-v", tlsDir+":/etc/openldap/tls:ro,Z",
		"-e", "LDAP_BASE_DN="+base,
		"-e", "LDAP_SERVICE_PASSWORD_HASH="+LDAPPasswordValue(serviceHash),
		image).CombinedOutput()
	if err != nil {
		t.Fatalf("%s run: %v\n%s", engine, err, out)
	}
	id := strings.TrimSpace(string(out))
	t.Cleanup(func() {
		if t.Failed() {
			logs, _ := exec.Command(engine, "logs", id).CombinedOutput()
			t.Logf("container logs:\n%s", logs)
		}
		_ = exec.Command(engine, "rm", "-f", id).Run()
	})
	portOut, err := exec.Command(engine, "port", id, "1636/tcp").Output()
	if err != nil {
		t.Fatal(err)
	}
	addr := strings.TrimSpace(strings.Split(string(portOut), "\n")[0])
	addr = strings.Replace(addr, "0.0.0.0", "127.0.0.1", 1)

	pool := x509.NewCertPool()
	pool.AddCert(ca.Cert)
	d := NewLDAP(LDAPConfig{
		Addr: addr, ServerName: serverName, RootCAs: pool, BaseDN: base,
		ServiceDN: "cn=adminaxis-control-plane," + base, ServicePassword: servicePW,
		AdminUser: "admin", Timeout: 5 * time.Second,
	})
	ctx := context.Background()

	deadline := time.Now().Add(30 * time.Second)
	for {
		if err = d.Ping(ctx); err == nil {
			break
		}
		if time.Now().After(deadline) {
			t.Fatalf("OpenLDAP did not come up: %v", err)
		}
		time.Sleep(300 * time.Millisecond)
	}

	// Wrong certificate name must be refused.
	bad := NewLDAP(LDAPConfig{Addr: addr, ServerName: "other.example", RootCAs: pool, BaseDN: base,
		ServiceDN: "cn=adminaxis-control-plane," + base, ServicePassword: servicePW, Timeout: 5 * time.Second})
	if err := bad.Ping(ctx); err == nil {
		t.Error("connection with a wrong server name was accepted")
	}
	// Plain LDAP (no TLS) is not offered at all.
	if c, err := ldap.DialURL("ldap://" + addr); err == nil {
		if err := c.Bind("cn=adminaxis-control-plane,"+base, servicePW); err == nil {
			t.Error("plain LDAP bind succeeded")
		}
		c.Close()
	}

	adminHash, _ := password.Hash("konto-zero-haslo")
	r, err := d.Bootstrap(ctx, adminHash)
	if err != nil || !r.AdminCreated || len(r.Created) != 5 {
		t.Fatalf("Bootstrap = %+v, %v; want 5 entries with account 0", r, err)
	}
	r, err = d.Bootstrap(ctx, "")
	if err != nil || len(r.Created) != 0 {
		t.Fatalf("second Bootstrap = %+v, %v; want nothing created", r, err)
	}

	u, err := d.Authenticate(ctx, "admin", "konto-zero-haslo")
	if err != nil || !u.AccountZero || !u.IsSuper() || u.DisplayName != "Konto 0 (administrator)" || u.CreatedAt.IsZero() {
		t.Fatalf("Authenticate(admin) = %+v, %v", u, err)
	}
	for _, c := range []struct{ user, pw string }{{"admin", "zle-haslo"}, {"admin", ""}, {"nikt", "konto-zero-haslo"}, {"", "x"}} {
		if _, err := d.Authenticate(ctx, c.user, c.pw); !errors.Is(err, ErrInvalidCredentials) {
			t.Errorf("Authenticate(%q, %q) = %v; want ErrInvalidCredentials", c.user, c.pw, err)
		}
	}

	janHash, _ := password.Hash("haslo-jana-123")
	if err := d.CreateUser(ctx, User{Username: "jan", DisplayName: "Jan Kowalski", Email: "jan@firma.lan", PasswordHash: janHash}); err != nil {
		t.Fatal(err)
	}
	if err := d.CreateUser(ctx, User{Username: "jan", PasswordHash: janHash}); !errors.Is(err, ErrAlreadyExists) {
		t.Errorf("duplicate CreateUser = %v; want ErrAlreadyExists", err)
	}
	jan, err := d.Authenticate(ctx, "jan", "haslo-jana-123")
	if err != nil || jan.IsSuper() || jan.CanLogIn() || jan.Email != "jan@firma.lan" {
		t.Fatalf("Authenticate(jan) = %+v, %v; want a visible-only user with e-mail", jan, err)
	}
	if _, err := d.GetUser(ctx, "brak"); !errors.Is(err, ErrNotFound) {
		t.Errorf("GetUser(brak) = %v; want ErrNotFound", err)
	}

	// Roles are groups: SetRoles adds jan to AASuper, and removing the last
	// member deletes a group (groupOfNames cannot be empty).
	if err := d.SetRoles(ctx, "jan", []string{RoleSuper, "AAMagic"}); err != nil {
		t.Fatal(err)
	}
	list, err := d.ListUsers(ctx)
	if err != nil || len(list) != 2 || list[0].Username != "admin" || !slices.Equal(list[1].Roles, []string{RoleSuper}) {
		t.Fatalf("ListUsers = %+v, %v; want admin and jan with AASuper", list, err)
	}
	if err := d.SetRoles(ctx, "jan", nil); err != nil {
		t.Fatal(err)
	}
	if jan, _ := d.GetUser(ctx, "jan"); len(jan.Roles) != 0 {
		t.Fatalf("jan roles after removal = %v", jan.Roles)
	}
	if admin, _ := d.GetUser(ctx, "admin"); !admin.HasRole(RoleSuper) {
		t.Fatal("account 0 lost AASuper when jan was removed")
	}
	if err := d.SetRoles(ctx, "brak", []string{RoleSuper}); !errors.Is(err, ErrNotFound) {
		t.Errorf("SetRoles(brak) = %v; want ErrNotFound", err)
	}
	olaHash, _ := password.Hash("haslo-oli-1234")
	if err := d.CreateUser(ctx, User{Username: "ola", PasswordHash: olaHash, Roles: []string{RoleSuper}}); err != nil {
		t.Fatal(err)
	}
	if ola, err := d.Authenticate(ctx, "ola", "haslo-oli-1234"); err != nil || !ola.IsSuper() {
		t.Fatalf("ola created with AASuper = %+v, %v", ola, err)
	}

	// Users can only log in: a user bind must not read the directory.
	uc, err := d.dial()
	if err != nil {
		t.Fatal(err)
	}
	if err := uc.Bind(d.userDN("jan"), "haslo-jana-123"); err != nil {
		t.Fatal(err)
	}
	res, err := uc.Search(ldap.NewSearchRequest(base, ldap.ScopeWholeSubtree, ldap.NeverDerefAliases, 0, 5, false,
		"(objectClass=*)", []string{"userPassword"}, nil))
	if err == nil && len(res.Entries) > 0 {
		t.Errorf("user bind can read %d entries", len(res.Entries))
	}
	uc.Close()

	newHash, _ := password.Hash("nowe-haslo-konta-0")
	if err := d.SetPasswordHash(ctx, "admin", newHash); err != nil {
		t.Fatal(err)
	}
	if _, err := d.Authenticate(ctx, "admin", "nowe-haslo-konta-0"); err != nil {
		t.Errorf("login with reset password: %v", err)
	}
	if _, err := d.Authenticate(ctx, "admin", "konto-zero-haslo"); !errors.Is(err, ErrInvalidCredentials) {
		t.Errorf("old password still works after reset: %v", err)
	}

	// The directory is down: errors must not look like bad credentials.
	_ = exec.Command(engine, "stop", "-t", "1", id).Run()
	if _, err := d.Authenticate(ctx, "admin", "nowe-haslo-konta-0"); err == nil || errors.Is(err, ErrInvalidCredentials) {
		t.Errorf("Authenticate with OpenLDAP stopped = %v; want a connection error", err)
	}
}
