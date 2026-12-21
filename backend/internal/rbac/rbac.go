// Package rbac holds the AdminAxis permission model
// (docs/architektura/plan-backendu.md, section 7, "Uprawnienia – model RBAC"):
// modules and their permissions are defined here, in code, because only code
// can check them; roles are data (Store) that administrators edit.
package rbac

import (
	"regexp"
	"slices"
	"strings"
)

// Permissions of the Użytkownicy module. A new module adds its own list to
// Modules; its permissions then appear in the panel to be chosen.
const (
	UsersView     = "users.view"
	UsersCreate   = "users.create"
	UsersSetRoles = "users.set_roles"
	UsersEdit     = "users.edit"
	UsersPassword = "users.reset_password"
	UsersDisable  = "users.disable"
	UsersDelete   = "users.delete"
	UsersApprove  = "users.approve_changes"
	RolesView     = "roles.view"
	RolesManage   = "roles.manage"
	SystemView    = "system.view"
	// SelfMobile: changing one's own mobile number (self-service, AAUser).
	SelfMobile = "self.edit_mobile"
	// SelfRequest: asking for a change of one's name or job title.
	SelfRequest = "self.request_changes"
	// Permissions of the SMS module (initializing it is SuperAdmin's).
	SMSSend    = "sms.send"
	SMSHistory = "sms.history"
	// The company certificate authority (initializing it is SuperAdmin's).
	CAView = "ca.view"
)

// Permission is one operation of a module.
type Permission struct {
	ID    string
	Title string
}

// Module is a part of AdminAxis that permissions are granted for.
type Module struct {
	ID          string
	Title       string
	Permissions []Permission
}

// Modules is the permission catalogue, in display order.
var Modules = []Module{
	{ID: "users", Title: "Użytkownicy", Permissions: []Permission{
		{UsersView, "Przeglądanie kont"},
		{UsersCreate, "Zakładanie kont"},
		{UsersEdit, "Zmiana danych osób (imię, nazwisko, e-mail, telefon, stanowisko…)"},
		{UsersPassword, "Reset hasła (link e-mailem albo hasło stałe)"},
		{UsersDisable, "Wyłączanie, włączanie i odblokowywanie kont"},
		{UsersDelete, "Usuwanie kont (wcześniej wyłączonych)"},
		{UsersApprove, "Zatwierdzanie zgłoszeń zmian danych (imię, nazwisko, stanowisko)"},
		{UsersSetRoles, "Nadawanie i odbieranie ról"},
		{RolesView, "Przeglądanie ról"},
		{RolesManage, "Tworzenie, zmiana i usuwanie ról"},
	}},
	{ID: "self", Title: "Moje konto", Permissions: []Permission{
		{SelfMobile, "Zmiana własnego telefonu komórkowego"},
		{SelfRequest, "Zgłaszanie zmiany własnego imienia, nazwiska i stanowiska"},
	}},
	{ID: "sms", Title: "SMS", Permissions: []Permission{
		{SMSSend, "Wysyłanie SMS-ów (do osób z katalogu i na wpisane numery)"},
		{SMSHistory, "Przeglądanie historii wysłanych SMS-ów"},
	}},
	{ID: "ca", Title: "Certyfikaty", Permissions: []Permission{
		{CAView, "Podgląd urzędu certyfikacji i pobieranie certyfikatu głównego"},
	}},
	{ID: "system", Title: "System", Permissions: []Permission{
		{SystemView, "Stan i logi usług (katalog, baza danych)"},
	}},
}

// AllPermissions returns every permission identifier, in catalogue order.
func AllPermissions() []string {
	var out []string
	for _, m := range Modules {
		for _, p := range m.Permissions {
			out = append(out, p.ID)
		}
	}
	return out
}

// IsPermission reports whether id is a permission in the catalogue.
func IsPermission(id string) bool { return slices.Contains(AllPermissions(), id) }

// NormalizePermissions returns ps without duplicates, in catalogue order, and
// the identifiers that are not in the catalogue.
func NormalizePermissions(ps []string) (known, unknown []string) {
	for _, id := range AllPermissions() {
		if slices.Contains(ps, id) {
			known = append(known, id)
		}
	}
	for _, p := range ps {
		if !IsPermission(p) && !slices.Contains(unknown, p) {
			unknown = append(unknown, p)
		}
	}
	return known, unknown
}

const (
	// SuperAdmin is account 0's role. It is not a directory group, is never
	// stored and cannot be granted to anyone else.
	SuperAdmin = "SuperAdmin"
	// AdminRole is the built-in role for people from the directory. It starts
	// with every permission and only SuperAdmin may edit or grant it.
	AdminRole = "AAAdmin"
	// UserRole is the built-in self-service role, given to new accounts
	// by default. Its own password a person may always change.
	UserRole = "AAUser"
	// RolePrefix starts every role name, so directory groups that are roles
	// are recognizable.
	RolePrefix = "AA"
)

var roleNameRE = regexp.MustCompile(`^AA[A-Za-z0-9]{1,30}$`)

// ValidRoleName reports whether name can name a role: "AA" followed by 1–30
// letters or digits (it must also be a valid group name in AD and LDAP).
func ValidRoleName(name string) bool { return roleNameRE.MatchString(name) }

// HasRolePrefix reports whether a directory group name looks like a role.
func HasRolePrefix(group string) bool {
	return len(group) > len(RolePrefix) && strings.EqualFold(group[:len(RolePrefix)], RolePrefix)
}
