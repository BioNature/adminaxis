package directory

import "slices"

// Roles are AdminAxis permissions granted by membership in a directory group
// of the same name (docs/architektura/plan-backendu.md, section 7). The same
// names are used in every directory mode.
const (
	// RoleSuper is the AdminAxis administrator.
	RoleSuper = "AASuper"
)

// KnownRoles lists the roles AdminAxis understands, in display order.
var KnownRoles = []string{RoleSuper}

// IsKnownRole reports whether r is a role AdminAxis understands.
func IsKnownRole(r string) bool { return slices.Contains(KnownRoles, r) }

// HasRole reports whether the user has role r.
func (u User) HasRole(r string) bool { return slices.Contains(u.Roles, r) }

// IsSuper reports whether the user is an AdminAxis administrator.
func (u User) IsSuper() bool { return u.AccountZero || u.HasRole(RoleSuper) }

// CanLogIn reports whether the user may log in to AdminAxis: account 0 and
// everyone with at least one role. Others are only visible.
func (u User) CanLogIn() bool { return u.AccountZero || len(u.Roles) > 0 }

// normalizeRoles returns the known roles from rs, without duplicates, in
// KnownRoles order.
func normalizeRoles(rs []string) []string {
	var out []string
	for _, k := range KnownRoles {
		if slices.Contains(rs, k) {
			out = append(out, k)
		}
	}
	return out
}
