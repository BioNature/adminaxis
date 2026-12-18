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
	"github.com/BioNature/adminaxis/backend/internal/principal"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// ResolveAccess computes what user may do under the current role
// definitions.
func ResolveAccess(ctx context.Context, user directory.User, roles rbac.Store) (rbac.Access, error) {
	defs, err := roles.List(ctx)
	if err != nil {
		return rbac.Access{}, err
	}
	return rbac.Resolve(user.AccountZero, user.Groups, defs), nil
}

// CookieName is the session cookie set by Login for the web panel.
const CookieName = "adminaxis_session"

// Rule is what a procedure requires from the caller.
type Rule struct {
	kind ruleKind
	perm string
}

type ruleKind int

const (
	authenticated ruleKind = iota
	public
	superAdmin
	permission
)

var (
	// Authenticated requires a valid session. It is the default for every
	// procedure not listed in the policy.
	Authenticated = Rule{kind: authenticated}
	// Public needs no session (only AuthService.Login).
	Public = Rule{kind: public}
	// SuperAdminOnly is reserved for account 0 (e.g. choosing the user
	// directory).
	SuperAdminOnly = Rule{kind: superAdmin}
)

// Require requires permission p (see package rbac). Account 0 has every
// permission.
func Require(p string) Rule { return Rule{kind: permission, perm: p} }

// Policy maps procedure names ("/adminaxis.v1.UserService/CreateUser") to
// the rule they require. Procedures not listed require Authenticated, so a
// new method is never accidentally public.
type Policy map[string]Rule

// Principal is the caller of an authenticated request.
type Principal = principal.Principal

// PrincipalFromContext returns the caller set by the interceptor.
func PrincipalFromContext(ctx context.Context) (Principal, bool) { return principal.From(ctx) }

// NewInterceptor returns the server interceptor that authorizes every call
// according to policy. It runs before the request message is decoded, so
// unauthenticated callers cannot make the server do any payload work.
func NewInterceptor(sessions SessionStore, dir directory.Directory, roles rbac.Store, state DirectoryState, policy Policy, log *slog.Logger) connect.ServerInterceptor {
	return func(next connect.ServerFunc) connect.ServerFunc {
		return func(ctx context.Context, spec connect.Spec, stream connect.ServerStream) error {
			rule := policy[spec.Procedure]
			if rule.kind == public {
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
				return connect.NewError(connect.CodeUnavailable, directory.UnavailableError(err))
			}
			access, err := ResolveAccess(ctx, user, roles)
			if err != nil {
				log.ErrorContext(ctx, "role store unavailable", "err", err)
				return connect.NewError(connect.CodeUnavailable, "role store unavailable")
			}
			// Groups and roles are read on every call, so taking a role away
			// (or deleting it, or a mode change) ends the session immediately.
			if loginRefusal(user, access, state) != nil {
				_ = sessions.Delete(ctx, token)
				return connect.NewError(connect.CodeUnauthenticated, "missing or expired session")
			}
			if !state.Configured() && !worksUnconfigured(spec.Procedure) {
				return connect.NewError(connect.CodeFailedPrecondition,
					"user directory not configured yet: choose it first (DirectoryService.ConfigureDirectory)")
			}
			switch {
			case rule.kind == superAdmin && !access.SuperAdmin:
				return connect.NewError(connect.CodePermissionDenied, "reserved for SuperAdmin (account 0)")
			case rule.kind == permission && !access.Has(rule.perm):
				return connect.Errorf(connect.CodePermissionDenied, "permission %q required", rule.perm)
			}
			ctx = principal.With(ctx, Principal{User: user, Access: access, Token: token})
			return next(ctx, spec, stream)
		}
	}
}

// worksUnconfigured lists what can be used before the user directory is
// chosen: the session itself and choosing the directory. Everything else –
// including services added later – waits for the first configuration step.
func worksUnconfigured(procedure string) bool {
	return strings.HasPrefix(procedure, "/adminaxis.v1.AuthService/") ||
		strings.HasPrefix(procedure, "/adminaxis.v1.DirectoryService/") ||
		strings.HasPrefix(procedure, "/adminaxis.v1.SystemService/")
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
