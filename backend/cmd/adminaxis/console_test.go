package main

import (
	"os"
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
	everything := &console{state: accessState{loggedIn: true, accountZero: true, root: true}}
	complete := newCompleter(everything.tree, everything.currentPath, func(kind string) []string {
		return map[string][]string{"roles": {"AAAdmin", "AAUser"}, "users": {"anna.nowak", "jan.kowalski"}}[kind]
	})

	for _, tc := range []struct {
		line     string
		wantHead string
		want     []string
	}{
		{"", "", []string{"ca ", "db ", "directory-services ", "end ", "exit ", "help ", "ldap ", "login ", "logout ", "mail ", "password-reset ", "profile ", "roles ", "sms ", "users ", "version ", "whoami "}},
		{"ldap r", "ldap ", []string{"repair ", "reset-admin-password "}},
		{"us", "", []string{"users "}},
		{"users ", "users ", []string{"approve ", "create ", "disable ", "edit ", "enable ", "list ", "ous ", "reject ", "remove ", "requests ", "reset-password ", "send-reset-link ", "set-roles ", "show ", "suggest-login "}},
		{"users l", "users ", []string{"list "}},
		{"directory-services setup ", "directory-services setup ", []string{"ad ", "internal "}},
		{"users create jan --r", "users create jan ", []string{"--role "}},
		{"lo", "", []string{"login ", "logout "}},
		{"login --s", "login ", []string{"--server "}},
		{"login -u jan --ca", "login -u jan ", []string{"--ca-cert "}},
		{"nothing ", "nothing ", nil},
		{"roles show ", "roles show ", []string{"AAAdmin ", "AAUser "}},
		{"roles show AAU", "roles show ", []string{"AAUser "}},
		{"users show j", "users show ", []string{"jan.kowalski "}},
		{"users set-roles jan.kowalski A", "users set-roles jan.kowalski ", []string{"AAAdmin ", "AAUser "}},
		{"users set-roles jan.kowalski AAUser AAA", "users set-roles jan.kowalski AAUser ", []string{"AAAdmin "}},
		{"users list ", "users list ", nil},
	} {
		head, got, tail := complete(tc.line, len(tc.line))
		slices.Sort(got)
		if head != tc.wantHead || tail != "" || !slices.Equal(got, tc.want) {
			t.Errorf("complete(%q) = %q, %q, %q; want %q, %q", tc.line, head, got, tail, tc.wantHead, tc.want)
		}
	}
}

func TestConsoleVisibility(t *testing.T) {
	names := func(st accessState, path []string, line string) []string {
		c := &console{state: st, path: path}
		_, got, _ := newCompleter(c.tree, c.currentPath, nil)(line, len(line))
		slices.Sort(got)
		return got
	}
	for _, tc := range []struct {
		name string
		st   accessState
		path []string
		line string
		want []string
	}{
		{"before login", accessState{}, nil, "", []string{"end ", "exit ", "help ", "login ", "password-reset "}},
		{"before login as root: emergency tools", accessState{root: true}, nil, "ldap ", []string{"deploy ", "logs ", "repair ", "reset-admin-password ", "status "}},
		{"group adminaxis, not logged in: only login", accessState{operator: true}, nil, "", []string{"end ", "exit ", "help ", "login ", "password-reset "}},
		{"group adminaxis + account 0: repairs, no deploy", accessState{loggedIn: true, accountZero: true, operator: true}, nil, "ldap ", []string{"logs ", "repair ", "reset-admin-password ", "status "}},
		{"account 0 outside the server: status and logs only", accessState{loggedIn: true, accountZero: true}, nil, "db ", []string{"logs ", "status "}},
		{"group adminaxis + AAAdmin: no repairs", accessState{loggedIn: true, operator: true, perms: []string{"system.view"}}, nil, "ldap ", []string{"logs ", "status "}},
		{"viewer (users.view)", accessState{loggedIn: true, perms: []string{"users.view"}}, nil, "", []string{"directory-services ", "end ", "exit ", "help ", "login ", "logout ", "password-reset ", "profile ", "users ", "version ", "whoami "}},
		{"AAUser: own profile only", accessState{loggedIn: true, perms: []string{"self.edit_mobile"}}, nil, "", []string{"directory-services ", "end ", "exit ", "help ", "login ", "logout ", "password-reset ", "profile ", "version ", "whoami "}},
		{"AAUser in profile", accessState{loggedIn: true, perms: []string{"self.edit_mobile", "self.request_changes"}}, []string{"profile"}, "", []string{"cancel ", "end ", "exit ", "help ", "password ", "request ", "requests ", "set-mobile ", "show "}},
		{"no self.edit_mobile: no set-mobile", accessState{loggedIn: true}, []string{"profile"}, "", []string{"cancel ", "end ", "exit ", "help ", "password ", "requests ", "show "}},
		{"viewer in users", accessState{loggedIn: true, perms: []string{"users.view"}}, []string{"users"}, "", []string{"end ", "exit ", "help ", "list ", "show "}},
		{"AAAdmin: service status, no repairs", accessState{loggedIn: true, perms: []string{"users.view", "roles.view", "system.view"}}, nil, "db ", []string{"logs ", "status "}},
		{"AAAdmin: no directory setup (old name still works)", accessState{loggedIn: true, perms: []string{"system.view"}}, nil, "directory ", []string{"status "}},
		{"level users: first word from the level only", accessState{loggedIn: true, accountZero: true}, []string{"users"}, "who", nil},
		{"level users: a full command from the top completes", accessState{loggedIn: true, accountZero: true}, []string{"users"}, "roles l", []string{"list "}},
	} {
		if got := names(tc.st, tc.path, tc.line); !slices.Equal(got, tc.want) {
			t.Errorf("%s: complete(%q) = %q; want %q", tc.name, tc.line, got, tc.want)
		}
	}
}

