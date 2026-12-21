package db_test

import (
	"crypto/x509"
	"errors"
	"os"
	"os/exec"
	"path/filepath"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/changereq"
	"github.com/BioNature/adminaxis/backend/internal/db"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/mail"
	"github.com/BioNature/adminaxis/backend/internal/pgsys"
	"github.com/BioNature/adminaxis/backend/internal/pki"
	"github.com/BioNature/adminaxis/backend/internal/pwreset"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
	"github.com/BioNature/adminaxis/backend/internal/sms"
)

// TestPostgresIntegration runs PostgreSQL configured exactly as in k3s
// (pgsys.HBA, pgsys.ServerArgs, unprivileged, read-only root filesystem).
// It is skipped unless ADMINAXIS_TEST_POSTGRES_IMAGE names the image, e.g.
//
//	ADMINAXIS_TEST_POSTGRES_IMAGE=docker.io/library/postgres:18-alpine go test ./internal/db/
//
// The container engine is podman or docker (ADMINAXIS_TEST_ENGINE overrides).
func TestPostgresIntegration(t *testing.T) {
	image := os.Getenv("ADMINAXIS_TEST_POSTGRES_IMAGE")
	if image == "" {
		t.Skip("ADMINAXIS_TEST_POSTGRES_IMAGE not set")
	}
	engine := os.Getenv("ADMINAXIS_TEST_ENGINE")
	if engine == "" {
		engine = "podman"
		if _, err := exec.LookPath(engine); err != nil {
			engine = "docker"
		}
	}
	ca, err := pki.EnsureCA(filepath.Join(t.TempDir(), "ca"))
	if err != nil {
		t.Fatal(err)
	}
	certPEM, keyPEM, err := ca.Issue([]string{pgsys.ServerName}, 24*time.Hour)
	if err != nil {
		t.Fatal(err)
	}
	src := t.TempDir()
	for name, data := range map[string][]byte{"tls.crt": certPEM, "tls.key": keyPEM, "pg_hba.conf": []byte(pgsys.HBA)} {
		if err := os.WriteFile(filepath.Join(src, name), data, 0o644); err != nil {
			t.Fatal(err)
		}
	}
	if err := os.Chmod(src, 0o755); err != nil {
		t.Fatal(err)
	}
	// In k3s the files come from a Secret owned by root with group 70; a
	// bind mount cannot reproduce that, so they are copied with the
	// postgres user's ownership first.
	script := `set -e; mkdir -p /tmp/tls /tmp/hba
cp /src/tls.crt /src/tls.key /tmp/tls/ && chmod 600 /tmp/tls/tls.key && cp /src/pg_hba.conf /tmp/hba/
exec docker-entrypoint.sh "$@"`
	args := []string{"run", "-d", "--rm", "--user", "70:70", "--read-only", "--tmpfs", "/var/run/postgresql:mode=1777",
		"--tmpfs", "/tmp", "--tmpfs", "/var/lib/postgresql:mode=1777", "--cap-drop", "ALL", "--memory", "512m",
		"-e", "POSTGRES_PASSWORD=superuser-for-tests", "-e", "POSTGRES_INITDB_ARGS=" + pgsys.InitDBArgs, "-p", "127.0.0.1::5432",
		"-v", src + ":/src:ro,Z", "--entrypoint", "/bin/sh", image, "-c", script, "--"}
	for _, a := range pgsys.ServerArgs {
		args = append(args, strings.ReplaceAll(strings.ReplaceAll(a, "/etc/postgresql/tls", "/tmp/tls"), "/etc/postgresql/hba", "/tmp/hba"))
	}
	out, err := exec.Command(engine, args...).CombinedOutput()
	if err != nil {
		t.Fatalf("%s run: %v\n%s", engine, err, out)
	}
	id := strings.TrimSpace(string(out))
	t.Cleanup(func() {
		if t.Failed() {
			logs, _ := exec.Command(engine, "logs", id).CombinedOutput()
			t.Logf("container logs:\n%s", logs)
		}
		_ = exec.Command(engine, "rm", "-f", id).Run()
	})
	// Wait for the final server (the entrypoint restarts it after initdb).
	deadline := time.Now().Add(60 * time.Second)
	for {
		logs, _ := exec.Command(engine, "logs", id).CombinedOutput()
		if strings.Contains(string(logs), "PostgreSQL init process complete") &&
			strings.Count(string(logs), "database system is ready to accept connections") >= 2 {
			break
		}
		if time.Now().After(deadline) {
			t.Fatalf("PostgreSQL did not start:\n%s", logs)
		}
		time.Sleep(500 * time.Millisecond)
	}
	// What pgsys.Deploy does through kubectl exec.
	setup := exec.Command(engine, "exec", "-i", id, "psql", "-v", "ON_ERROR_STOP=1", "-q", "-h", "/var/run/postgresql", "-U", "postgres", "-d", "postgres")
	setup.Stdin = strings.NewReader(`CREATE ROLE adminaxis LOGIN PASSWORD 'app-password-for-tests';
CREATE DATABASE adminaxis OWNER adminaxis;`)
	if out, err := setup.CombinedOutput(); err != nil {
		t.Fatalf("psql setup: %v\n%s", err, out)
	}
	portOut, err := exec.Command(engine, "port", id, "5432/tcp").Output()
	if err != nil {
		t.Fatal(err)
	}
	addr := strings.Replace(strings.TrimSpace(strings.Split(string(portOut), "\n")[0]), "0.0.0.0", "127.0.0.1", 1)
	roots := x509.NewCertPool()
	roots.AddCert(ca.Cert)
	settings := db.Settings{Addr: addr, ServerName: pgsys.ServerName, RootCAs: roots,
		Database: pgsys.Database, User: pgsys.User, Password: "app-password-for-tests"}
	ctx := t.Context()

	pool, err := db.Open(ctx, settings)
	if err != nil {
		t.Fatal(err)
	}
	defer pool.Close()
	var ssl bool
	if err := pool.QueryRow(ctx, "SELECT ssl FROM pg_stat_ssl WHERE pid = pg_backend_pid()").Scan(&ssl); err != nil || !ssl {
		t.Fatalf("connection TLS = %v, %v; want TLS", ssl, err)
	}

	// Migrations: all on the first run, none on the second.
	applied, err := db.Migrate(ctx, pool)
	if err != nil || len(applied) != db.LatestVersion() {
		t.Fatalf("Migrate = %v, %v; want %d migrations", applied, err, db.LatestVersion())
	}
	if again, err := db.Migrate(ctx, pool); err != nil || len(again) != 0 {
		t.Fatalf("second Migrate = %v, %v; want nothing", again, err)
	}
	if v, err := db.SchemaVersion(ctx, pool); err != nil || v != db.LatestVersion() {
		t.Fatalf("SchemaVersion = %d, %v", v, err)
	}

	// Sessions survive a new pool (= a restart of AdminAxis).
	sessions := db.NewSessions(pool, time.Hour)
	token, expires, err := sessions.Create(ctx, "jan")
	if err != nil || time.Until(expires) < 59*time.Minute {
		t.Fatalf("Create = %v, %v", expires, err)
	}
	pool2, err := db.Open(ctx, settings)
	if err != nil {
		t.Fatal(err)
	}
	defer pool2.Close()
	if u, ok, err := db.NewSessions(pool2, time.Hour).Lookup(ctx, token); err != nil || !ok || u != "jan" {
		t.Fatalf("Lookup after reconnect = %q, %v, %v", u, ok, err)
	}
	if _, ok, _ := sessions.Lookup(ctx, token+"x"); ok {
		t.Error("unknown token accepted")
	}
	var stored int
	if err := pool.QueryRow(ctx, "SELECT count(*) FROM sessions WHERE token_hash = $1", []byte(token)).Scan(&stored); err != nil || stored != 0 {
		t.Errorf("raw token stored in the database (%d, %v)", stored, err)
	}
	if err := sessions.Delete(ctx, token); err != nil {
		t.Fatal(err)
	}
	if _, ok, _ := sessions.Lookup(ctx, token); ok {
		t.Error("deleted session still valid")
	}
	short := db.NewSessions(pool, time.Millisecond)
	tok2, _, _ := short.Create(ctx, "ola")
	time.Sleep(5 * time.Millisecond)
	if _, ok, _ := short.Lookup(ctx, tok2); ok {
		t.Error("expired session still valid")
	}

	testRoles(t, pool)
	testAccounts(t, pool)
	testChangeRequests(t, pool)
	testSMS(t, pool)
	testMailAndResets(t, pool)

	// Wrong CA or wrong password: refused; never a fallback without TLS.
	other, _ := pki.EnsureCA(filepath.Join(t.TempDir(), "other"))
	badCA := settings
	badCA.RootCAs = x509.NewCertPool()
	badCA.RootCAs.AddCert(other.Cert)
	for name, s := range map[string]db.Settings{"wrong CA": badCA, "wrong password": func() db.Settings { s := settings; s.Password = "nope"; return s }()} {
		p, err := db.Open(ctx, s)
		if err != nil {
			t.Fatal(err)
		}
		if err := p.Ping(ctx); err == nil {
			t.Errorf("%s: connection accepted", name)
		}
		p.Close()
	}
	// The superuser cannot log in over the network at all.
	su := settings
	su.User, su.Database, su.Password = "postgres", "postgres", "superuser-for-tests"
	p, _ := db.Open(ctx, su)
	if err := p.Ping(ctx); err == nil || !strings.Contains(err.Error(), "pg_hba.conf") {
		t.Errorf("superuser over the network: %v; want refused by pg_hba.conf", err)
	}
	p.Close()
}

