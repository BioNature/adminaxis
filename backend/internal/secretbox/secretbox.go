// Package secretbox encrypts small secrets that the Control Plane keeps in
// its database (e.g. the SMS gateway password), so that a copy of the
// database alone does not reveal them. The key is a file on the server,
// readable only by root.
package secretbox

import (
	"crypto/aes"
	"crypto/cipher"
	"crypto/rand"
	"errors"
	"fmt"
	"os"
	"path/filepath"

	"github.com/BioNature/adminaxis/backend/internal/fsutil"
)

const (
	keySize = 32 // AES-256
	version = 1  // first byte of every sealed value
)

// Box seals and opens secrets with one key (AES-256-GCM).
type Box struct{ aead cipher.AEAD }

// ErrCorrupt means a sealed value cannot be opened: it was damaged or sealed
// with another key (e.g. the key file was replaced).
var ErrCorrupt = errors.New("secretbox: cannot decrypt (damaged value or another key)")

// New returns a Box using key (32 bytes).
func New(key []byte) (*Box, error) {
	if len(key) != keySize {
		return nil, fmt.Errorf("secretbox: key must have %d bytes, has %d", keySize, len(key))
	}
	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, err
	}
	aead, err := cipher.NewGCM(block)
	if err != nil {
		return nil, err
	}
	return &Box{aead: aead}, nil
}

// Ephemeral returns a Box with a random key that is not stored anywhere
// (development without a database: secrets live only in memory anyway).
func Ephemeral() *Box {
	b, err := New(randomKey())
	if err != nil {
		panic(err)
	}
	return b
}

func randomKey() []byte {
	k := make([]byte, keySize)
	if _, err := rand.Read(k); err != nil {
		panic(err)
	}
	return k
}

// LoadOrCreate reads the key file at path, creating it (0600) with a new
// random key when it does not exist.
func LoadOrCreate(path string) (*Box, error) {
	key, err := os.ReadFile(path)
	if errors.Is(err, os.ErrNotExist) {
		key = randomKey()
		if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
			return nil, err
		}
		if err := fsutil.WriteFile(path, key, 0o600); err != nil {
			return nil, fmt.Errorf("klucz szyfrowania %s: %w", path, err)
		}
	} else if err != nil {
		return nil, fmt.Errorf("klucz szyfrowania %s: %w", path, err)
	}
	b, err := New(key)
	if err != nil {
		return nil, fmt.Errorf("klucz szyfrowania %s: %w", path, err)
	}
	return b, nil
}

// Seal encrypts plain. The result starts with a version byte and the nonce.
func (b *Box) Seal(plain []byte) []byte {
	nonce := make([]byte, b.aead.NonceSize())
	if _, err := rand.Read(nonce); err != nil {
		panic(err)
	}
	out := append([]byte{version}, nonce...)
	return b.aead.Seal(out, nonce, plain, []byte{version})
}

// Open decrypts a value made by Seal.
func (b *Box) Open(sealed []byte) ([]byte, error) {
	n := b.aead.NonceSize()
	if len(sealed) < 1+n || sealed[0] != version {
		return nil, ErrCorrupt
	}
	plain, err := b.aead.Open(nil, sealed[1:1+n], sealed[1+n:], []byte{version})
	if err != nil {
		return nil, ErrCorrupt
	}
	return plain, nil
}