func TestConsoleLevels(t *testing.T) {
	c := &console{state: accessState{loggedIn: true, accountZero: true}}
	if !c.handleLevel([]string{"users"}) || c.prompt() != "adminaxis(users)> " {
		t.Fatalf("enter users: path %v prompt %q", c.path, c.prompt())
	}
	root := c.tree()
	for in, want := range map[string]string{
		"list":           "users list",
		"show jan":       "users show jan",
		"whoami":         "whoami",
		"roles list":     "roles list",
		"users list":     "users list",
		"help":           "help users",
		"help set-roles": "help users set-roles",
		"bogus":          "users bogus",
	} {
		if got := strings.Join(c.resolve(root, strings.Fields(in)), " "); got != want {
			t.Errorf("at users: %q -> %q; want %q", in, got, want)
		}
	}
	if c.handleLevel([]string{"list"}) {
		t.Error("list is a command, not a level")
	}
	c.handleLevel([]string{"directory"})
	c.handleLevel([]string{"setup"})
	if c.prompt() != "adminaxis(directory-services setup)> " {
		t.Fatalf("nested level prompt %q", c.prompt())
	}
	c.handleLevel([]string{"exit"})
	if c.prompt() != "adminaxis(directory-services)> " {
		t.Fatalf("exit goes one level up: %q", c.prompt())
	}
	c.handleLevel([]string{"end"})
	if len(c.path) != 0 || c.quit {
		t.Fatalf("end: path %v quit %v", c.path, c.quit)
	}
	c.handleLevel([]string{"exit"})
	if !c.quit {
		t.Fatal("exit at the top quits")
	}
	// Unknown words after a group are an error, not the group's help.
	c.path = []string{"users"}
	if cmd, rest, _ := c.tree().Find(c.resolve(c.tree(), []string{"bogus"})); !cmd.HasSubCommands() || len(rest) != 1 {
		t.Errorf("users bogus resolved to %s %v", cmd.Name(), rest)
	}
	c.path = nil
	// Levels the person may not use cannot be entered.
	u := &console{state: accessState{loggedIn: true, perms: []string{"users.view"}}}
	if u.handleLevel([]string{"roles"}) {
		t.Error("AAUser entered roles")
	}
}

func TestArgErrorsInPolish(t *testing.T) {
	root := (&console{state: accessState{loggedIn: true, accountZero: true}}).tree()
	for line, want := range map[string]string{
		"roles show":      "podaj nazwę roli, np.: roles show AAAdmin",
		"users show":      "podaj login, np.: users show jan.kowalski",
		"users set-roles": "podaj login (a po nim role)",
		"roles show a b":  "za dużo argumentów",
		"whoami extra":    "whoami nie przyjmuje argumentów",
	} {
		root.SetArgs(strings.Fields(line))
		err := root.Execute()
		if err == nil || !strings.Contains(err.Error(), want) {
			t.Errorf("%q: %v; want %q", line, err, want)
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

// TestSudoRuleMatchesCommands: the installer's sudo rule allows exactly the
// commands the CLI runs through it (asOperator) – nothing more.
func TestSudoRuleMatchesCommands(t *testing.T) {
	b, err := os.ReadFile("../../../scripts/install.sh")
	if err != nil {
		t.Fatal(err)
	}
	s := string(b)
	start := strings.Index(s, "Cmnd_Alias ADMINAXIS_OPS")
	end := strings.Index(s[start:], "\n%")
	rule := strings.NewReplacer("\\\\\n", " ", "\t", " ").Replace(s[start : start+end])
	var got []string
	for _, c := range strings.Split(strings.SplitN(rule, "=", 2)[1], ",") {
		got = append(got, strings.Join(strings.Fields(c), " "))
	}
	var want []string
	for _, c := range operatorCommands {
		want = append(want, "$INSTALL_BIN "+strings.Join(c, " "))
	}
	if !slices.Equal(got, want) {
		t.Errorf("sudo rule in install.sh = %q; want %q", got, want)
	}
}

func TestQuestionMark(t *testing.T) {
	c := &console{state: accessState{loggedIn: true, accountZero: true}, path: []string{"users"}}
	for line, want := range map[string]bool{
		"?": true, "show ?": true, "l?": true, "roles ?": true,
		"list": false, "show jan": false,
	} {
		devnull, _ := os.Open(os.DevNull)
		stdout, stderr := os.Stdout, os.Stderr
		os.Stdout, os.Stderr = devnull, devnull
		got := c.question(strings.Fields(line))
		os.Stdout, os.Stderr = stdout, stderr
		devnull.Close()
		if got != want {
			t.Errorf("question(%q) = %v; want %v", line, got, want)
		}
	}
}
