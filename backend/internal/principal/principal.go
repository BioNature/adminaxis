// Package principal carries the caller of an authenticated API request
// through the request context. The auth interceptor sets it; services read
// it (e.g. to check who may grant which role).
package principal

import (
	"context"

	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// Principal is the caller of an authenticated request.
type Principal struct {
	User directory.User
	// Access is the caller's role-based access, computed for this call.
	Access rbac.Access
	Token  string
}

type key struct{}

// With returns ctx carrying p.
func With(ctx context.Context, p Principal) context.Context {
	return context.WithValue(ctx, key{}, p)
}

// From returns the caller set by the auth interceptor.
func From(ctx context.Context) (Principal, bool) {
	p, ok := ctx.Value(key{}).(Principal)
	return p, ok
}