func testRoles(t *testing.T, pool *pgxpool.Pool) {
	ctx := t.Context()
	roles := db.NewRoles(pool)
	list, err := roles.List(ctx)
	if err != nil || len(list) != 2 || list[0].Name != rbac.AdminRole || !list[0].AllPermissions || !list[0].Builtin ||
		list[1].Name != rbac.UserRole || !list[1].Builtin || list[1].AllPermissions || !slices.Equal(list[1].Permissions, []string{rbac.SelfMobile, rbac.SelfRequest}) {
		t.Fatalf("roles after migration = %+v, %v; want built-in AAAdmin and AAUser", list, err)
	}
	reg := rbac.Role{Name: "AARegistrar", Description: "Sekretariat", Permissions: []string{rbac.UsersView, rbac.UsersCreate}}
	if err := roles.Create(ctx, reg); err != nil {
		t.Fatal(err)
	}
	if err := roles.Create(ctx, rbac.Role{Name: "AAREGISTRAR"}); !errors.Is(err, rbac.ErrExists) {
		t.Fatalf("same name, other case: %v; want ErrExists", err)
	}
	if err := roles.Create(ctx, rbac.Role{Name: "Kierownicy"}); err == nil {
		t.Fatal("name without AA prefix accepted by the database")
	}
	// A permission of a module that is not installed survives edits.
	if _, err := pool.Exec(ctx, "INSERT INTO role_permissions VALUES ('AARegistrar', 'nextcloud.admin')"); err != nil {
		t.Fatal(err)
	}
	reg.Name, reg.Permissions = "AASekretariat", []string{rbac.UsersView}
	if err := roles.Update(ctx, "aaREGISTRAR", reg); err != nil {
		t.Fatal(err)
	}
	if err := roles.Update(ctx, "AASekretariat", rbac.Role{Name: "AAAdmin"}); !errors.Is(err, rbac.ErrExists) {
		t.Fatalf("rename onto AAAdmin: %v", err)
	}
	if err := roles.Update(ctx, "AABrak", reg); !errors.Is(err, rbac.ErrNotFound) {
		t.Fatalf("update missing role: %v", err)
	}
	list, _ = roles.List(ctx)
	got, ok := rbac.Find(list, "AASekretariat")
	if !ok || got.Description != "Sekretariat" || !slices.Equal(got.Permissions, []string{rbac.UsersView}) || got.Builtin {
		t.Fatalf("after update: %+v", list)
	}
	var kept []string
	if err := pool.QueryRow(ctx, "SELECT array_agg(permission ORDER BY permission) FROM role_permissions WHERE role = 'AASekretariat'").Scan(&kept); err != nil ||
		!slices.Equal(kept, []string{"nextcloud.admin", rbac.UsersView}) {
		t.Fatalf("stored permissions = %v, %v", kept, err)
	}
	if err := roles.Delete(ctx, "aasekretariat"); err != nil {
		t.Fatal(err)
	}
	if err := roles.Delete(ctx, "AASekretariat"); !errors.Is(err, rbac.ErrNotFound) {
		t.Fatalf("second delete: %v", err)
	}
	var orphans int
	_ = pool.QueryRow(ctx, "SELECT count(*) FROM role_permissions WHERE role <> 'AAUser'").Scan(&orphans)
	if orphans != 0 {
		t.Errorf("%d permissions left after deleting the role", orphans)
	}
}

