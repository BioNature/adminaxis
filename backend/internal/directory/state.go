package directory

import (
	"context"
	"errors"
	"strings"
	"sync"
)

// AccountState is what the internal OpenLDAP does not keep about an
// account: disabled, temporary password.
type AccountState struct {
	Disabled           bool
	MustChangePassword bool
}

// StateStore keeps account states (PostgreSQL; MemoryStates in tests).
// Usernames are compared in lower case; the zero state removes the entry.
type StateStore interface {
	States(ctx context.Context) (map[string]AccountState, error)
	SetState(ctx context.Context, username string, st AccountState) error
}

// Stateful adds account states to the internal directory: disabled
// accounts and temporary passwords work there as in Active Directory.
// Account 0 is never disabled and never has a temporary password.
type Stateful struct {
	Directory
	store StateStore
	admin string
}

var (
	_ Directory = (*Stateful)(nil)
	_ Manager   = (*Stateful)(nil)
)

// NewStateful wraps the internal directory d.
func NewStateful(d Directory, store StateStore, admin string) *Stateful {
	return &Stateful{Directory: d, store: store, admin: admin}
}

func (s *Stateful) state(ctx context.Context, username string) (AccountState, error) {
	all, err := s.store.States(ctx)
	if err != nil {
		return AccountState{}, err
	}
	return all[strings.ToLower(username)], nil
}

func (s *Stateful) apply(u User, st AccountState) User {
	if !u.AccountZero {
		u.Disabled, u.MustChangePassword = st.Disabled, st.MustChangePassword
	}
	return u
}

func (s *Stateful) Authenticate(ctx context.Context, username, pw string) (User, error) {
	u, err := s.Directory.Authenticate(ctx, username, pw)
	if err != nil {
		return u, err
	}
	st, err := s.state(ctx, username)
	if err != nil {
		return User{}, err
	}
	u = s.apply(u, st)
	switch {
	case u.Disabled:
		return User{}, ErrAccountDisabled
	case u.MustChangePassword:
		return User{}, ErrPasswordMustChange
	}
	return u, nil
}

func (s *Stateful) GetUser(ctx context.Context, username string) (User, error) {
	u, err := s.Directory.GetUser(ctx, username)
	if err != nil {
		return u, err
	}
	st, err := s.state(ctx, username)
	if err != nil {
		return User{}, err
	}
	return s.apply(u, st), nil
}

func (s *Stateful) ListUsers(ctx context.Context) ([]User, error) {
	us, err := s.Directory.ListUsers(ctx)
	if err != nil {
		return us, err
	}
	all, err := s.store.States(ctx)
	if err != nil {
		return nil, err
	}
	for i, u := range us {
		us[i] = s.apply(u, all[strings.ToLower(u.Username)])
	}
	return us, nil
}

func (s *Stateful) CreateUser(ctx context.Context, u User) error {
	if err := s.Directory.CreateUser(ctx, u); err != nil {
		return err
	}
	return s.store.SetState(ctx, u.Username, AccountState{MustChangePassword: u.MustChangePassword})
}

func (s *Stateful) inner() Manager { return AsManager(s.Directory) }

func (s *Stateful) zero(username string) bool { return strings.EqualFold(username, s.admin) }

func (s *Stateful) UpdateUser(ctx context.Context, username string, ch Changes) error {
	return s.inner().UpdateUser(ctx, username, ch)
}

func (s *Stateful) SetPassword(ctx context.Context, username, pw string, temporary bool) error {
	if s.zero(username) {
		return ErrProtected
	}
	if err := s.inner().SetPassword(ctx, username, pw, temporary); err != nil {
		return err
	}
	st, err := s.state(ctx, username)
	if err != nil {
		return err
	}
	st.MustChangePassword = temporary
	return s.store.SetState(ctx, username, st)
}

func (s *Stateful) ChangePassword(ctx context.Context, username, oldPw, newPw string) error {
	if err := s.inner().ChangePassword(ctx, username, oldPw, newPw); err != nil {
		return err
	}
	st, err := s.state(ctx, username)
	if err != nil {
		return err
	}
	st.MustChangePassword = false
	return s.store.SetState(ctx, username, st)
}

func (s *Stateful) SetDisabled(ctx context.Context, username string, disabled bool) error {
	if s.zero(username) {
		return ErrProtected
	}
	if _, err := s.Directory.GetUser(ctx, username); err != nil {
		return err
	}
	// A directory that keeps the state itself (Memory in tests) is told too.
	if err := s.inner().SetDisabled(ctx, username, disabled); err != nil && !errors.Is(err, ErrNotManaged) {
		return err
	}
	st, err := s.state(ctx, username)
	if err != nil {
		return err
	}
	st.Disabled = disabled
	return s.store.SetState(ctx, username, st)
}

func (s *Stateful) DeleteUser(ctx context.Context, username string) error {
	if s.zero(username) {
		return ErrProtected
	}
	st, err := s.state(ctx, username)
	if err != nil {
		return err
	}
	if !st.Disabled {
		if _, err := s.Directory.GetUser(ctx, username); err != nil {
			return err
		}
		return ErrNotDisabled
	}
	if err := s.inner().DeleteUser(ctx, username); err != nil {
		return err
	}
	return s.store.SetState(ctx, username, AccountState{})
}

func (s *Stateful) PasswordPolicy(ctx context.Context) (PasswordPolicy, error) {
	return s.inner().PasswordPolicy(ctx)
}

func (s *Stateful) Containers(ctx context.Context) ([]string, error) { return nil, nil }

func (s *Stateful) Protected(ctx context.Context, username string) (bool, error) {
	if s.zero(username) {
		return true, nil
	}
	return s.inner().Protected(ctx, username)
}

// GroupNames passes through when the wrapped directory lists groups.
func (s *Stateful) GroupNames(ctx context.Context) ([]string, error) {
	if gl, ok := s.Directory.(GroupLister); ok {
		return gl.GroupNames(ctx)
	}
	return nil, nil
}

// MemoryStates is a StateStore in memory.
type MemoryStates struct {
	mu sync.Mutex
	m  map[string]AccountState
}

func (m *MemoryStates) States(context.Context) (map[string]AccountState, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	out := make(map[string]AccountState, len(m.m))
	for k, v := range m.m {
		out[k] = v
	}
	return out, nil
}

func (m *MemoryStates) SetState(_ context.Context, username string, st AccountState) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.m == nil {
		m.m = map[string]AccountState{}
	}
	if st == (AccountState{}) {
		delete(m.m, strings.ToLower(username))
	} else {
		m.m[strings.ToLower(username)] = st
	}
	return nil
}
