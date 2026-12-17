package directory

import (
	"context"
	"slices"
	"strings"
	"sync"

	"github.com/BioNature/adminaxis/backend/internal/password"
)

// Memory is an in-memory Directory. Its contents are lost on restart; it is
// meant for developing the API and the panel before OpenLDAP is wired in.
type Memory struct {
	mu    sync.RWMutex
	users map[string]User
}

var _ Directory = (*Memory)(nil)

// NewMemory returns an in-memory directory seeded with the given users
// (typically account 0, the first administrator).
func NewMemory(seed ...User) *Memory {
	m := &Memory{users: make(map[string]User, len(seed))}
	for _, u := range seed {
		m.users[u.Username] = u
	}
	return m
}

func (m *Memory) Authenticate(_ context.Context, username, pw string) (User, error) {
	m.mu.RLock()
	u, ok := m.users[username]
	m.mu.RUnlock()
	if !ok || pw == "" {
		password.VerifyDummy(pw) // same timing as a real check
		return User{}, ErrInvalidCredentials
	}
	if ok, err := password.Verify(pw, u.PasswordHash); err != nil || !ok {
		return User{}, ErrInvalidCredentials
	}
	return withoutHash(u), nil
}

func (m *Memory) GetUser(_ context.Context, username string) (User, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	u, ok := m.users[username]
	if !ok {
		return User{}, ErrNotFound
	}
	return withoutHash(u), nil
}

func withoutHash(u User) User {
	u.PasswordHash = ""
	return u
}

func (m *Memory) ListUsers(_ context.Context) ([]User, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	out := make([]User, 0, len(m.users))
	for _, u := range m.users {
		out = append(out, withoutHash(u))
	}
	slices.SortFunc(out, func(a, b User) int { return strings.Compare(a.Username, b.Username) })
	return out, nil
}

func (m *Memory) CreateUser(_ context.Context, user User) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if _, ok := m.users[user.Username]; ok {
		return ErrAlreadyExists
	}
	user.Roles = normalizeRoles(user.Roles)
	m.users[user.Username] = user
	return nil
}

func (m *Memory) SetRoles(_ context.Context, username string, roles []string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	u, ok := m.users[username]
	if !ok {
		return ErrNotFound
	}
	u.Roles = normalizeRoles(roles)
	m.users[username] = u
	return nil
}
