package main

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"os/user"
	"path/filepath"
	"slices"
	"strconv"
	"strings"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/spf13/cobra"
)

// Server operators. On the server only members of the local group
// "adminaxis" (and root) may run AdminAxis at all (the installer makes the
// program root:adminaxis 0750). Membership gives the program, not the tools:
// what the console shows and runs depends on logging in (account 0 for the
// service repairs, the roles for everything else).
//
// The repairs (ldap/db repair, ldap reset-admin-password) must run as root.
// For a group member logged in as account 0 the CLI runs them through a sudo
// rule the installer writes for exactly these commands with --as-operator;
// the root copy then checks again, against the local Control Plane, that the
// person's saved session is account 0 (verifyOperatorSession) – so the rule
// cannot be used without that login. sudo (root) itself stays the emergency
// path when AdminAxis or OpenLDAP does not work.

const (
	operatorGroup = "adminaxis"
	installedBin  = "/usr/local/bin/adminaxis"
	operatorFlag  = "--as-operator"
	serverEnvFile = "/etc/adminaxis/adminaxis.env"
)

// operatorCommands are the commands of the sudo rule the installer writes to
// /etc/sudoers.d/adminaxis (a test checks scripts/install.sh). Arguments
// listed in a sudo rule must match exactly, so nothing else can be run.
var operatorCommands = [][]string{
	{"ldap", "repair", operatorFlag},
	{"ldap", "reset-admin-password", operatorFlag},
	{"db", "repair", operatorFlag},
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

// asOperator runs a service repair as root. As root it returns false and the
// caller does the work itself; a member of the "adminaxis" group logged in as
// account 0 gets it run through sudo -n; anyone else an explanation.
func asOperator(args ...string) (done bool, err error) {
	if os.Geteuid() == 0 {
		return false, nil
	}
	emergency := "awaryjnie, gdy AdminAxis nie działa: sudo adminaxis " + strings.Join(args, " ")
	if addedNotActive() {
		return true, fmt.Errorf("konto jest już w grupie %s, ale ta sesja jeszcze tego nie wie – wyloguj się z serwera i zaloguj ponownie", operatorGroup)
	}
	if !inOperatorGroup() {
		return true, fmt.Errorf("naprawy działają tylko na serwerze AdminAxis, dla konta z grupy %s zalogowanego kontem 0 (%s)", operatorGroup, emergency)
	}
	if err := requireAccountZero(context.Background()); err != nil {
		return true, fmt.Errorf("%v (%s)", err, emergency)
	}
	if _, err := os.Stat(installedBin); err != nil {
		return true, fmt.Errorf("brak %s – ta kopia programu nie jest zainstalowana na serwerze", installedBin)
	}
	c := exec.Command("sudo", append(append([]string{"-n", installedBin}, args...), operatorFlag)...)
	c.Stdin, c.Stdout = os.Stdin, os.Stdout
	var stderr strings.Builder
	c.Stderr = &prefixWriter{dst: os.Stderr, buf: &stderr}
	err = c.Run()
	if err == nil {
		return true, nil
	}
	if strings.Contains(stderr.String(), "password is required") || strings.Contains(stderr.String(), "hasło jest wymagane") ||
		strings.Contains(stderr.String(), "not allowed") || strings.Contains(stderr.String(), "may not run") {
		return true, fmt.Errorf("brak reguły sudo dla grupy %s – zaktualizuj AdminAxis instalatorem (%s)", operatorGroup, emergency)
	}
	var exit *exec.ExitError
	if errors.As(err, &exit) {
		return true, errReported
	}
	return true, err
}

// requireAccountZero checks with the API that the saved session is account 0.
func requireAccountZero(ctx context.Context) error {
	_, ac, _, err := loggedInClients()
	if err != nil {
		return errors.New("naprawy wymagają zalogowania kontem 0 (login)")
	}
	res, err := ac.WhoAmI(ctx, &adminaxisv1.WhoAmIRequest{})
	if err != nil {
		return fmt.Errorf("nie udało się sprawdzić sesji: %v", explain(err))
	}
	if !res.GetUser().GetAccountZero() {
		return fmt.Errorf("naprawy może uruchomić tylko konto 0 – jesteś zalogowany jako %s", res.GetUser().GetUsername())
	}
	return nil
}

// verifyOperatorSession runs in the root copy started through the sudo rule:
// it reads the invoking person's saved session and asks the local Control
// Plane (its own address and certificate, not the person's settings) whether
// it is account 0.
func verifyOperatorSession(ctx context.Context) error {
	refuse := func(why string) error {
		return errors.New("odmowa: " + why + " – naprawy przez grupę " + operatorGroup + " wymagają zalogowania kontem 0")
	}
	if os.Geteuid() != 0 {
		return refuse("brak uprawnień roota")
	}
	name := os.Getenv("SUDO_USER")
	if name == "" || name == "root" {
		return refuse("nie wiadomo, kto uruchomił polecenie")
	}
	u, err := user.Lookup(name)
	if err != nil {
		return refuse("nieznane konto " + name)
	}
	data, err := os.ReadFile(filepath.Join(u.HomeDir, ".config", "adminaxis", "cli.json"))
	if err != nil {
		return refuse("brak sesji konta " + name)
	}
	var saved cliConfig
	if json.Unmarshal(data, &saved) != nil || saved.Token == "" {
		return refuse("brak sesji konta " + name)
	}
	local := cliConfig{Server: "https://127.0.0.1" + localPort(), CACert: filepath.Join(systemDevCertDir, "cert.pem"), Token: saved.Token}
	c, err := newConnectClient(local)
	if err != nil {
		return refuse(err.Error())
	}
	res, err := adminaxisv1connect.NewAuthServiceClient(c).WhoAmI(ctx, &adminaxisv1.WhoAmIRequest{})
	if err != nil {
		return refuse("sesja nieważna albo AdminAxis nie odpowiada")
	}
	if !res.GetUser().GetAccountZero() {
		return refuse("sesja należy do " + res.GetUser().GetUsername())
	}
	return nil
}

// localPort is the Control Plane's port from the server's settings (":8443").
func localPort() string {
	data, _ := os.ReadFile(serverEnvFile)
	for _, line := range strings.Split(string(data), "\n") {
		if v, ok := strings.CutPrefix(strings.TrimSpace(line), "ADMINAXIS_ADDR="); ok {
			if i := strings.LastIndex(v, ":"); i >= 0 {
				return v[i:]
			}
		}
	}
	return ":8443"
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
	return "adminaxis " + args + " (na serwerze, zalogowany kontem 0; awaryjnie: sudo adminaxis " + args + ")"
}

// addOperatorFlag adds the hidden --as-operator flag used by the sudo rule.
func addOperatorFlag(cmd *cobra.Command, v *bool) {
	cmd.Flags().BoolVar(v, strings.TrimPrefix(operatorFlag, "--"), false, "uruchomione przez regułę sudo grupy adminaxis")
	_ = cmd.Flags().MarkHidden(strings.TrimPrefix(operatorFlag, "--"))
}
