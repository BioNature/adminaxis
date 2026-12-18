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
		u.Groups = normalizeGroups(u.Groups)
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
	switch {
	case u.Disabled:
		return User{}, ErrAccountDisabled
	case u.MustChangePassword:
		return User{}, ErrPasswordMustChange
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
	if user.PasswordHash == "" && user.Password != "" {
		hash, err := password.Hash(user.Password)
		if err != nil {
			return err
		}
		user.PasswordHash = hash
	}
	user.Password, user.Container = "", ""
	user.Groups = normalizeGroups(user.Groups)
	m.users[user.Username] = user
	return nil
}

func (m *Memory) SetGroups(_ context.Context, username string, groups []string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	u, ok := m.users[username]
	if !ok {
		return ErrNotFound
	}
	u.Groups = normalizeGroups(groups)
	m.users[username] = u
	return nil
}

func (m *Memory) RenameGroup(_ context.Context, from, to string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if !strings.EqualFold(from, to) {
		for _, u := range m.users {
			if u.HasGroup(to) {
				return ErrAlreadyExists
			}
		}
	}
	for name, u := range m.users {
		if u.HasGroup(from) {
			u.Groups = slices.DeleteFunc(slices.Clone(u.Groups), func(g string) bool { return strings.EqualFold(g, from) })
			u.Groups = normalizeGroups(append(u.Groups, to))
			m.users[name] = u
		}
	}
	return nil
}

func (m *Memory) DeleteGroup(_ context.Context, name string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	for n, u := range m.users {
		if u.HasGroup(name) {
			u.Groups = slices.DeleteFunc(slices.Clone(u.Groups), func(g string) bool { return strings.EqualFold(g, name) })
			m.users[n] = u
		}
	}
	return nil
}
