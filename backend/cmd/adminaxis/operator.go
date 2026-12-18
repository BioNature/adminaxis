package main

import (
	"errors"
	"fmt"
	"os"
	"os/exec"
	"os/user"
	"slices"
	"strconv"
	"strings"
)

// Server operators: members of the local group "adminaxis" on the host where
// AdminAxis runs may use the service tools (ldap/db status, logs, repair,
// reset-admin-password) without typing sudo. The installer adds a sudo rule
// for exactly these commands (sudoersRule); the CLI then runs them as root
// through "sudo -n" by itself. This is for running the server – managing
// people and roles still needs logging in to AdminAxis with one's own account.
//
// Membership is in practice root on this server (the repairs reach k3s and
// files with passwords), so the group is only for trusted administrators.

const (
	operatorGroup = "adminaxis"
	installedBin  = "/usr/local/bin/adminaxis"
)

// operatorCommands are the commands of the sudo rule the installer writes to
// /etc/sudoers.d/adminaxis (a test checks scripts/install.sh). Arguments
// listed in a sudo rule must match exactly, so nothing else – no deploy, no
// --image or --image-archive – can be run through it.
var operatorCommands = [][]string{
	{"ldap", "status"},
	{"ldap", "logs", "--tail", "*"},
	{"ldap", "repair"},
	{"ldap", "reset-admin-password"},
	{"db", "status"},
	{"db", "logs", "--tail", "*"},
	{"db", "repair"},
}

// errReported is returned when the command already told the person what went
// wrong (the elevated copy printed its own error): exit code 1, no message.
var errReported = errors.New("")

// inOperatorGroup reports whether this session has the "adminaxis" group.
// sudo checks the groups of the session, not the group database, so someone
// just added with "usermod -aG" gets it after logging in again
// (addedNotActive).
func inOperatorGroup() bool {
	g, err := user.LookupGroup(operatorGroup)
	if err != nil {
		return false
	}
	gid, err := strconv.Atoi(g.Gid)
	if err != nil {
		return false
	}
	groups, _ := os.Getgroups()
	return os.Getgid() == gid || slices.Contains(groups, gid)
}

// addedNotActive reports whether the user is in the group in the group
// database but this session does not have it yet.
func addedNotActive() bool {
	g, err := user.LookupGroup(operatorGroup)
	if err != nil {
		return false
	}
	u, err := user.Current()
	if err != nil {
		return false
	}
	ids, err := u.GroupIds()
	return err == nil && slices.Contains(ids, g.Gid) && !inOperatorGroup()
}

// asOperator runs a service command as root. As root it returns false and the
// caller does the work itself; for a member of the "adminaxis" group it runs
// args through sudo -n and returns true with the result; anyone else gets an
// explanation.
func asOperator(args ...string) (done bool, err error) {
	if os.Geteuid() == 0 {
		return false, nil
	}
	if addedNotActive() {
		return true, fmt.Errorf("konto jest już w grupie %s, ale ta sesja jeszcze tego nie wie – wyloguj się z serwera "+
			"i zaloguj ponownie (albo teraz: sudo adminaxis %s)", operatorGroup, strings.Join(args, " "))
	}
	if !inOperatorGroup() {
		return true, fmt.Errorf("to polecenie działa tylko na serwerze AdminAxis, dla konta z grupy %s "+
			"(dodanie: sudo usermod -aG %s TWOJ-LOGIN) albo przez: sudo adminaxis %s",
			operatorGroup, operatorGroup, strings.Join(args, " "))
	}
	if _, err := os.Stat(installedBin); err != nil {
		return true, fmt.Errorf("brak %s – ta kopia programu nie jest zainstalowana na serwerze", installedBin)
	}
	c := exec.Command("sudo", append([]string{"-n", installedBin}, args...)...)
	c.Stdin, c.Stdout = os.Stdin, os.Stdout
	var stderr strings.Builder
	c.Stderr = &prefixWriter{dst: os.Stderr, buf: &stderr}
	err = c.Run()
	if err == nil {
		return true, nil
	}
	if strings.Contains(stderr.String(), "password is required") || strings.Contains(stderr.String(), "hasło jest wymagane") ||
		strings.Contains(stderr.String(), "not allowed") || strings.Contains(stderr.String(), "may not run") {
		return true, fmt.Errorf("brak reguły sudo dla grupy %s – zaktualizuj AdminAxis instalatorem albo uruchom: sudo adminaxis %s",
			operatorGroup, strings.Join(args, " "))
	}
	var exit *exec.ExitError
	if errors.As(err, &exit) {
		return true, errReported
	}
	return true, err
}

// prefixWriter passes the elevated command's errors through and keeps a copy
// to recognise sudo's own refusals.
type prefixWriter struct {
	dst *os.File
	buf *strings.Builder
}

func (w *prefixWriter) Write(p []byte) (int, error) {
	w.buf.Write(p)
	return w.dst.Write(p)
}

// opsHint tells how to run a service command on the server.
func opsHint(args string) string {
	return "adminaxis " + args + " (na serwerze: konto z grupy " + operatorGroup + " albo sudo)"
}
