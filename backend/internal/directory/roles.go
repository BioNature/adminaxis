package directory

import (
	"slices"
	"strings"
)

// Role groups: AdminAxis roles are granted by membership in a directory group
// named like the role ("AA" prefix). The directory only knows group names;
// which of them are roles with which permissions is decided by package rbac.
const (
	// rolePrefix starts the names of groups that may be roles.
	rolePrefix = "AA"
	// legacyAdminGroup is the administrators group of v0.4.x, replaced by
	// the built-in role AAAdmin (MigrateLegacyRoles).
	legacyAdminGroup = "AASuper"
	// adminGroup is the group of the built-in role AAAdmin.
	adminGroup = "AAAdmin"
)

// isRoleGroup reports whether a group name has the role prefix.
func isRoleGroup(name string) bool {
	return len(name) > len(rolePrefix) && strings.EqualFold(name[:len(rolePrefix)], rolePrefix)
}

// HasGroup reports whether the user belongs to group g (ignoring case).
func (u User) HasGroup(g string) bool {
	return slices.ContainsFunc(u.Groups, func(x string) bool { return strings.EqualFold(x, g) })
}

// normalizeGroups returns the role groups from gs without duplicates
// (ignoring case), sorted.
func normalizeGroups(gs []string) []string {
	var out []string
	for _, g := range gs {
		if isRoleGroup(g) && !slices.ContainsFunc(out, func(x string) bool { return strings.EqualFold(x, g) }) {
			out = append(out, g)
		}
	}
	slices.Sort(out)
	return out
}
