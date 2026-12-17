// Package directory defines where user accounts come from. The API layer
// (login, UserService) depends only on the Directory interface, so the
// in-memory implementation used during development can later be replaced by
// OpenLDAP running in k3s without touching the API code.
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
)

// User is a user account as stored in the directory.
type User struct {
	Username    string
	DisplayName string
	Email       string
	// PasswordHash is an encoded argon2id hash (see package password).
	PasswordHash string
	// Admin marks administrators. Temporary: the real role model is designed
	// together with the identity layer.
	Admin     bool
	CreatedAt time.Time
}

// Directory is a store of user accounts.
type Directory interface {
	// GetUser returns the user with the given username, or ErrNotFound.
	GetUser(ctx context.Context, username string) (User, error)
	// ListUsers returns all users sorted by username.
	ListUsers(ctx context.Context) ([]User, error)
	// CreateUser adds a user, or returns ErrAlreadyExists.
	CreateUser(ctx context.Context, user User) error
}
