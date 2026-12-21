package directory

import (
	"context"
	"errors"
	"strings"
	"time"

	"github.com/BioNature/adminaxis/backend/internal/password"
)

// Manager is implemented by directories AdminAxis can change accounts in
// (docs/architektura/plan-backendu.md, "Zarządzanie kontami i
// samoobsługa"). Creating accounts and role membership are in Directory.
type Manager interface {
	// UpdateUser sets the fields in ch; an empty value clears a field.
	UpdateUser(ctx context.Context, username string, ch Changes) error
	// SetPassword sets a new password. A temporary one must be changed at
	// the next login (Authenticate then returns ErrPasswordMustChange for
	// the right password).
	SetPassword(ctx context.Context, username, password string, temporary bool) error
	// ChangePassword is the person's own change: the old password must be
	// right; the directory's password policy applies.
	ChangePassword(ctx context.Context, username, oldPassword, newPassword string) error
	// SetDisabled disables or enables an account; enabling also unlocks it.
	SetDisabled(ctx context.Context, username string, disabled bool) error
	// DeleteUser removes a disabled account (ErrNotDisabled otherwise).
	DeleteUser(ctx context.Context, username string) error
	// PasswordPolicy describes what a new password must meet.
	PasswordPolicy(ctx context.Context) (PasswordPolicy, error)
	// Containers lists where accounts can be created, as paths from the
	// start branch ("Kadry/Płace"); nil when the directory has no choice.
	Containers(ctx context.Context) ([]string, error)
	// Protected tells whether AdminAxis may not change the account (account
	// 0, domain administrators, the service account): SetPassword and the
	// other changes would return ErrProtected.
	Protected(ctx context.Context, username string) (bool, error)
}

// Changes are new values of user fields, keyed by the API field names.
type Changes map[string]string

// Fields of User that UpdateUser can change.
const (
	FieldDisplayName = "display_name"
	FieldGivenName   = "given_name"
	FieldSurname     = "surname"
	FieldEmail       = "email"
	FieldMobile      = "mobile"
	FieldTitle       = "title"
	FieldDepartment  = "department"
	FieldCompany     = "company"
)

// EditableFields are the keys Changes may have.
var EditableFields = []string{FieldDisplayName, FieldGivenName, FieldSurname, FieldEmail,
	FieldMobile, FieldTitle, FieldDepartment, FieldCompany}

// Apply sets ch on u (for directories that keep whole User values).
func (ch Changes) Apply(u *User) {
	for k, v := range ch {
		switch k {
		case FieldDisplayName:
			u.DisplayName = v
		case FieldGivenName:
			u.GivenName = v
		case FieldSurname:
			u.Surname = v
		case FieldEmail:
			u.Email = v
		case FieldMobile:
			u.Mobile = v
		case FieldTitle:
			u.Title = v
		case FieldDepartment:
			u.Department = v
		case FieldCompany:
			u.Company = v
		}
	}
}

// PasswordPolicy is what a new password must meet.
type PasswordPolicy struct {
	MinLength  int
	Complexity bool // AD: three of four character kinds, not the login or name
	History    int  // previous passwords that cannot be reused
	// MinAge: a person cannot change their password again sooner (AD).
	MinAge time.Duration
}

var (
	// ErrProtected: the account cannot be changed by AdminAxis (account 0,
	// the service account, privileged accounts with adminCount=1).
	ErrProtected = errors.New("directory: protected account")
	// ErrNotDisabled: only a disabled account can be deleted.
	ErrNotDisabled = errors.New("directory: account must be disabled first")
	// ErrPasswordPolicy: the directory refused the password (too short,
	// too simple, used before).
	ErrPasswordPolicy = errors.New("directory: password does not meet the policy")
	// ErrNoContainer: the organizational unit does not exist in the start
	// branch.
	ErrNoContainer = errors.New("directory: no such container")
	// ErrWriteDenied: the service account has no right to make the change
	// (missing delegation).
	ErrWriteDenied = errors.New("directory: the service account may not make this change")
	// ErrGroupMissing: a role group does not exist in the directory.
	ErrGroupMissing = errors.New("directory: role group missing")
	// ErrNotManaged: the directory cannot be changed by AdminAxis.
	ErrNotManaged = errors.New("directory: changes not supported")
)

// AsManager returns d's Manager, or one that refuses every change.
func AsManager(d Directory) Manager {
	if m, ok := d.(Manager); ok {
		return m
	}
	return notManaged{}
}

type notManaged struct{}

