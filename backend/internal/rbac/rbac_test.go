package rbac

import (
	"slices"
	"testing"
)

func TestCatalogue(t *testing.T) {
	seen := map[string]bool{}
	for _, id := range AllPermissions() {
		if seen[id] {
			t.Errorf("duplicate permission %q", id)
		}
		seen[id] = true
	}
	known, unknown := NormalizePermissions([]string{RolesManage, UsersView, "x.y", UsersView})
	if !slices.Equal(known, []string{UsersView, RolesManage}) || !slices.Equal(unknown, []string{"x.y"}) {
		t.Errorf("NormalizePermissions = %v, %v", known, unknown)
	}
}

func TestRoleNames(t *testing.T) {
	for name, want := range map[string]bool{
		"AAAdmin": true, "AARegistrar": true, "AASmsSender2": true, "AAx": true,
		"AA": false, "aaUser": false, "AA User": false, "AA-User": false, "SuperAdmin": false, "AAŁódź": false,
		"AA123456789012345678901234567890": true, "AA123456789012345678901234567890X": false,
	} {
		if got := ValidRoleName(name); got != want {
			t.Errorf("ValidRoleName(%q) = %v; want %v", name, got, want)
		}
	}
	if !HasRolePrefix("aaUser") || HasRolePrefix("AA") || HasRolePrefix("Kierownicy") {
		t.Error("HasRolePrefix")
	}
}

func TestResolve(t *testing.T) {
	roles := []Role{
		DefaultAdminRole(timeZero),
		{Name: "AARegistrar", Permissions: []string{UsersView, UsersCreate}},
		{Name: "AAViewer", Permissions: []string{UsersView}},
	}
	a := Resolve(false, []string{"aaregistrar", "AAViewer", "AAUser", "Ksiegowosc", "AAuser"}, roles)
	if !slices.Equal(a.Roles, []string{"AARegistrar", "AAViewer"}) || !slices.Equal(a.UndefinedGroups, []string{"AAUser"}) {
		t.Fatalf("roles %v, undefined %v", a.Roles, a.UndefinedGroups)
	}
	if !a.CanLogIn() || !a.Has(UsersCreate) || a.Has(RolesManage) || a.SuperAdmin {
		t.Errorf("access = %+v", a)
	}
	if !slices.Equal(a.Permissions(), []string{UsersView, UsersCreate}) {
		t.Errorf("Permissions = %v", a.Permissions())
	}
	// A group without a definition gives nothing: no login.
	if none := Resolve(false, []string{"AAUser"}, roles); none.CanLogIn() || len(none.Permissions()) != 0 {
		t.Errorf("undefined group grants %+v", none)
	}
	admin := Resolve(false, []string{"AAAdmin"}, roles)
	if !slices.Equal(admin.Permissions(), AllPermissions()) {
		t.Errorf("AAAdmin permissions = %v", admin.Permissions())
	}
	zero := Resolve(true, nil, roles)
	if !zero.CanLogIn() || !zero.Has(RolesManage) || len(zero.Roles) != 0 {
		t.Errorf("account 0 = %+v", zero)
	}
}

func TestMayGrant(t *testing.T) {
	roles := []Role{
		DefaultAdminRole(timeZero),
		{Name: "AARegistrar", Permissions: []string{UsersView, UsersCreate}},
		{Name: "AAViewer", Permissions: []string{UsersView}},
		{Name: "AARoles", Permissions: []string{UsersView, UsersSetRoles}},
	}
	admin := Resolve(false, []string{"AAAdmin"}, roles)
	zero := Resolve(true, nil, roles)
	limited := Resolve(false, []string{"AARoles"}, roles)
	cases := []struct {
		who  Access
		role string
		want bool
	}{
		{zero, "AAAdmin", true},
		{admin, "AAAdmin", false}, // only SuperAdmin grants AAAdmin
		{admin, "AARegistrar", true},
		{limited, "AAViewer", true},     // has users.view
		{limited, "AARegistrar", false}, // lacks users.create: no escalation
	}
	for _, c := range cases {
		r, _ := Find(roles, c.role)
		if got := c.who.MayGrant(r); got != c.want {
			t.Errorf("MayGrant(%s) by %v = %v; want %v", c.role, c.who.Roles, got, c.want)
		}
	}
}
