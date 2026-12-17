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
	// ErrAlreadyExists is returned when creating a user whose username is taken.
	ErrAlreadyExists = errors.New("directory: user already exists")
	// ErrInvalidCredentials is returned by Authenticate for an unknown user
	// and for a wrong password alike.
	ErrInvalidCredentials = errors.New("directory: invalid username or password")
)

// User is a user account as stored in the directory.
type User struct {
	Username    string
	DisplayName string
	Email       string
	// PasswordHash is an encoded argon2id hash (see package password). It is
	// set when creating a user; directories never return it.
	PasswordHash string
	// Roles are the AdminAxis roles (see roles.go), from directory groups.
	Roles []string
	// AccountZero marks the built-in administrator of the internal directory.
	AccountZero bool
	CreatedAt   time.Time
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
	// CreateUser adds a user with user.Roles, or returns ErrAlreadyExists.
	CreateUser(ctx context.Context, user User) error
	// SetRoles replaces a user's roles (unknown roles are ignored), or
	// returns ErrNotFound.
	SetRoles(ctx context.Context, username string, roles []string) error
}