func (notManaged) UpdateUser(context.Context, string, Changes) error            { return ErrNotManaged }
func (notManaged) SetPassword(context.Context, string, string, bool) error      { return ErrNotManaged }
func (notManaged) ChangePassword(context.Context, string, string, string) error { return ErrNotManaged }
func (notManaged) SetDisabled(context.Context, string, bool) error              { return ErrNotManaged }
func (notManaged) DeleteUser(context.Context, string) error                     { return ErrNotManaged }
func (notManaged) PasswordPolicy(context.Context) (PasswordPolicy, error) {
	return PasswordPolicy{}, ErrNotManaged
}
func (notManaged) Containers(context.Context) ([]string, error)    { return nil, ErrNotManaged }
func (notManaged) Protected(context.Context, string) (bool, error) { return false, ErrNotManaged }

// --- wrappers ----------------------------------------------------------------

// Combined: account 0 is never changed through these operations (its
// password has its own repair path); people go to the external directory.
func (c *Combined) UpdateUser(ctx context.Context, u string, ch Changes) error {
	if c.isZero(u) {
		return ErrProtected
	}
	return AsManager(c.people).UpdateUser(ctx, u, ch)
}
func (c *Combined) SetPassword(ctx context.Context, u, pw string, temporary bool) error {
	if c.isZero(u) {
		return ErrProtected
	}
	return AsManager(c.people).SetPassword(ctx, u, pw, temporary)
}
func (c *Combined) ChangePassword(ctx context.Context, u, oldPw, newPw string) error {
	if c.isZero(u) {
		return AsManager(c.zero).ChangePassword(ctx, u, oldPw, newPw)
	}
	return AsManager(c.people).ChangePassword(ctx, u, oldPw, newPw)
}
func (c *Combined) SetDisabled(ctx context.Context, u string, disabled bool) error {
	if c.isZero(u) {
		return ErrProtected
	}
	return AsManager(c.people).SetDisabled(ctx, u, disabled)
}
func (c *Combined) DeleteUser(ctx context.Context, u string) error {
	if c.isZero(u) {
		return ErrProtected
	}
	return AsManager(c.people).DeleteUser(ctx, u)
}
func (c *Combined) PasswordPolicy(ctx context.Context) (PasswordPolicy, error) {
	return AsManager(c.people).PasswordPolicy(ctx)
}
func (c *Combined) Containers(ctx context.Context) ([]string, error) {
	return AsManager(c.people).Containers(ctx)
}
func (c *Combined) Protected(ctx context.Context, u string) (bool, error) {
	if c.isZero(u) {
		return true, nil
	}
	return AsManager(c.people).Protected(ctx, u)
}

// Cached forgets a person after a change, so the next read shows it.
func (c *Cached) forget(username string) {
	c.mu.Lock()
	delete(c.m, strings.ToLower(username))
	c.mu.Unlock()
}
func (c *Cached) UpdateUser(ctx context.Context, u string, ch Changes) error {
	defer c.forget(u)
	return AsManager(c.Directory).UpdateUser(ctx, u, ch)
}
func (c *Cached) SetPassword(ctx context.Context, u, pw string, temporary bool) error {
	defer c.forget(u)
	return AsManager(c.Directory).SetPassword(ctx, u, pw, temporary)
}
func (c *Cached) ChangePassword(ctx context.Context, u, oldPw, newPw string) error {
	defer c.forget(u)
	return AsManager(c.Directory).ChangePassword(ctx, u, oldPw, newPw)
}
func (c *Cached) SetDisabled(ctx context.Context, u string, disabled bool) error {
	defer c.forget(u)
	return AsManager(c.Directory).SetDisabled(ctx, u, disabled)
}
func (c *Cached) DeleteUser(ctx context.Context, u string) error {
	defer c.forget(u)
	return AsManager(c.Directory).DeleteUser(ctx, u)
}
func (c *Cached) PasswordPolicy(ctx context.Context) (PasswordPolicy, error) {
	return AsManager(c.Directory).PasswordPolicy(ctx)
}
func (c *Cached) Containers(ctx context.Context) ([]string, error) {
	return AsManager(c.Directory).Containers(ctx)
}
func (c *Cached) Protected(ctx context.Context, u string) (bool, error) {
	return AsManager(c.Directory).Protected(ctx, u)
}
func (c *Cached) SetGroups(ctx context.Context, u string, groups []string) error {
	defer c.forget(u)
	return c.Directory.SetGroups(ctx, u, groups)
}

