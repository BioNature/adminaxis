package pgsys

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestRender(t *testing.T) {
	cfg := Config{Image: ImageRepo + ":v1.2.3", SuperuserPassword: "SUPERSECRET"}
	out, err := Render(cfg, []byte("CERT"), []byte("KEY"), []byte("CA"))
	if err != nil {
		t.Fatal(err)
	}
	s := string(out)
	for _, want := range []string{
		"kind: StatefulSet", "image: localhost/adminaxis-postgres:v1.2.3", "namespace: adminaxis-system",
		"tls.key: S0VZ", "runAsNonRoot: true", "readOnlyRootFilesystem: true", "runAsUser: 70",
		`"ssl=on"`, `"hba_file=/etc/postgresql/hba/pg_hba.conf"`, `hostssl adminaxis  adminaxis`,
		"superuser-password: U1VQRVJTRUNSRVQ=",
	} {
		if !strings.Contains(s, want) {
			t.Errorf("manifest does not contain %q", want)
		}
	}
	if strings.Contains(s, "SUPERSECRET") || strings.Contains(s, "<no value>") {
		t.Error("manifest leaks a raw secret or has an unfilled field")
	}
}

func TestHBARefusesPlainConnections(t *testing.T) {
	for _, line := range strings.Split(HBA, "\n") {
		f := strings.Fields(line)
		if len(f) == 0 || strings.HasPrefix(f[0], "#") {
			continue
		}
		if f[0] != "local" && f[0] != "hostssl" {
			t.Errorf("pg_hba line %q allows connections without TLS", line)
		}
		if f[0] == "local" && f[2] != "postgres" {
			t.Errorf("pg_hba line %q: only the superuser may use the local socket", line)
		}
		if f[len(f)-1] == "trust" || f[len(f)-1] == "password" || f[len(f)-1] == "md5" {
			t.Errorf("pg_hba line %q uses a weak method", line)
		}
	}
}

func TestCheckWithoutAndWithDamagedConfig(t *testing.T) {
	dir := t.TempDir()
	d := &Deployer{ConfigPath: filepath.Join(dir, "db.json"), CADir: filepath.Join(dir, "ca")}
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

func TestConfigRoundTrip(t *testing.T) {
	path := filepath.Join(t.TempDir(), "etc", "db.json")
	in := Config{Addr: "10.43.0.9:5432", Password: "p", Database: Database, User: User}
	if err := SaveConfig(path, in); err != nil {
		t.Fatal(err)
	}
	if st, err := os.Stat(path); err != nil || st.Mode().Perm() != 0o600 {
		t.Fatalf("config mode = %v, %v; want 0600", st.Mode().Perm(), err)
	}
	out, err := LoadConfig(path)
	if err != nil || out != in {
		t.Fatalf("LoadConfig = %+v, %v; want %+v", out, err, in)
	}
}
