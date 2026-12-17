package auth

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"sync"
	"time"
)

// SessionStore keeps login sessions. Production uses PostgreSQL (sessions
// survive restarts); the in-memory store is for tests and development.
//
// Tokens are 32 random bytes. Stores keep only their SHA-256, so a dump of
// the store does not reveal usable tokens.
type SessionStore interface {
	// Create opens a session for username and returns its token and expiry.
	Create(ctx context.Context, username string) (token string, expires time.Time, err error)
	// Lookup returns the username of a valid session; ok is false for an
	// unknown or expired token. err means the store itself failed.
	Lookup(ctx context.Context, token string) (username string, ok bool, err error)
	// Delete ends a session. Deleting an unknown token is not an error.
	Delete(ctx context.Context, token string) error
	// TTL is how long new sessions last.
	TTL() time.Duration
}

// NewToken returns a new random session token and the hash stores keep.
func NewToken() (token string, hash [sha256.Size]byte, err error) {
	raw := make([]byte, 32)
	if _, err := rand.Read(raw); err != nil {
		return "", hash, err
	}
	token = base64.RawURLEncoding.EncodeToString(raw)
	return token, HashToken(token), nil
}

// HashToken returns what stores keep instead of the token.
func HashToken(token string) [sha256.Size]byte { return sha256.Sum256([]byte(token)) }

// MemorySessions is an in-memory SessionStore: sessions are lost on restart.
type MemorySessions struct {
	ttl time.Duration
	now func() time.Time

	mu       sync.Mutex
	sessions map[[sha256.Size]byte]session
}

type session struct {
	username string
	expires  time.Time
}

var _ SessionStore = (*MemorySessions)(nil)

// NewMemorySessions returns a store whose sessions last ttl.
func NewMemorySessions(ttl time.Duration) *MemorySessions {
	return &MemorySessions{ttl: ttl, now: time.Now, sessions: make(map[[sha256.Size]byte]session)}
}

func (s *MemorySessions) TTL() time.Duration { return s.ttl }

func (s *MemorySessions) Create(_ context.Context, username string) (string, time.Time, error) {
	token, key, err := NewToken()
	if err != nil {
		return "", time.Time{}, err
	}
	now := s.now()
	expires := now.Add(s.ttl)

	s.mu.Lock()
	defer s.mu.Unlock()
	for k, v := range s.sessions { // drop expired sessions so the map cannot grow forever
		if !now.Before(v.expires) {
			delete(s.sessions, k)
		}
	}
	s.sessions[key] = session{username: username, expires: expires}
	return token, expires, nil
}

func (s *MemorySessions) Lookup(_ context.Context, token string) (string, bool, error) {
	if token == "" {
		return "", false, nil
	}
	key := HashToken(token)
	s.mu.Lock()
	defer s.mu.Unlock()
	sess, ok := s.sessions[key]
	if !ok {
		return "", false, nil
	}
	if !s.now().Before(sess.expires) {
		delete(s.sessions, key)
		return "", false, nil
	}
	return sess.username, true, nil
}

func (s *MemorySessions) Delete(_ context.Context, token string) error {
	key := HashToken(token)
	s.mu.Lock()
	defer s.mu.Unlock()
	delete(s.sessions, key)
	return nil
}
