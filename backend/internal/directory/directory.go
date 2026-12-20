// Package directory defines where user accounts come from. The API layer
// (login, UserService) depends only on the Directory interface. Production
// uses the internal OpenLDAP running in k3s (LDAP); the in-memory directory
// is for tests and development.
package directory

import (
	"context"
	"errors"
	"time"
)

var (
	// ErrNotFound is returned when a user does not exist.
	ErrNotFound = errors.New("directory: user not found")
	// ErrAlreadyExists is returned when creating a user whose username is
	// taken, or renaming a group onto an existing one.
	ErrAlreadyExists = errors.New("directory: already exists")
	// ErrInvalidCredentials is returned by Authenticate for an unknown user
	// and for a wrong password alike.
	ErrInvalidCredentials = errors.New("directory: invalid username or password")
	// ErrAccountDisabled, ErrAccountLocked and ErrPasswordMustChange are
	// returned by Authenticate when the external directory refuses a login
	// for that reason (Active Directory reports them only after checking
	// the password, except for a locked account).
	ErrAccountDisabled    = errors.New("directory: account disabled")
	ErrAccountLocked      = errors.New("directory: account locked")
	ErrPasswordMustChange = errors.New("directory: password must be changed")
	// ErrReadOnly is returned by changes to an external directory, which
	// AdminAxis only reads for now.
	ErrReadOnly = errors.New("directory: read-only")
	// ErrExternalUnavailable wraps errors of an external directory that
	// cannot be reached or used right now (account 0 keeps working).
	ErrExternalUnavailable = errors.New("directory: external directory unavailable")

	// ErrNeedsEncryption: the directory sets passwords only over an
	// encrypted connection, and AdminAxis reaches it with plain LDAP.
	ErrNeedsEncryption = errors.New("directory: passwords can be set only over an encrypted connection")
)

// User is a user account as stored in the directory.
type User struct {
	Username    string
	DisplayName string
	Email       string
	// Contact and organisation details (see Profile attributes in ad.go and
	// ldap.go); empty when not filled in.
	GivenName  string
	Surname    string
	Mobile     string
	Title      string
	Department string
	Company    string
	// PasswordHash is an encoded argon2id hash (see package password). It is
	// set when creating a user; directories never return it.
	PasswordHash string
	// Groups are the user's directory groups whose names start with "AA"
	// (role groups, see roles.go). Package rbac matches them against the
	// role definitions.
	Groups []string
	// AccountZero marks the built-in administrator of the internal directory.
	AccountZero bool
	// ID is the account's permanent identifier in an external directory
	// (objectGUID in Active Directory); empty in the internal one.
	ID string
	// Disabled accounts are visible but cannot log in.
	Disabled  bool
	CreatedAt time.Time
	// MustChangePassword: the password is temporary (set by an
	// administrator) and must be changed at the next login.
	MustChangePassword bool

	// Only when creating an account: the password in plain text (Active
	// Directory sets it itself; the internal directory stores a hash) and,
	// in Active Directory, the organizational unit inside the start branch
	// as a path ("Kadry/Płace"; empty: the start branch).
	Password  string
	Container string
}

// Directory is a store of user accounts.
type Directory interface {
	// Authenticate checks a username and password and returns the user, or
	// ErrInvalidCredentials. It never tells an unknown user from a wrong
	// password.
	Authenticate(ctx context.Context, username, password string) (User, error)
	// GetUser returns the user with the given username, or ErrNotFound.
	GetUser(ctx context.Context, username string) (User, error)
	// ListUsers returns all users sorted by username.
	ListUsers(ctx context.Context) ([]User, error)
	// CreateUser adds a user in user.Groups, or returns ErrAlreadyExists.
	CreateUser(ctx context.Context, user User) error
	// SetGroups makes the user a member of exactly these role groups
	// (creating missing groups), or returns ErrNotFound. Groups without
	// the "AA" prefix are ignored and never changed.
	SetGroups(ctx context.Context, username string, groups []string) error
	// RenameGroup renames a role group (a role was renamed). A missing
	// group is not an error; an existing group with the new name is
	// ErrAlreadyExists.
	RenameGroup(ctx context.Context, from, to string) error
	// DeleteGroup removes a role group (a role was deleted). A missing group
	// is not an error.
	DeleteGroup(ctx context.Context, name string) error
}