func (s *Switchable) UpdateUser(ctx context.Context, u string, ch Changes) error {
	return AsManager(s.get()).UpdateUser(ctx, u, ch)
}
func (s *Switchable) SetPassword(ctx context.Context, u, pw string, temporary bool) error {
	return AsManager(s.get()).SetPassword(ctx, u, pw, temporary)
}
func (s *Switchable) ChangePassword(ctx context.Context, u, oldPw, newPw string) error {
	return AsManager(s.get()).ChangePassword(ctx, u, oldPw, newPw)
}
func (s *Switchable) SetDisabled(ctx context.Context, u string, disabled bool) error {
	return AsManager(s.get()).SetDisabled(ctx, u, disabled)
}
func (s *Switchable) DeleteUser(ctx context.Context, u string) error {
	return AsManager(s.get()).DeleteUser(ctx, u)
}
func (s *Switchable) PasswordPolicy(ctx context.Context) (PasswordPolicy, error) {
	return AsManager(s.get()).PasswordPolicy(ctx)
}
func (s *Switchable) Containers(ctx context.Context) ([]string, error) {
	return AsManager(s.get()).Containers(ctx)
}
func (s *Switchable) Protected(ctx context.Context, u string) (bool, error) {
	return AsManager(s.get()).Protected(ctx, u)
}

func (u unavailable) UpdateUser(context.Context, string, Changes) error            { return u.err }
func (u unavailable) SetPassword(context.Context, string, string, bool) error      { return u.err }
func (u unavailable) ChangePassword(context.Context, string, string, string) error { return u.err }
func (u unavailable) SetDisabled(context.Context, string, bool) error              { return u.err }
func (u unavailable) DeleteUser(context.Context, string) error                     { return u.err }
func (u unavailable) PasswordPolicy(context.Context) (PasswordPolicy, error) {
	return PasswordPolicy{}, u.err
}
func (u unavailable) Containers(context.Context) ([]string, error)    { return nil, u.err }
func (u unavailable) Protected(context.Context, string) (bool, error) { return false, u.err }

// --- Memory -------------------------------------------------------------------

func (m *Memory) change(username string, f func(*User) error) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	u, ok := m.users[username]
	if !ok {
		return ErrNotFound
	}
	if u.AccountZero {
		return ErrProtected
	}
	if err := f(&u); err != nil {
		return err
	}
	m.users[username] = u
	return nil
}

func (m *Memory) UpdateUser(_ context.Context, username string, ch Changes) error {
	return m.change(username, func(u *User) error { ch.Apply(u); return nil })
}

func (m *Memory) SetPassword(_ context.Context, username, pw string, temporary bool) error {
	hash, err := hashPassword(pw)
	if err != nil {
		return err
	}
	return m.change(username, func(u *User) error {
		u.PasswordHash, u.MustChangePassword = hash, temporary
		return nil
	})
}

func (m *Memory) ChangePassword(ctx context.Context, username, oldPw, newPw string) error {
	m.mu.RLock()
	u, ok := m.users[username]
	m.mu.RUnlock()
	if !ok {
		return ErrNotFound
	}
	if ok, err := verifyPassword(oldPw, u.PasswordHash); err != nil || !ok {
		return ErrInvalidCredentials
	}
	hash, err := hashPassword(newPw)
	if err != nil {
		return err
	}
	m.mu.Lock()
	defer m.mu.Unlock()
	u = m.users[username]
	u.PasswordHash, u.MustChangePassword = hash, false
	m.users[username] = u
	return nil
}

func (m *Memory) SetDisabled(_ context.Context, username string, disabled bool) error {
	return m.change(username, func(u *User) error { u.Disabled = disabled; return nil })
}

func (m *Memory) DeleteUser(_ context.Context, username string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	u, ok := m.users[username]
	switch {
	case !ok:
		return ErrNotFound
	case u.AccountZero:
		return ErrProtected
	case !u.Disabled:
		return ErrNotDisabled
	}
	delete(m.users, username)
	return nil
}

func (m *Memory) PasswordPolicy(context.Context) (PasswordPolicy, error) {
	return PasswordPolicy{MinLength: minPasswordLength}, nil
}

func (m *Memory) Containers(context.Context) ([]string, error) { return nil, nil }

func (m *Memory) Protected(_ context.Context, username string) (bool, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	u, ok := m.users[username]
	if !ok {
		return false, ErrNotFound
	}
	return u.AccountZero, nil
}

const minPasswordLength = password.MinLength

func hashPassword(pw string) (string, error) { return password.Hash(pw) }

func verifyPassword(pw, hash string) (bool, error) { return password.Verify(pw, hash) }
