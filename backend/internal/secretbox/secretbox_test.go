package secretbox

import (
	"bytes"
	"os"
	"path/filepath"
	"testing"
)

func TestSealOpen(t *testing.T) {
	path := filepath.Join(t.TempDir(), "sub", "secret.key")
	b, err := LoadOrCreate(path)
	if err != nil {
		t.Fatal(err)
	}
	if fi, err := os.Stat(path); err != nil || fi.Mode().Perm() != 0o600 || fi.Size() != keySize {
		t.Fatalf("key file: %v %v", fi, err)
	}
	sealed := b.Seal([]byte("hasło"))
	if bytes.Contains(sealed, []byte("hasło")) {
		t.Fatal("plain text in sealed value")
	}
	// The same key file again: opens.
	b2, err := LoadOrCreate(path)
	if err != nil {
		t.Fatal(err)
	}
	if got, err := b2.Open(sealed); err != nil || string(got) != "hasło" {
		t.Fatalf("Open = %q, %v", got, err)
	}
	// Another key, damaged value: ErrCorrupt.
	if _, err := Ephemeral().Open(sealed); err != ErrCorrupt {
		t.Fatalf("other key: %v", err)
	}
	sealed[len(sealed)-1] ^= 1
	if _, err := b.Open(sealed); err != ErrCorrupt {
		t.Fatalf("damaged: %v", err)
	}
	if _, err := b.Open(nil); err != ErrCorrupt {
		t.Fatalf("empty: %v", err)
	}
}
