// Package auth implements AuthService (login, logout, who-am-i), sessions and
// the server interceptor that authorizes every call.
package auth

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"strings"

	connect "connectrpc.com/connect/v2"

	"github.com/BioNature/adminaxis/backend/internal/directory"
)

// CookieName is the session cookie set by Login for the web panel.
const CookieName = "adminaxis_session"

// Access is what a procedure requires from the caller.
type Access int

const (
	// Authenticated requires a valid session. It is the default for every
	// procedure not listed in the policy.
	Authenticated Access = iota
	// Public needs no session (only AuthService.Login).
	Public
	// Admin requires a valid session of an administrator.
	Admin
)

// Policy maps procedure names ("/adminaxis.v1.UserService/CreateUser") to
// the access they require. Procedures not listed require Authenticated, so a
// new method is never accidentally public.
type Policy map[string]Access

// Principal is the caller of an authenticated request.
type Principal struct {
	User  directory.User
	Token string
}

type principalKey struct{}

// PrincipalFromContext returns the caller set by the interceptor.
func PrincipalFromContext(ctx context.Context) (Principal, bool) {
	p, ok := ctx.Value(principalKey{}).(Principal)
	return p, ok
}

// NewInterceptor returns the server interceptor that authorizes every call
// according to policy. It runs before the request message is decoded, so
// unauthenticated callers cannot make the server do any payload work.
func NewInterceptor(sessions SessionStore, dir directory.Directory, state DirectoryState, policy Policy, log *slog.Logger) connect.ServerInterceptor {
	return func(next connect.ServerFunc) connect.ServerFunc {
		return func(ctx context.Context, spec connect.Spec, stream connect.ServerStream) error {
			access := policy[spec.Procedure]
			if access == Public {
				return next(ctx, spec, stream)
			}
			info, ok := connect.CallInfoForServerContext(ctx)
			if !ok {
				return connect.NewError(connect.CodeInternal, "missing call info")
			}
			token := TokenFromHeader(info.RequestHeader())
			username, ok, err := sessions.Lookup(ctx, token)
			if err != nil {
				log.ErrorContext(ctx, "session store unavailable", "err", err)
				return connect.NewError(connect.CodeUnavailable, "session store unavailable")
			}
			if !ok {
				return connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
			}
			user, err := dir.GetUser(ctx, username)
			if errors.Is(err, directory.ErrNotFound) {
				_ = sessions.Delete(ctx, token) // the account was removed
				return connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
			}
			if err != nil {
				log.ErrorContext(ctx, "directory lookup failed", "user", username, "err", err)
				return connect.NewError(connect.CodeUnavailable, "user directory unavailable")
			}
			// Roles are read on every call, so taking a role away (or a mode
			// change) ends the session immediately.
			if loginRefusal(user, state) != nil {
				_ = sessions.Delete(ctx, token)
				return connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
			}
			if !state.Configured() && !worksUnconfigured(spec.Procedure) {
				return connect.NewError(connect.CodeFailedPrecondition,
					"user directory not configured yet: choose it first (DirectoryService.ConfigureDirectory)")
			}
			if access == Admin && !user.IsSuper() {
				return connect.NewError(connect.CodePermissionDenied, "administrator role required")
			}
			ctx = context.WithValue(ctx, principalKey{}, Principal{User: user, Token: token})
			return next(ctx, spec, stream)
		}
	}
}

// worksUnconfigured lists what can be used before the user directory is
// chosen: the session itself and choosing the directory. Everything else –
// including services added later – waits for the first configuration step.
func worksUnconfigured(procedure string) bool {
	return strings.HasPrefix(procedure, "/adminaxis.v1.AuthService/") ||
		strings.HasPrefix(procedure, "/adminaxis.v1.DirectoryService/")
}

// TokenFromHeader reads the session token from "Authorization: Bearer <token>"
// (CLI) or, failing that, from the session cookie (web panel).
func TokenFromHeader(h *connect.Header) string {
	if v := h.Get("Authorization"); v != "" {
		scheme, token, ok := strings.Cut(v, " ")
		if ok && strings.EqualFold(scheme, "Bearer") {
			return strings.TrimSpace(token)
		}
		return ""
	}
	for _, line := range h.Values("Cookie") {
		cookies, err := http.ParseCookie(line)
		if err != nil {
			continue
		}
		for _, c := range cookies {
			if c.Name == CookieName {
				return c.Value
			}
		}
	}
	return ""
}
