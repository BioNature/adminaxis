package main

import (
	"fmt"
	"slices"
	"strings"

	"github.com/spf13/cobra"
)

// Who sees which command in the console. This is only what the console
// shows and completes – the server checks every call by itself (the same
// permissions), so hiding a command is tidiness, not the protection.
//
//	public    – also before logging in
//	perm:X    – logged in with permission X (SuperAdmin has all)
//	super     – account 0 only
//	super+operator – account 0 logged in, on the server in the "adminaxis"
//	                 group (the repairs, run through its sudo rule)
//	root      – as root (sudo): the emergency path, also before logging in
//	perm:X|root – either
//
// Membership in the "adminaxis" group alone shows nothing: it only lets one
// run the program on the server.
//
// A command not listed needs only a login. A group (e.g. "users") is shown
// when any of its commands is.
var commandAccess = map[string]string{
	"login": "public",

	"password-reset sms":  "public",
	"password-reset link": "public",

	"mail status": "super",
	"mail set":    "super",
	"mail test":   "super",
	"help":        "public",
	"exit":        "public",
	"end":         "public",

	"profile set-mobile":    "perm:self.edit_mobile",
	"profile request":       "perm:self.request_changes",
	"users requests":        "perm:users.approve_changes",
	"users approve":         "perm:users.approve_changes",
	"users reject":          "perm:users.approve_changes",
	"users list":            "perm:users.view",
	"users show":            "perm:users.view",
	"users create":          "perm:users.create",
	"users set-roles":       "perm:users.set_roles",
	"users edit":            "perm:users.edit",
	"users reset-password":  "perm:users.reset_password",
	"users send-reset-link": "perm:users.reset_password",
	"users disable":         "perm:users.disable",
	"users enable":          "perm:users.disable",
	"users remove":          "perm:users.delete",
	"users ous":             "perm:users.create",
	"users suggest-login":   "perm:users.create",

	"roles list":        "perm:roles.view",
	"roles show":        "perm:roles.view",
	"roles permissions": "perm:roles.view",
	"roles create":      "perm:roles.manage",
	"roles update":      "perm:roles.manage",
	"roles delete":      "perm:roles.manage",

	"directory-services setup internal": "super",
	"directory-services setup ad":       "super",
	"directory-services login-pattern":  "super",
	"directory-services email-pattern":  "super",

	"sms setup":    "super",
	"sms confirm":  "super",
	"sms cancel":   "super",
	"sms send":     "perm:sms.send",
	"sms contacts": "perm:sms.send",
	"sms history":  "perm:sms.history",
	"sms status":   "perm:sms.send|perm:sms.history|super",
	"sms deploy":   "root",

	"ca status":  "perm:ca.view",
	"ca root":    "perm:ca.view",
	"ca init":    "super",
	"ca confirm": "super",
	"ca cancel":  "super",
	"ca deploy":  "root",

	"ldap status":               "perm:system.view|root",
	"ldap logs":                 "perm:system.view|root",
	"ldap repair":               "super+operator|root",
	"ldap deploy":               "root",
	"ldap reset-admin-password": "super+operator|root",
	"db status":                 "perm:system.view|root",
	"db logs":                   "perm:system.view|root",
	"db repair":                 "super+operator|root",
	"db deploy":                 "root",
}

// commandArgs says what a command's arguments are, for Tab: "users" (logins)
// or "roles" (role names); "users roles…" means a login, then roles.
var commandArgs = map[string]string{
	"users show":           "users",
	"users set-roles":      "users roles…",
	"users edit":           "users",
	"users reset-password": "users",
	"users disable":        "users",
	"users enable":         "users",
	"users remove":         "users",
	"roles show":           "roles",
	"roles update":         "roles",
	"roles delete":         "roles",
}

// accessState is what the console knows about the person at the terminal.
type accessState struct {
	loggedIn    bool
	accountZero bool
	operator    bool // member of the "adminaxis" group on this server
	root        bool
	perms       []string
}

func (s accessState) has(perm string) bool {
	return s.accountZero || slices.Contains(s.perms, perm)
}

// commandKey is a command's path without the root, e.g. "users list".
func commandKey(c *cobra.Command) string {
	var parts []string
	for ; c != nil && c.HasParent(); c = c.Parent() {
		parts = append([]string{c.Name()}, parts...)
	}
	return strings.Join(parts, " ")
}

func (s accessState) allowed(c *cobra.Command) bool {
	rule := commandAccess[commandKey(c)]
	if rule == "public" {
		return true
	}
	ok := false
	for _, alt := range strings.Split(rule, "|") {
		switch {
		case alt == "root":
			ok = ok || s.root
		case alt == "super+operator":
			ok = ok || (s.accountZero && s.operator)
		case !s.loggedIn:
		case alt == "":
			ok = true
		case alt == "super":
			ok = ok || s.accountZero
		case strings.HasPrefix(alt, "perm:"):
			ok = ok || s.has(strings.TrimPrefix(alt, "perm:"))
		}
	}
	return ok
}

// prune removes from the tree the commands s may not use; it returns whether
// c itself stays.
func (s accessState) prune(c *cobra.Command) bool {
	if !c.HasSubCommands() {
		return s.allowed(c)
	}
	for _, sub := range c.Commands() {
		if !s.prune(sub) {
			c.RemoveCommand(sub)
		}
	}
	return c.HasSubCommands() || (c.Runnable() && s.allowed(c))
}

// noArgs, exactArg and minArgs check arguments with messages in Polish.
func noArgs(cmd *cobra.Command, args []string) error {
	if len(args) > 0 {
		return fmt.Errorf("%s nie przyjmuje argumentów (zbędne: %s)", strings.TrimSpace(commandKey(cmd)), strings.Join(args, " "))
	}
	return nil
}

func exactArg(what, example string) cobra.PositionalArgs {
	return func(cmd *cobra.Command, args []string) error {
		switch {
		case len(args) == 0:
			return fmt.Errorf("podaj %s, np.: %s", what, example)
		case len(args) > 1:
			return fmt.Errorf("za dużo argumentów – podaj tylko %s, np.: %s (tekst ze spacjami w cudzysłowie)", what, example)
		}
		return nil
	}
}

// exactArgs wants exactly n arguments.
func exactArgs(n int, what, example string) cobra.PositionalArgs {
	return func(cmd *cobra.Command, args []string) error {
		if len(args) != n {
			return fmt.Errorf("podaj %s, np.: %s (tekst ze spacjami w cudzysłowie)", what, example)
		}
		return nil
	}
}

// maxOneArg allows one optional argument.
func maxOneArg(what, example string) cobra.PositionalArgs {
	return func(cmd *cobra.Command, args []string) error {
		if len(args) > 1 {
			return fmt.Errorf("za dużo argumentów – podaj najwyżej %s, np.: %s (tekst ze spacjami w cudzysłowie)", what, example)
		}
		return nil
	}
}

func minArgs(what, example string) cobra.PositionalArgs {
	return func(cmd *cobra.Command, args []string) error {
		if len(args) == 0 {
			return fmt.Errorf("podaj %s, np.: %s", what, example)
		}
		return nil
	}
}
