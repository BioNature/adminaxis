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
	if _, err := s.Configure(Internal, time.Now()); err != nil {
		t.Fatal(err)
	}
	if _, err := s.Configure(ActiveDirectory, time.Now()); !errors.Is(err, ErrAlreadyConfigured) {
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
