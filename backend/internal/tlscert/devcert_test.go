package tlscert

import (
	"os"
	"path/filepath"
	"testing"
)

func TestEnsureDevCertReplacesDamagedFiles(t *testing.T) {
	dir := t.TempDir()
	// What a power failure can leave behind: both files present but empty.
	for _, f := range []string{DevCertFile, DevKeyFile} {
		if err := os.WriteFile(filepath.Join(dir, f), nil, 0o600); err != nil {
			t.Fatal(err)
		}
	}
	if _, _, err := EnsureDevCert(dir); err != nil {
		t.Fatalf("EnsureDevCert with empty files = %v; want a new certificate", err)
	}
	if _, _, err := EnsureDevCert(dir); err != nil {
		t.Fatalf("second EnsureDevCert = %v", err)
	}
}