func testAccounts(t *testing.T, pool *pgxpool.Pool) {
	ctx := t.Context()
	st := db.NewAccountStates(pool)
	if err := st.SetState(ctx, "Jan", directory.AccountState{Disabled: true}); err != nil {
		t.Fatal(err)
	}
	if err := st.SetState(ctx, "ewa", directory.AccountState{MustChangePassword: true}); err != nil {
		t.Fatal(err)
	}
	if err := st.SetState(ctx, "jan", directory.AccountState{Disabled: true, MustChangePassword: true}); err != nil {
		t.Fatal(err)
	}
	all, err := st.States(ctx)
	if err != nil || len(all) != 2 || all["jan"] != (directory.AccountState{Disabled: true, MustChangePassword: true}) || !all["ewa"].MustChangePassword {
		t.Fatalf("States = %v, %v", all, err)
	}
	if err := st.SetState(ctx, "ewa", directory.AccountState{}); err != nil {
		t.Fatal(err)
	}
	if all, _ = st.States(ctx); len(all) != 1 {
		t.Fatalf("zero state not removed: %v", all)
	}

	log := db.NewAudit(pool)
	for _, e := range []audit.Entry{
		{Actor: "admin", Action: "user.create", Target: "jan", Details: "role: AAUser"},
		{Actor: "admin", Action: "user.disable", Target: "Jan"},
		{Actor: "ewa", Action: "self.update", Target: "ewa"},
	} {
		if err := log.Record(ctx, e); err != nil {
			t.Fatal(err)
		}
	}
	got, err := log.List(ctx, "jan", 0)
	if err != nil || len(got) != 2 || got[0].Action != "user.disable" || got[1].Details != "role: AAUser" || got[0].At.IsZero() {
		t.Fatalf("List(jan) = %+v, %v", got, err)
	}
	if got, _ = log.List(ctx, "", 1); len(got) != 1 || got[0].Actor != "ewa" {
		t.Fatalf("List(all, 1) = %+v", got)
	}
}

