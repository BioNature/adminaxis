package directory

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"sync"
	"time"
)

// Combined is the directory of modes 2 and 3: account 0 always comes from
// the internal directory (and works when the external one is down);
// everyone else comes from the external directory. An external account
// with account 0's login is never used: it neither replaces nor hides
// account 0.
type Combined struct {
	zero   Directory
	people Directory
	admin  string
}

var _ Directory = (*Combined)(nil)

// NewCombined returns a directory with account 0 (login admin) from zero and
// everyone else from people.
func NewCombined(zero, people Directory, admin string) *Combined {
	return &Combined{zero: zero, people: people, admin: admin}
}

func (c *Combined) isZero(username string) bool { return strings.EqualFold(username, c.admin) }

func (c *Combined) Authenticate(ctx context.Context, username, pw string) (User, error) {
	if c.isZero(username) {
		return c.zero.Authenticate(ctx, c.admin, pw)
	}
	return c.people.Authenticate(ctx, username, pw)
}

func (c *Combined) GetUser(ctx context.Context, username string) (User, error) {
	if c.isZero(username) {
		return c.zero.GetUser(ctx, c.admin)
	}
	return c.people.GetUser(ctx, username)
}

func (c *Combined) ListUsers(ctx context.Context) ([]User, error) {
	zero, err := c.zero.GetUser(ctx, c.admin)
	if err != nil {
		return nil, err
	}
	out := []User{zero}
	people, err := c.people.ListUsers(ctx)
	if err != nil {
		// Account 0 is known even when the external directory is down.
		return out, err
	}
	for _, u := range people {
		if !c.isZero(u.Username) {
			out = append(out, u)
		}
	}
	return out, nil
}

func (c *Combined) CreateUser(ctx context.Context, u User) error { return c.people.CreateUser(ctx, u) }
func (c *Combined) SetGroups(ctx context.Context, username string, groups []string) error {
	return c.people.SetGroups(ctx, username, groups)
}
func (c *Combined) RenameGroup(ctx context.Context, from, to string) error {
	return c.people.RenameGroup(ctx, from, to)
}
func (c *Combined) DeleteGroup(ctx context.Context, name string) error {
	return c.people.DeleteGroup(ctx, name)
}

// GroupNames returns the role groups of the external directory, when it can
// list them.
func (c *Combined) GroupNames(ctx context.Context) ([]string, error) {
	if gl, ok := c.people.(GroupLister); ok {
		return gl.GroupNames(ctx)
	}
	return nil, nil
}

// GroupLister is a directory that can list its role groups (to show which
// roles have a group).
type GroupLister interface {
	GroupNames(ctx context.Context) ([]string, error)
}

// Cached remembers users read from a slow (external) directory for ttl.
// The auth interceptor reads the caller on every API call; with the cache
// group membership is refreshed at most once a ttl for people who are
// working right now, so a change in AD takes effect within ttl
// (docs/architektura/plan-backendu.md: 1 minute). A login always asks the
// directory.
type Cached struct {
	Directory
	ttl time.Duration
	now func() time.Time
	mu  sync.Mutex
	m   map[string]cachedUser
}

type cachedUser struct {
	u  User
	at time.Time
}

// NewCached wraps d.
func NewCached(d Directory, ttl time.Duration) *Cached {
	return &Cached{Directory: d, ttl: ttl, now: time.Now, m: map[string]cachedUser{}}
}

func (c *Cached) put(u User) {
	c.mu.Lock()
	c.m[strings.ToLower(u.Username)] = cachedUser{u: u, at: c.now()}
	c.mu.Unlock()
}

func (c *Cached) Authenticate(ctx context.Context, username, pw string) (User, error) {
	u, err := c.Directory.Authenticate(ctx, username, pw)
	if err == nil {
		c.put(u)
	}
	return u, err
}

func (c *Cached) GetUser(ctx context.Context, username string) (User, error) {
	k := strings.ToLower(username)
	c.mu.Lock()
	e, ok := c.m[k]
	c.mu.Unlock()
	if ok && c.now().Sub(e.at) < c.ttl {
		return e.u, nil
	}
	u, err := c.Directory.GetUser(ctx, username)
	if err != nil {
		c.mu.Lock()
		delete(c.m, k)
		c.mu.Unlock()
		return User{}, err
	}
	c.put(u)
	return u, nil
}

// GroupNames passes through to the wrapped directory.
func (c *Cached) GroupNames(ctx context.Context) ([]string, error) {
	if gl, ok := c.Directory.(GroupLister); ok {
		return gl.GroupNames(ctx)
	}
	return nil, nil
}

