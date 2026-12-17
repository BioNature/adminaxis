package ldapsys

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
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
