package rbac

import (
	"slices"
	"strings"
)

// Access is what one user may do: the result of matching their directory
// groups against the role definitions.
type Access struct {
	// SuperAdmin is account 0: every permission and the reserved operations.
	SuperAdmin bool
	// Roles are the user's defined roles (canonical names, sorted).
	Roles []string
	// UndefinedGroups are the user's "AA…" groups without a role definition.
	// They grant nothing.
	UndefinedGroups []string
	perms           map[string]bool
}

// Resolve computes the access of a user who is account 0 or not and belongs
// to the given directory groups. Group names match role names ignoring case.
func Resolve(accountZero bool, groups []string, roles []Role) Access {
	a := Access{SuperAdmin: accountZero, perms: map[string]bool{}}
	for _, g := range groups {
		if !HasRolePrefix(g) {
			continue
		}
		r, ok := Find(roles, g)
		if !ok {
			if !slices.ContainsFunc(a.UndefinedGroups, func(u string) bool { return strings.EqualFold(u, g) }) {
				a.UndefinedGroups = append(a.UndefinedGroups, g)
			}
			continue
		}
		if slices.Contains(a.Roles, r.Name) {
			continue
		}
		a.Roles = append(a.Roles, r.Name)
		for _, p := range r.Granted() {
			a.perms[p] = true
		}
	}
	slices.Sort(a.Roles)
	slices.Sort(a.UndefinedGroups)
	return a
}

// Has reports whether the user has permission p.
func (a Access) Has(p string) bool { return a.SuperAdmin || a.perms[p] }

// HasAll reports whether the user has every permission in ps.
func (a Access) HasAll(ps []string) bool {
	for _, p := range ps {
		if !a.Has(p) {
			return false
		}
	}
	return true
}

// CanLogIn reports whether the user may log in: account 0 and everyone with
// at least one defined role. Others are only visible.
func (a Access) CanLogIn() bool { return a.SuperAdmin || len(a.Roles) > 0 }

// Permissions returns the user's permissions in catalogue order.
func (a Access) Permissions() []string {
	var out []string
	for _, p := range AllPermissions() {
		if a.Has(p) {
			out = append(out, p)
		}
	}
	return out
}

// MayGrant reports whether the user may give or take away role r: AAAdmin
// only by SuperAdmin, other roles only by someone who has all their
// permissions (so nobody can raise their own or anyone's access above
// their own).
func (a Access) MayGrant(r Role) bool {
	if a.SuperAdmin {
		return true
	}
	if strings.EqualFold(r.Name, AdminRole) {
		return false
	}
	return a.HasAll(r.Granted())
}