// Switchable is the directory the API uses. Choosing or changing the user
// directory (DirectoryService) swaps what is behind it without a restart.
type Switchable struct {
	mu  sync.RWMutex
	cur Directory
}

var _ Directory = (*Switchable)(nil)

// NewSwitchable starts with d.
func NewSwitchable(d Directory) *Switchable { return &Switchable{cur: d} }

// Set replaces the directory.
func (s *Switchable) Set(d Directory) {
	s.mu.Lock()
	s.cur = d
	s.mu.Unlock()
}

func (s *Switchable) get() Directory {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.cur
}

func (s *Switchable) Authenticate(ctx context.Context, u, pw string) (User, error) {
	return s.get().Authenticate(ctx, u, pw)
}
func (s *Switchable) GetUser(ctx context.Context, u string) (User, error) {
	return s.get().GetUser(ctx, u)
}
func (s *Switchable) ListUsers(ctx context.Context) ([]User, error) { return s.get().ListUsers(ctx) }
func (s *Switchable) CreateUser(ctx context.Context, u User) error  { return s.get().CreateUser(ctx, u) }
func (s *Switchable) SetGroups(ctx context.Context, u string, g []string) error {
	return s.get().SetGroups(ctx, u, g)
}
func (s *Switchable) RenameGroup(ctx context.Context, from, to string) error {
	return s.get().RenameGroup(ctx, from, to)
}
func (s *Switchable) DeleteGroup(ctx context.Context, name string) error {
	return s.get().DeleteGroup(ctx, name)
}

// GroupNames lists role groups when the current directory can.
func (s *Switchable) GroupNames(ctx context.Context) ([]string, error) {
	if gl, ok := s.get().(GroupLister); ok {
		return gl.GroupNames(ctx)
	}
	return nil, nil
}

// Unavailable is a directory that answers err to everything: an external
// directory whose settings cannot be used. Account 0 keeps working through
// Combined.
func Unavailable(err error) Directory {
	return unavailable{fmt.Errorf("%w: %w", ErrExternalUnavailable, err)}
}

type unavailable struct{ err error }

func (u unavailable) Authenticate(context.Context, string, string) (User, error) {
	return User{}, u.err
}
func (u unavailable) GetUser(context.Context, string) (User, error)     { return User{}, u.err }
func (u unavailable) ListUsers(context.Context) ([]User, error)         { return nil, u.err }
func (u unavailable) CreateUser(context.Context, User) error            { return u.err }
func (u unavailable) SetGroups(context.Context, string, []string) error { return u.err }
func (u unavailable) RenameGroup(context.Context, string, string) error { return u.err }
func (u unavailable) DeleteGroup(context.Context, string) error         { return u.err }

// UnavailableError is the API error for a directory that did not answer:
// "external directory unavailable" for AD (and later external OpenLDAP),
// "user directory unavailable" for the internal OpenLDAP. The clients tell
// the person where to look.
func UnavailableError(err error) string {
	if errors.Is(err, ErrExternalUnavailable) {
		return "external directory unavailable"
	}
	return "user directory unavailable"
}

// UsernameChecker is a directory that can tell whether a login is used,
// also where GetUser does not look (in Active Directory: the whole domain).
type UsernameChecker interface {
	UsernameTaken(ctx context.Context, username string) (bool, error)
}

// UsernameTaken reports whether username is used in d: by its
// UsernameChecker, otherwise by GetUser.
func UsernameTaken(ctx context.Context, d Directory, username string) (bool, error) {
	if c, ok := d.(UsernameChecker); ok {
		return c.UsernameTaken(ctx, username)
	}
	_, err := d.GetUser(ctx, username)
	switch {
	case err == nil:
		return true, nil
	case errors.Is(err, ErrNotFound):
		return false, nil
	}
	return false, err
}

// UsernameTaken: account 0's login is always taken.
func (c *Combined) UsernameTaken(ctx context.Context, username string) (bool, error) {
	if c.isZero(username) {
		return true, nil
	}
	return UsernameTaken(ctx, c.people, username)
}

// UsernameTaken passes through to the wrapped directory.
func (c *Cached) UsernameTaken(ctx context.Context, username string) (bool, error) {
	return UsernameTaken(ctx, c.Directory, username)
}

// UsernameTaken asks the current directory.
func (s *Switchable) UsernameTaken(ctx context.Context, username string) (bool, error) {
	return UsernameTaken(ctx, s.get(), username)
}