func testChangeRequests(t *testing.T, pool *pgxpool.Pool) {
	ctx := t.Context()
	st := db.NewChangeRequests(pool)
	r, err := st.Create(ctx, changereq.Request{Username: "kasia", Comment: "po ślubie",
		Changes: []changereq.Change{{Field: "surname", Old: "Nowak", New: "Kowalska"}}})
	if err != nil || r.ID == 0 || r.State != changereq.Pending || r.Changes[0].New != "Kowalska" {
		t.Fatalf("Create = %+v, %v", r, err)
	}
	if _, err := st.Create(ctx, changereq.Request{Username: "KASIA"}); !errors.Is(err, changereq.ErrPendingExists) {
		t.Fatalf("second pending: %v", err)
	}
	closed, err := st.Close(ctx, r.ID, changereq.Approved, "jan", "OK")
	if err != nil || closed.State != changereq.Approved || closed.DecidedBy != "jan" || closed.DecidedAt.IsZero() {
		t.Fatalf("Close = %+v, %v", closed, err)
	}
	if _, err := st.Close(ctx, r.ID, changereq.Rejected, "jan", ""); !errors.Is(err, changereq.ErrNotPending) {
		t.Fatalf("closing twice: %v", err)
	}
	if _, err := st.Close(ctx, 99999, changereq.Rejected, "jan", ""); !errors.Is(err, changereq.ErrNotFound) {
		t.Fatalf("closing a missing one: %v", err)
	}
	if err := st.Reopen(ctx, r.ID); err != nil {
		t.Fatal(err)
	}
	if got, _ := st.Get(ctx, r.ID); got.State != changereq.Pending || got.DecidedBy != "" || !got.DecidedAt.IsZero() {
		t.Fatalf("after Reopen = %+v", got)
	}
	_, _ = st.Close(ctx, r.ID, changereq.Cancelled, "", "")
	if _, err := st.Create(ctx, changereq.Request{Username: "kasia", Changes: []changereq.Change{{Field: "title", New: "Szefowa"}}}); err != nil {
		t.Fatal(err)
	}
	all, err := st.List(ctx, changereq.Filter{Username: "Kasia"})
	if err != nil || len(all) != 2 || all[0].Changes[0].Field != "title" {
		t.Fatalf("List = %+v, %v", all, err)
	}
	if p, _ := st.List(ctx, changereq.Filter{State: changereq.Pending}); len(p) != 1 {
		t.Fatalf("pending = %+v", p)
	}
	var perms []string
	_ = pool.QueryRow(ctx, "SELECT array_agg(permission ORDER BY permission) FROM role_permissions WHERE role = 'AAUser'").Scan(&perms)
	if !slices.Equal(perms, []string{rbac.SelfMobile, rbac.SelfRequest}) {
		t.Errorf("AAUser permissions = %v", perms)
	}
}

