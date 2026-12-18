package rbac

import (
	"context"
	"errors"
	"slices"
	"strings"
	"sync"
	"time"
)

var (
	// ErrNotFound is returned for a role that does not exist.
	ErrNotFound = errors.New("rbac: role not found")
	// ErrExists is returned when a role name (ignoring case) is taken.
	ErrExists = errors.New("rbac: role already exists")
)

// Role is a named set of permissions, granted by membership in the directory
// group of the same name.
type Role struct {
	Name        string
	Description string
	// Permissions in catalogue order; ignored when AllPermissions is set.
	Permissions []string
	// AllPermissions grants every permission, including later modules'.
	AllPermissions bool
	// Builtin roles cannot be deleted or renamed.
	Builtin   bool
	CreatedAt time.Time
	UpdatedAt time.Time
}

// Grants reports whether the role gives permission p.
func (r Role) Grants(p string) bool {
	return (r.AllPermissions && IsPermission(p)) || slices.Contains(r.Permissions, p)
}

// Granted returns the permissions the role gives.
func (r Role) Granted() []string {
	if r.AllPermissions {
		return AllPermissions()
	}
	return r.Permissions
}

// Store keeps role definitions. Names are unique regardless of letter case.
type Store interface {
	// List returns all roles sorted: built-in first, then by name.
	List(ctx context.Context) ([]Role, error)
	// Create adds a role, or returns ErrExists.
	Create(ctx context.Context, r Role) error
	// Update replaces the role called name (which may be renamed to r.Name),
	// or returns ErrNotFound / ErrExists.
	Update(ctx context.Context, name string, r Role) error
	// Delete removes a role, or returns ErrNotFound.
	Delete(ctx context.Context, name string) error
}

// DefaultAdminRole is AAAdmin as created with the role store.
func DefaultAdminRole(now time.Time) Role {
	return Role{
		Name:           AdminRole,
		Description:    "Administratorzy AdminAxis – wszystkie uprawnienia",
		AllPermissions: true,
		Builtin:        true,
		CreatedAt:      now,
		UpdatedAt:      now,
	}
}

// DefaultUserRole is AAUser as created with the role store.
func DefaultUserRole(now time.Time) Role {
	return Role{
		Name:        UserRole,
		Description: "Samoobsługa – własne dane i hasło",
		Permissions: []string{SelfMobile, SelfRequest},
		Builtin:     true,
		CreatedAt:   now,
		UpdatedAt:   now,
	}
}

// Find returns the role named name (ignoring case).
func Find(roles []Role, name string) (Role, bool) {
	for _, r := range roles {
		if strings.EqualFold(r.Name, name) {
			return r, true
		}
	}
	return Role{}, false
}

// SortRoles orders roles: built-in first, then by name.
func SortRoles(rs []Role) {
	slices.SortFunc(rs, func(a, b Role) int {
		if a.Builtin != b.Builtin {
			if a.Builtin {
				return -1
			}
			return 1
		}
		return strings.Compare(strings.ToLower(a.Name), strings.ToLower(b.Name))
	})
}

// Memory is an in-memory Store for tests and development, seeded with
// AAAdmin.
type Memory struct {
	mu    sync.Mutex
	roles []Role
}

var _ Store = (*Memory)(nil)

// NewMemory returns a store with AAAdmin, AAUser and the given extra roles.
func NewMemory(extra ...Role) *Memory {
	now := time.Now().UTC()
	return &Memory{roles: append([]Role{DefaultAdminRole(now), DefaultUserRole(now)}, extra...)}
}

func clone(r Role) Role {
	r.Permissions = slices.Clone(r.Permissions)
	return r
}

func (m *Memory) List(context.Context) ([]Role, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	out := make([]Role, 0, len(m.roles))
	for _, r := range m.roles {
		out = append(out, clone(r))
	}
	SortRoles(out)
	return out, nil
}

func (m *Memory) index(name string) int {
	return slices.IndexFunc(m.roles, func(r Role) bool { return strings.EqualFold(r.Name, name) })
}

func (m *Memory) Create(_ context.Context, r Role) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.index(r.Name) >= 0 {
		return ErrExists
	}
	m.roles = append(m.roles, clone(r))
	return nil
}

func (m *Memory) Update(_ context.Context, name string, r Role) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	i := m.index(name)
	if i < 0 {
		return ErrNotFound
	}
	if j := m.index(r.Name); j >= 0 && j != i {
		return ErrExists
	}
	m.roles[i] = clone(r)
	return nil
}

func (m *Memory) Delete(_ context.Context, name string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	i := m.index(name)
	if i < 0 {
		return ErrNotFound
	}
	m.roles = slices.Delete(m.roles, i, i+1)
	return nil
}

// Cache keeps the role list in memory and reloads it after every change
// made through it. The Control Plane is the only writer, so the copy is
// always current; roles are needed on every API call.
type Cache struct {
	store Store
	mu    sync.Mutex
	roles []Role
	valid bool
}

var _ Store = (*Cache)(nil)

// NewCache wraps store.
func NewCache(store Store) *Cache { return &Cache{store: store} }

func (c *Cache) List(ctx context.Context) ([]Role, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if !c.valid {
		rs, err := c.store.List(ctx)
		if err != nil {
			return nil, err
		}
		c.roles, c.valid = rs, true
	}
	out := make([]Role, len(c.roles))
	for i, r := range c.roles {
		out[i] = clone(r)
	}
	return out, nil
}

func (c *Cache) invalidate() {
	c.mu.Lock()
	c.valid = false
	c.mu.Unlock()
}

func (c *Cache) Create(ctx context.Context, r Role) error {
	defer c.invalidate()
	return c.store.Create(ctx, r)
}

func (c *Cache) Update(ctx context.Context, name string, r Role) error {
	defer c.invalidate()
	return c.store.Update(ctx, name, r)
}

func (c *Cache) Delete(ctx context.Context, name string) error {
	defer c.invalidate()
	return c.store.Delete(ctx, name)
}
