package dirsettings

import (
	"errors"
	"os"
	"path/filepath"
	"testing"
	"time"
)

func TestConfigureOnceAndReload(t *testing.T) {
	path := filepath.Join(t.TempDir(), "etc", "directory.json")
	s, err := Open(path)
	if err != nil || s.Configured() {
		t.Fatalf("fresh store: configured=%v err=%v", s.Configured(), err)
	}
	if _, err := s.Configure(Settings{Mode: Internal}, time.Now()); err != nil {
		t.Fatal(err)
	}
	if _, err := s.Configure(Settings{Mode: ActiveDirectory}, time.Now()); !errors.Is(err, ErrAlreadyConfigured) {
		t.Fatalf("second Configure = %v; want ErrAlreadyConfigured", err)
	}
	again, err := Open(path)
	if err != nil || again.Get().Mode != Internal || again.Get().ConfiguredAt.IsZero() {
		t.Fatalf("reloaded = %+v, %v", again.Get(), err)
	}
	if st, _ := os.Stat(path); st.Mode().Perm() != 0o600 {
		t.Errorf("mode %v; want 0600", st.Mode().Perm())
	}
}

func TestOpenRejectsUnknownMode(t *testing.T) {
	path := filepath.Join(t.TempDir(), "directory.json")
	os.WriteFile(path, []byte(`{"mode":"magic"}`), 0o600)
	if _, err := Open(path); err == nil {
		t.Fatal("unknown mode accepted")
	}
}

func TestExternalSettingsCanChange(t *testing.T) {
	path := filepath.Join(t.TempDir(), "directory.json")
	s, _ := Open(path)
	first, err := s.Configure(Settings{Mode: ActiveDirectory, AD: &ADConfig{Addr: "dc:636", BindPassword: "a"}}, time.Now().Add(-time.Hour))
	if err != nil {
		t.Fatal(err)
	}
	// New password: allowed, the original configuration time is kept.
	next, err := s.Configure(Settings{Mode: ActiveDirectory, AD: &ADConfig{Addr: "dc:636", BindPassword: "b"}}, time.Now())
	if err != nil || !next.ConfiguredAt.Equal(first.ConfiguredAt) {
		t.Fatalf("reconfigure = %+v, %v", next, err)
	}
	for _, m := range []Mode{Internal, ExternalLDAP} {
		if _, err := s.Configure(Settings{Mode: m}, time.Now()); !errors.Is(err, ErrAlreadyConfigured) {
			t.Fatalf("active-directory -> %s = %v; want ErrAlreadyConfigured", m, err)
		}
	}
	again, _ := Open(path)
	if again.Get().AD == nil || again.Get().AD.BindPassword != "b" {
		t.Fatalf("reloaded = %+v", again.Get())
	}
}

func TestEmailPattern(t *testing.T) {
	s, err := Open(filepath.Join(t.TempDir(), "directory.json"))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := s.Configure(Settings{Mode: ActiveDirectory, AD: &ADConfig{BaseDN: "OU=Biuro, OU=Firma,DC=Firma,DC=lan"}}, time.Now()); err != nil {
		t.Fatal(err)
	}
	if got := s.Get().Email("jan"); got != "" {
		t.Fatalf("without a pattern: %q", got)
	}
	st, err := s.SetEmailPattern(&EmailPattern{Scheme: EmailLoginAtDomain})
	if err != nil || st.Email("jan.kowalski") != "jan.kowalski@firma.lan" {
		t.Fatalf("AD domain: %v %v", st.Email("jan.kowalski"), err)
	}
	// A new connection keeps the pattern.
	if _, err := s.Configure(Settings{Mode: ActiveDirectory, AD: &ADConfig{BaseDN: "DC=firma,DC=lan"}}, time.Now()); err != nil {
		t.Fatal(err)
	}
	if s.Get().Email("ewa") != "ewa@firma.lan" {
		t.Fatalf("after reconfigure: %q", s.Get().Email("ewa"))
	}
	if _, err := s.SetEmailPattern(&EmailPattern{Scheme: EmailLoginAtDomain, Domain: "firma"}); !errors.Is(err, ErrBadEmailDomain) {
		t.Fatalf("one-label domain: %v", err)
	}
	if st, _ := s.SetEmailPattern(nil); st.Email("ewa") != "" {
		t.Fatal("turned off, still makes addresses")
	}
}