func testSMS(t *testing.T, pool *pgxpool.Pool) {
	ctx := t.Context()
	st := db.NewSMS(pool)
	if _, err := st.GetSetup(ctx, sms.Active); !errors.Is(err, sms.ErrNotFound) {
		t.Fatalf("no setup: %v", err)
	}
	if _, err := st.Activate(ctx, time.Now()); !errors.Is(err, sms.ErrNotFound) {
		t.Fatalf("activate without pending: %v", err)
	}
	now := time.Now().UTC().Truncate(time.Millisecond)
	p := sms.Setup{ScriptName: "send_sms.py", Script: []byte("print(1)"), Address: "router.lan", Login: "admin",
		PasswordSealed: []byte{1, 2, 3}, ConfiguredBy: "admin", ConfiguredAt: now, TestPhone: "600700800",
		CodeHash: []byte{9}, ExpiresAt: now.Add(time.Minute), Attempts: 2}
	if err := st.PutSetup(ctx, sms.Pending, p); err != nil {
		t.Fatal(err)
	}
	p.Attempts = 3
	if err := st.PutSetup(ctx, sms.Pending, p); err != nil {
		t.Fatal(err)
	}
	got, err := st.GetSetup(ctx, sms.Pending)
	if err != nil || got.Attempts != 3 || !got.ExpiresAt.Equal(p.ExpiresAt) || string(got.Script) != "print(1)" || !got.ActivatedAt.IsZero() {
		t.Fatalf("pending = %+v, %v", got, err)
	}
	a, err := st.Activate(ctx, now)
	if err != nil || !a.ActivatedAt.Equal(now) || a.CodeHash != nil || a.TestPhone != "" || a.Attempts != 0 || a.Login != "admin" {
		t.Fatalf("Activate = %+v, %v", a, err)
	}
	if _, err := st.GetSetup(ctx, sms.Pending); !errors.Is(err, sms.ErrNotFound) {
		t.Fatalf("pending after activate: %v", err)
	}
	// A second activation replaces the active setup.
	p.Address = "bramka.lan"
	_ = st.PutSetup(ctx, sms.Pending, p)
	if a, err = st.Activate(ctx, now); err != nil || a.Address != "bramka.lan" {
		t.Fatalf("second Activate = %+v, %v", a, err)
	}
	_ = st.PutSetup(ctx, sms.Pending, p)
	if err := st.DeleteSetup(ctx, sms.Pending); err != nil {
		t.Fatal(err)
	}
	if a, _ := st.GetSetup(ctx, sms.Active); a.Address != "bramka.lan" {
		t.Fatalf("active after delete pending = %+v", a)
	}
	for i, text := range []string{"pierwszy", "drugi", "trzeci"} {
		m, err := st.AddMessage(ctx, sms.Message{Sender: "jan", Text: text,
			Deliveries: []sms.Delivery{{Phone: "500100200", Username: "jan", Sent: i != 1, Error: map[bool]string{true: "", false: "błąd"}[i != 1]}}})
		if err != nil || m.ID == 0 {
			t.Fatalf("AddMessage = %+v, %v", m, err)
		}
	}
	msgs, err := st.ListMessages(ctx, 0, 2)
	if err != nil || len(msgs) != 2 || msgs[0].Text != "trzeci" || msgs[1].Deliveries[0].Error != "błąd" {
		t.Fatalf("ListMessages = %+v, %v", msgs, err)
	}
	if older, _ := st.ListMessages(ctx, msgs[1].ID, 10); len(older) != 1 || older[0].Text != "pierwszy" || !older[0].Deliveries[0].Sent {
		t.Fatalf("older = %+v", older)
	}
}

