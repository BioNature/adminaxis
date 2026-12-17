// Package password hashes and verifies passwords with argon2id.
//
// Hashes use the PHC string format understood by other tools:
//
//	$argon2id$v=19$m=65536,t=3,p=4$<salt>$<hash>
package password

import (
	"crypto/rand"
	"crypto/subtle"
	"encoding/base64"
	"errors"
	"fmt"
	"strings"
	"sync"

	"golang.org/x/crypto/argon2"
)

// Parameters from RFC 9106, section 4 (second recommended option):
// 64 MiB of memory, 3 passes, 4 lanes.
const (
	memoryKiB  = 64 * 1024
	iterations = 3
	threads    = 4
	saltLen    = 16
	keyLen     = 32
)

// MinLength is the shortest password accepted for new accounts.
const MinLength = 12

var errMalformed = errors.New("password: malformed hash")

var b64 = base64.RawStdEncoding

// Hash returns an encoded argon2id hash of pw with a random salt.
func Hash(pw string) (string, error) {
	salt := make([]byte, saltLen)
	if _, err := rand.Read(salt); err != nil {
		return "", err
	}
	key := argon2.IDKey([]byte(pw), salt, iterations, memoryKiB, threads, keyLen)
	return fmt.Sprintf("$argon2id$v=%d$m=%d,t=%d,p=%d$%s$%s",
		argon2.Version, memoryKiB, iterations, threads, b64.EncodeToString(salt), b64.EncodeToString(key)), nil
}

// Verify reports whether pw matches the encoded hash. The comparison takes
// constant time. Parameters are read from the hash, so hashes made with older
// parameters keep working.
func Verify(pw, encoded string) (bool, error) {
	parts := strings.Split(encoded, "$")
	// "", "argon2id", "v=19", "m=..,t=..,p=..", salt, hash
	if len(parts) != 6 || parts[1] != "argon2id" {
		return false, errMalformed
	}
	var version int
	if _, err := fmt.Sscanf(parts[2], "v=%d", &version); err != nil || version != argon2.Version {
		return false, errMalformed
	}
	var m, t uint32
	var p uint8
	if _, err := fmt.Sscanf(parts[3], "m=%d,t=%d,p=%d", &m, &t, &p); err != nil {
		return false, errMalformed
	}
	salt, err := b64.DecodeString(parts[4])
	if err != nil {
		return false, errMalformed
	}
	want, err := b64.DecodeString(parts[5])
	if err != nil || len(want) == 0 {
		return false, errMalformed
	}
	got := argon2.IDKey([]byte(pw), salt, t, m, p, uint32(len(want)))
	return subtle.ConstantTimeCompare(got, want) == 1, nil
}

// dummyHash is verified against when a login names an unknown user, so that
// the response takes as long as for a known user and does not reveal which
// usernames exist.
var dummyHash = sync.OnceValue(func() string {
	h, err := Hash("adminaxis-dummy-password")
	if err != nil {
		panic(err)
	}
	return h
})

// VerifyDummy spends the same time as Verify and always reports false.
func VerifyDummy(pw string) {
	_, _ = Verify(pw, dummyHash())
}
