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
//	operator  – on the server, for a member of the "adminaxis" group or root
//	root      – only as root (sudo): what the installer does
//	perm:X|operator – either
//
// A command not listed needs only a login. A group (e.g. "users") is shown
// when any of its commands is.
var commandAccess = map[string]string{
	"login": "public",
	"help":  "public",
	"exit":  "public",
	"end":   "public",

	"users list":      "perm:users.view",
	"users show":      "perm:users.view",
	"users create":    "perm:users.create",
	"users set-roles": "perm:users.set_roles",

	"roles list":        "perm:roles.view",
	"roles show":        "perm:roles.view",
	"roles permissions": "perm:roles.view",
	"roles create":      "perm:roles.manage",
	"roles update":      "perm:roles.manage",
	"roles delete":      "perm:roles.manage",

	"directory-services setup internal": "super",
	"directory-services setup ad":       "super",

	"ldap status":               "perm:system.view|operator",
	"ldap logs":                 "perm:system.view|operator",
	"ldap repair":               "operator",
	"ldap deploy":               "root",
	"ldap reset-admin-password": "operator",
	"db status":                 "perm:system.view|operator",
	"db logs":                   "perm:system.view|operator",
	"db repair":                 "operator",
	"db deploy":                 "root",
}

// commandArgs says what a command's arguments are, for Tab: "users" (logins)
// or "roles" (role names); "users roles…" means a login, then roles.
var commandArgs = map[string]string{
	"users show":      "users",
	"users set-roles": "users roles…",
	"roles show":      "roles",
	"roles update":    "roles",
	"roles delete":    "roles",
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
		case alt == "operator":
			ok = ok || s.root || s.operator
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

func minArgs(what, example string) cobra.PositionalArgs {
	return func(cmd *cobra.Command, args []string) error {
		if len(args) == 0 {
			return fmt.Errorf("podaj %s, np.: %s", what, example)
		}
		return nil
	}
}