func testMailAndResets(t *testing.T, pool *pgxpool.Pool) {
	ctx := t.Context()
	m := db.NewMail(pool)
	if _, err := m.Get(ctx); !errors.Is(err, mail.ErrNotFound) {
		t.Fatalf("no mail settings: %v", err)
	}
	now := time.Now().UTC().Truncate(time.Millisecond)
	s := mail.Settings{Host: "poczta.firma.lan", Port: 587, Security: mail.StartTLS, Username: "adminaxis",
		PasswordSealed: []byte{1, 2}, FromAddress: "adminaxis@firma.lan", FromName: "AdminAxis",
		PanelURL: "https://panel.firma.lan", ConfiguredBy: "admin", ConfiguredAt: now}
	if err := m.Put(ctx, s); err != nil {
		t.Fatal(err)
	}
	s.Port, s.Security, s.Username, s.PasswordSealed = 25, mail.None, "", nil
	if err := m.Put(ctx, s); err != nil {
		t.Fatal(err)
	}
	got, err := m.Get(ctx)
	if err != nil || got.Port != 25 || got.Security != mail.None || got.Username != "" || len(got.PasswordSealed) != 0 ||
		got.PanelURL != s.PanelURL || !got.ConfiguredAt.Equal(now) {
		t.Fatalf("mail = %+v, %v", got, err)
	}

	r := db.NewPasswordResets(pool)
	link, err := r.Add(ctx, pwreset.Reset{Username: "Jan", Method: pwreset.Email, TokenHash: []byte("t1"),
		CreatedBy: "admin", CreatedAt: now, ExpiresAt: now.Add(time.Hour)})
	if err != nil || link.ID == 0 || link.CodeHash != nil || !link.UsedAt.IsZero() {
		t.Fatalf("Add link = %+v, %v", link, err)
	}
	code, err := r.Add(ctx, pwreset.Reset{Username: "jan", Method: pwreset.SMS, CodeHash: []byte("c1"),
		ClientAddr: "192.0.2.1", CreatedAt: now, ExpiresAt: now.Add(10 * time.Minute)})
	if err != nil || code.TokenHash != nil {
		t.Fatalf("Add code = %+v, %v", code, err)
	}
	if n, _ := r.Count(ctx, "JAN", pwreset.SMS, now.Add(-time.Minute)); n != 1 {
		t.Errorf("Count = %d", n)
	}
	if l, err := r.LatestSMS(ctx, "jan"); err != nil || l.ID != code.ID {
		t.Fatalf("LatestSMS = %+v, %v", l, err)
	}
	code.Attempts, code.TokenHash, code.VerifiedAt = 2, []byte("t2"), now
	if err := r.Save(ctx, code); err != nil {
		t.Fatal(err)
	}
	if g, err := r.ByToken(ctx, []byte("t2")); err != nil || g.Attempts != 2 || !g.VerifiedAt.Equal(now) {
		t.Fatalf("ByToken = %+v, %v", g, err)
	}
	if ok, err := r.Claim(ctx, link.ID, now); !ok || err != nil {
		t.Fatalf("Claim = %v, %v", ok, err)
	}
	if ok, _ := r.Claim(ctx, link.ID, now); ok {
		t.Error("second Claim succeeded")
	}
	if err := r.Release(ctx, link.ID); err != nil {
		t.Fatal(err)
	}
	if err := r.Revoke(ctx, "JAN", now); err != nil {
		t.Fatal(err)
	}
	for _, h := range []string{"t1", "t2"} {
		if g, _ := r.ByToken(ctx, []byte(h)); g.UsedAt.IsZero() {
			t.Errorf("%s not revoked", h)
		}
	}
	if _, err := r.LatestSMS(ctx, "jan"); !errors.Is(err, pwreset.ErrNotFound) {
		t.Errorf("LatestSMS after revoke: %v", err)
	}
	if _, err := r.ByToken(ctx, []byte("brak")); !errors.Is(err, pwreset.ErrNotFound) {
		t.Errorf("ByToken unknown: %v", err)
	}
}
