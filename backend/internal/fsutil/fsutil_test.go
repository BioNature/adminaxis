package fsutil

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestWriteFileAndMoveAside(t *testing.T) {
	dir := t.TempDir()
	p := filepath.Join(dir, "conf.json")
	if err := WriteFile(p, []byte("one"), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := WriteFile(p, []byte("two"), 0o600); err != nil {
		t.Fatal(err)
	}
	b, _ := os.ReadFile(p)
	st, _ := os.Stat(p)
	if string(b) != "two" || st.Mode().Perm() != 0o600 {
		t.Fatalf("content %q mode %v; want two, 0600", b, st.Mode().Perm())
	}
	entries, _ := os.ReadDir(dir)
	if len(entries) != 1 {
		t.Fatalf("temporary files left behind: %v", entries)
	}
	dst, err := MoveAside(p)
	if err != nil || !strings.HasPrefix(filepath.Base(dst), "conf.json.broken-") {
		t.Fatalf("MoveAside = %q, %v", dst, err)
	}
	if _, err := os.Stat(p); !os.IsNotExist(err) {
		t.Error("original still present after MoveAside")
	}
}
