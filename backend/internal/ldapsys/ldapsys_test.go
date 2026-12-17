package ldapsys

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/BioNature/adminaxis/backend/internal/k3s"
	"github.com/BioNature/adminaxis/backend/internal/pki"
)

func TestConfigRoundTrip(t *testing.T) {
	path := filepath.Join(t.TempDir(), "etc", "ldap.json")
	in := Config{BaseDN: DefaultBaseDN, ServicePassword: "sekret", Addr: "10.43.0.5:636", AdminUser: "admin", AdminGroup: "AASuper"}
	if err := SaveConfig(path, in); err != nil {
		t.Fatal(err)
	}
	st, err := os.Stat(path)
	if err != nil || st.Mode().Perm() != 0o600 {
		t.Fatalf("config mode = %v, %v; want 0600", st.Mode().Perm(), err)
	}
	out, err := LoadConfig(path)
	if err != nil || out != in {
		t.Fatalf("LoadConfig = %+v, %v; want %+v", out, err, in)
	}
	if _, err := LoadConfig(filepath.Join(t.TempDir(), "none.json")); !os.IsNotExist(err) {
		t.Errorf("missing config error = %v; want not-exist", err)
	}
}

func TestRender(t *testing.T) {
	cfg := Config{BaseDN: `dc=firma,dc=internal`, ServicePasswordHash: "{ARGON2}$argon2id$x", Image: ImageRepo + ":v1.2.3"}
	out, err := Render(cfg, []byte("CERT"), []byte("KEY"), []byte("CA"))
	if err != nil {
		t.Fatal(err)
	}
	s := string(out)
	for _, want := range []string{
		"kind: StatefulSet", "image: localhost/adminaxis-openldap:v1.2.3", `value: "dc=firma,dc=internal"`,
		"namespace: adminaxis-system", "tls.key: S0VZ", "runAsNonRoot: true", "readOnlyRootFilesystem: true",
	} {
		if !strings.Contains(s, want) {
			t.Errorf("manifest does not contain %q", want)
		}
	}
	if strings.Contains(s, "argon2id") || strings.Contains(s, "<no value>") {
		t.Error("manifest leaks a raw secret or has an unfilled field")
	}
}

func TestCheckWithoutAndWithDamagedConfig(t *testing.T) {
	dir := t.TempDir()
	d := &Deployer{ConfigPath: filepath.Join(dir, "ldap.json"), CADir: filepath.Join(dir, "ca")}
	if st, _, err := d.Check(t.Context(), "img:v1"); st != NotDeployed || err != nil {
		t.Fatalf("Check without config = %v, %v; want NotDeployed", st, err)
	}
	if err := os.WriteFile(d.ConfigPath, nil, 0o600); err != nil {
		t.Fatal(err)
	}
	if st, _, err := d.Check(t.Context(), "img:v1"); st != Broken || err == nil {
		t.Fatalf("Check with empty config = %v, %v; want Broken", st, err)
	}
}

func TestCertExpiresWithin(t *testing.T) {
	ca, err := pki.EnsureCA(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	certPEM, _, err := ca.Issue([]string{"x"}, 90*24*time.Hour)
	if err != nil {
		t.Fatal(err)
	}
	if k3s.CertExpiresWithin(certPEM, 60*24*time.Hour) {
		t.Error("90-day certificate reported as expiring within 60 days")
	}
	if !k3s.CertExpiresWithin(certPEM, 100*24*time.Hour) || !k3s.CertExpiresWithin(nil, time.Hour) {
		t.Error("expiring or missing certificate not reported")
	}
}
