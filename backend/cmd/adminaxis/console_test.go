package main

import (
	"slices"
	"strings"
	"testing"
)

func TestSplitArgs(t *testing.T) {
	for _, tc := range []struct {
		in   string
		want []string
	}{
		{"users list", []string{"users", "list"}},
		{"  users   list  ", []string{"users", "list"}},
		{`login -u "Jan Kowalski"`, []string{"login", "-u", "Jan Kowalski"}},
		{`login -u 'a "b" c'`, []string{"login", "-u", `a "b" c`}},
		{`a\ b c`, []string{"a b", "c"}},
		{`x ""`, []string{"x", ""}},
		{"\tusers\tlist", []string{"users", "list"}},
	} {
		got, err := splitArgs(tc.in)
		if err != nil || !slices.Equal(got, tc.want) {
			t.Errorf("splitArgs(%q) = %q, %v; want %q", tc.in, got, err, tc.want)
		}
	}
	for _, bad := range []string{`login "abc`, `x 'y`, `trailing\`} {
		if _, err := splitArgs(bad); err == nil {
			t.Errorf("splitArgs(%q): want error", bad)
		}
	}
}

func TestCompleter(t *testing.T) {
	root := newRootCmd(true)
	root.InitDefaultHelpCmd()
	complete := newCompleter(root)

	for _, tc := range []struct {
		line     string
		wantHead string
		want     []string
	}{
		{"", "", []string{"db ", "directory ", "exit ", "help ", "ldap ", "login ", "logout ", "roles ", "users ", "version ", "whoami "}},
		{"ldap r", "ldap ", []string{"repair ", "reset-admin-password "}},
		{"us", "", []string{"users "}},
		{"users ", "users ", []string{"create ", "list ", "set-roles ", "show "}},
		{"users l", "users ", []string{"list "}},
		{"directory setup ", "directory setup ", []string{"ad ", "internal "}},
		{"users create jan --r", "users create jan ", []string{"--role "}},
		{"lo", "", []string{"login ", "logout "}},
		{"login --s", "login ", []string{"--server "}},
		{"login -u jan --ca", "login -u jan ", []string{"--ca-cert "}},
		{"nothing ", "nothing ", nil},
	} {
		head, got, tail := complete(tc.line, len(tc.line))
		slices.Sort(got)
		if head != tc.wantHead || tail != "" || !slices.Equal(got, tc.want) {
			t.Errorf("complete(%q) = %q, %q, %q; want %q, %q", tc.line, head, got, tail, tc.wantHead, tc.want)
		}
	}
}

func TestConsoleTreeHasNoServe(t *testing.T) {
	for _, c := range newRootCmd(true).Commands() {
		if c.Name() == "serve" || c.Name() == "console" {
			t.Errorf("console command tree contains %q", c.Name())
		}
	}
	var names []string
	for _, c := range newRootCmd(false).Commands() {
		names = append(names, c.Name())
	}
	if got := strings.Join(names, " "); !strings.Contains(got, "serve") || !strings.Contains(got, "console") || strings.Contains(got, "exit") {
		t.Errorf("CLI command tree = %s; want serve and console, no exit", got)
	}
}

func TestTranslate(t *testing.T) {
	for in, want := range map[string]string{
		`user "jan" not found`:                                                  `nie ma konta "jan"`,
		`user "jan" already exists`:                                             `konto "jan" już istnieje`,
		`password must have at least 12 characters`:                             `hasło musi mieć co najmniej 12 znaków`,
		`unknown role "AAMagic" (defined: [AAAdmin AARegistrar])`:               `nieznana rola "AAMagic" – zdefiniowane: AAAdmin AARegistrar (nowa rola: roles create)`,
		`permission "users.create" required`:                                    `brak uprawnienia "users.create" – poproś administratora o odpowiednią rolę`,
		`role "AAX" has 2 members; delete with force to take it away from them`: `rolę "AAX" ma 2 os. – żeby ją usunąć i im odebrać, dodaj --force`,
		`something new`: `something new`,
	} {
		if got := translate(in); got != want {
			t.Errorf("translate(%q) = %q; want %q", in, got, want)
		}
	}
}
