package auth

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"sync"
	"time"
)

// Sessions is an in-memory session store.
//
// Temporary solution (plan-backendu.md, step 4): sessions are lost on
// restart, and the final model is decided together with the identity layer.
//
// Tokens are 32 random bytes. Only their SHA-256 is kept, so a memory dump
// does not reveal usable tokens.
type Sessions struct {
	ttl time.Duration
	now func() time.Time

	mu       sync.Mutex
	sessions map[[sha256.Size]byte]session
}

type session struct {
	username string
	expires  time.Time
}

// NewSessions returns a store whose sessions last ttl.
func NewSessions(ttl time.Duration) *Sessions {
	return &Sessions{ttl: ttl, now: time.Now, sessions: make(map[[sha256.Size]byte]session)}
}

// Create opens a session for username and returns its token and expiry.
func (s *Sessions) Create(username string) (token string, expires time.Time, err error) {
	raw := make([]byte, 32)
	if _, err := rand.Read(raw); err != nil {
		return "", time.Time{}, err
	}
	token = base64.RawURLEncoding.EncodeToString(raw)
	now := s.now()
	expires = now.Add(s.ttl)

	s.mu.Lock()
	defer s.mu.Unlock()
	for k, v := range s.sessions { // drop expired sessions so the map cannot grow forever
		if !now.Before(v.expires) {
			delete(s.sessions, k)
		}
	}
	s.sessions[sha256.Sum256([]byte(token))] = session{username: username, expires: expires}
	return token, expires, nil
}

// Lookup returns the username of a valid session.
func (s *Sessions) Lookup(token string) (username string, ok bool) {
	if token == "" {
		return "", false
	}
	key := sha256.Sum256([]byte(token))
	s.mu.Lock()
	defer s.mu.Unlock()
	sess, ok := s.sessions[key]
	if !ok {
		return "", false
	}
	if !s.now().Before(sess.expires) {
		delete(s.sessions, key)
		return "", false
	}
	return sess.username, true
}

// Delete ends a session. Deleting an unknown token is not an error.
func (s *Sessions) Delete(token string) {
	key := sha256.Sum256([]byte(token))
	s.mu.Lock()
	defer s.mu.Unlock()
	delete(s.sessions, key)
}
