package main

import (
	"context"
	"crypto/rand"
	"crypto/tls"
	"errors"
	"fmt"
	"log/slog"
	"os"
	"path/filepath"
	"time"

	"github.com/spf13/cobra"

	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/auth"
	"github.com/BioNature/adminaxis/backend/internal/casvc"
	"github.com/BioNature/adminaxis/backend/internal/changereq"
	"github.com/BioNature/adminaxis/backend/internal/db"
	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/dirsettings"
	"github.com/BioNature/adminaxis/backend/internal/ldapsys"
	"github.com/BioNature/adminaxis/backend/internal/mail"
	"github.com/BioNature/adminaxis/backend/internal/password"
	"github.com/BioNature/adminaxis/backend/internal/pgsys"
	"github.com/BioNature/adminaxis/backend/internal/pwreset"
	"github.com/BioNature/adminaxis/backend/internal/rbac"
	"github.com/BioNature/adminaxis/backend/internal/secretbox"
	"github.com/BioNature/adminaxis/backend/internal/server"
	"github.com/BioNature/adminaxis/backend/internal/sms"
	"github.com/BioNature/adminaxis/backend/internal/stepca"
	"github.com/BioNature/adminaxis/backend/internal/sysstatus"
	"github.com/BioNature/adminaxis/backend/internal/tlscert"
)

// envAdminPassword sets the password of account 0. When empty, a random
// password is generated and printed once at startup.
const envAdminPassword = "ADMINAXIS_ADMIN_PASSWORD"

func newServeCmd() *cobra.Command {
	var (
		addr       string
		certFile   string
		keyFile    string
		devCertDir string
		adminUser  string
		sessionTTL time.Duration
		debug      bool
		ldapConfig string
		dirConfig  string
		dbConfig   string
		secretKey  string
		caState    string
	)
	cmd := &cobra.Command{
		Use:   "serve",
		Short: "Uruchamia Control Plane (serwer API)",
		Long: `Uruchamia serwer API AdminAxis (Connect RPC przez HTTPS).

Bez --tls-cert/--tls-key używany jest certyfikat deweloperski z katalogu
--dev-cert-dir (tworzony przy pierwszym uruchomieniu).

Użytkownicy są w wewnętrznym OpenLDAP w k3s, jeśli istnieje jego
konfiguracja (--ldap-config, tworzy ją "adminaxis ldap deploy"). Sesje są w
bazie PostgreSQL, jeśli istnieje jej konfiguracja (--db-config, tworzy ją
"adminaxis db deploy"); przy starcie schemat bazy jest aktualizowany.

Bez niej (praca deweloperska) użytkownicy są trzymani w pamięci i znikają po
restarcie; konto 0 dostaje wtedy hasło ze zmiennej ` + envAdminPassword + `,
a jeśli jej nie ma, hasło jest losowane i wypisywane raz.`,
		Args: noArgs,
		RunE: func(cmd *cobra.Command, _ []string) error {
			level := slog.LevelInfo
			if debug {
				level = slog.LevelDebug
			}
			log := slog.New(slog.NewTextHandler(os.Stderr, &slog.HandlerOptions{Level: level}))

			// Secrets (the SMS gateway password, the CA's keys) are
			// encrypted with a key kept beside the other configuration.
			box, err := secretbox.LoadOrCreate(secretKey)
			if err != nil {
				return err
			}
			caStore, err := stepca.OpenStore(caState)
			if err != nil {
				return fmt.Errorf("urząd certyfikacji: %w", err)
			}
			ca := stepca.New(caStore, box, stepca.ImageRepo+":"+version)
			getCert, panel, err := certificates(cmd.Context(), certFile, keyFile, devCertDir, ca, log)
			if err != nil {
				return err
			}
			dir, admin, err := openDirectory(ldapConfig, adminUser, log)
			if err != nil {
				return err
			}
			settings, err := dirsettings.Open(dirConfig)
			if err != nil {
				return fmt.Errorf("ustawienia bazy użytkowników: %w", err)
			}
			if !settings.Configured() {
				log.Warn("user directory not configured yet: only account 0 can log in", "settings", dirConfig)
			}
			stores, closeDB, err := openDatabase(cmd.Context(), dbConfig, sessionTTL, log)
			if err != nil {
				return err
			}
			defer closeDB()
			handler := server.NewHandler(server.Config{Directory: dir, Settings: settings, SessionTTL: sessionTTL, AdminUser: admin,
				Sessions: stores.sessions, Roles: stores.roles, AccountStates: stores.states, Audit: stores.audit, ChangeRequests: stores.requests,
				SMS: stores.sms, Mail: stores.mail, PasswordResets: stores.resets, Secrets: box, CA: ca, PanelCert: panel,
				Services: &sysstatus.Paths{LDAP: ldapConfig, DB: dbConfig}, Logger: log})
			return server.Serve(cmd.Context(), addr, handler, getCert, log)
		},
	}
	f := cmd.Flags()
	f.StringVar(&addr, "addr", ":8443", "adres nasłuchu")
	f.StringVar(&certFile, "tls-cert", "", "plik certyfikatu TLS (PEM)")
	f.StringVar(&keyFile, "tls-key", "", "plik klucza TLS (PEM)")
	f.StringVar(&devCertDir, "dev-cert-dir", defaultDevCertDir(), "katalog certyfikatu deweloperskiego")
	f.StringVar(&adminUser, "admin-user", "admin", "login konta 0 (tylko katalog w pamięci)")
	f.StringVar(&ldapConfig, "ldap-config", ldapsys.DefaultConfigPath, "konfiguracja wewnętrznego OpenLDAP")
	f.StringVar(&dirConfig, "directory-settings", defaultDirectorySettings(), "wybrany tryb bazy użytkowników")
	f.StringVar(&dbConfig, "db-config", pgsys.DefaultConfigPath, "konfiguracja bazy danych PostgreSQL")
	f.StringVar(&secretKey, "secret-key", defaultSecretKey(), "klucz szyfrowania sekretów zapisanych w bazie (tworzony, gdy go nie ma)")
	f.StringVar(&caState, "ca-state", defaultCAState(), "stan urzędu certyfikacji (step-ca)")
	f.DurationVar(&sessionTTL, "session-ttl", 12*time.Hour, "czas ważności sesji")
	f.BoolVar(&debug, "debug", false, "loguj każde wywołanie API")
	return cmd
}

// defaultDirectorySettings is /etc/adminaxis/directory.json on a server
// (root) and the user's config directory during development.
func defaultDirectorySettings() string {
	if os.Geteuid() == 0 {
		return "/etc/adminaxis/directory.json"
	}
	dir, err := os.UserConfigDir()
	if err != nil {
		return "directory.json"
	}
	return filepath.Join(dir, "adminaxis", "directory.json")
}

// defaultSecretKey is /etc/adminaxis/secret.key on a server (root) and the
// user's config directory during development.
func defaultSecretKey() string {
	if os.Geteuid() == 0 {
		return "/etc/adminaxis/secret.key"
	}
	dir, err := os.UserConfigDir()
	if err != nil {
		return "secret.key"
	}
	return filepath.Join(dir, "adminaxis", "secret.key")
}

// systemDevCertDir is where the certificate lives when the Control Plane runs
// as a system service (root), as set up by scripts/install.sh.
const systemDevCertDir = "/var/lib/adminaxis/tls"

func defaultDevCertDir() string {
	if os.Geteuid() == 0 {
		return systemDevCertDir
	}
	dir, err := os.UserConfigDir()
	if err != nil {
		return "dev-tls"
	}
	return filepath.Join(dir, "adminaxis", "dev-tls")
}

// certificates returns the server's certificate source: the given files,
// or the managed certificate in devCertDir – self-signed until the company
// CA is active, then from step-ca, renewed in the background.
func certificates(ctx context.Context, certFile, keyFile, devCertDir string, ca *stepca.Authority, log *slog.Logger) (func(*tls.ClientHelloInfo) (*tls.Certificate, error), casvc.PanelCert, error) {
	if certFile != "" || keyFile != "" {
		if certFile == "" || keyFile == "" {
			return nil, nil, fmt.Errorf("podaj razem --tls-cert i --tls-key")
		}
		cert, err := tls.LoadX509KeyPair(certFile, keyFile)
		if err != nil {
			return nil, nil, err
		}
		return func(*tls.ClientHelloInfo) (*tls.Certificate, error) { return &cert, nil }, nil, nil
	}
	m, err := tlscert.New(devCertDir, ca, log)
	if err != nil {
		return nil, nil, fmt.Errorf("certyfikat serwera: %w", err)
	}
	if ca.State().Status == stepca.Active {
		log.Info("company certificate authority active: the HTTPS certificate comes from step-ca", "dir", devCertDir)
	} else {
		log.Warn("using the self-signed TLS certificate (no company certificate authority yet)", "dir", devCertDir)
	}
	go m.Run(ctx)
	return m.GetCertificate, m, nil
}

// defaultCAState is /etc/adminaxis/certificate-authority.json on a server
// (root) and the user's config directory during development.
func defaultCAState() string {
	if os.Geteuid() == 0 {
		return stepca.DefaultStatePath
	}
	dir, err := os.UserConfigDir()
	if err != nil {
		return "certificate-authority.json"
	}
	return filepath.Join(dir, "adminaxis", "certificate-authority.json")
}

// openDirectory uses the internal OpenLDAP when it has been deployed on this
// machine, and the in-memory directory otherwise (development).
func openDirectory(ldapConfig, adminUser string, log *slog.Logger) (directory.Directory, string, error) {
	cfg, err := ldapsys.LoadConfig(ldapConfig)
	if errors.Is(err, os.ErrNotExist) {
		log.Warn("no OpenLDAP configuration, using the in-memory directory (development only)", "path", ldapConfig)
		d, err := seedDirectory(adminUser, log)
		return d, adminUser, err
	}
	if err != nil {
		return nil, "", fmt.Errorf("%w – napraw poleceniem: sudo adminaxis ldap repair", err)
	}
	dir, err := cfg.Directory()
	if err != nil {
		return nil, "", err
	}
	// Do not refuse to start when LDAP is down: the API answers
	// "unavailable" and the server can be repaired with "adminaxis ldap repair".
	if err := dir.Ping(context.Background()); err != nil {
		log.Error("OpenLDAP is not reachable yet", "addr", cfg.Addr, "err", err)
		return dir, cfg.AdminUser, nil
	}
	log.Info("using internal OpenLDAP (account 0; in mode 1 all accounts)", "addr", cfg.Addr, "base", cfg.BaseDN)
	// Installations from v0.4.x have the AASuper group; its members become
	// AAAdmin. ("ldap deploy" does the same; this covers every start.)
	if done, err := dir.MigrateLegacyRoles(context.Background()); err != nil {
		log.Error("could not migrate AASuper to AAAdmin", "err", err)
	} else if len(done) > 0 {
		log.Info("directory migrated", "changes", done)
	}
	return dir, cfg.AdminUser, nil
}

func seedDirectory(adminUser string, log *slog.Logger) (*directory.Memory, error) {
	pw := os.Getenv(envAdminPassword)
	generated := pw == ""
	if generated {
		pw = rand.Text() // 26 random base32 characters, 130 bits
	}
	hash, err := password.Hash(pw)
	if err != nil {
		return nil, err
	}
	account0 := directory.User{
		Username:     adminUser,
		DisplayName:  "Konto 0 (administrator)",
		PasswordHash: hash,
		AccountZero:  true,
		CreatedAt:    time.Now().UTC(),
	}
	if generated {
		// For interactive development runs only. scripts/install.sh always
		// sets the variable, so under systemd this never reaches the journal.
		fmt.Fprintf(os.Stderr, "\n  Konto 0: login %q, hasło: %s\n  (ustaw %s, żeby podać własne)\n\n", adminUser, pw, envAdminPassword)
	}
	log.Info("in-memory directory ready", "account0", adminUser)
	return directory.NewMemory(account0), nil
}

// openDatabase uses PostgreSQL for sessions and roles when it has been
// deployed on this machine and brings its schema up to date; otherwise both
// are kept in memory (development). After a reboot the database may start later than this
// service, so it is waited for; if it stays down the service exits and
// systemd starts it again.
// dbStores are the PostgreSQL stores; nil fields mean "in memory".
type dbStores struct {
	sessions auth.SessionStore
	roles    rbac.Store
	states   directory.StateStore
	audit    audit.Log
	requests changereq.Store
	sms      sms.Store
	mail     mail.Store
	resets   pwreset.Store
}

func openDatabase(ctx context.Context, dbConfig string, ttl time.Duration, log *slog.Logger) (dbStores, func(), error) {
	cfg, err := pgsys.LoadConfig(dbConfig)
	if errors.Is(err, os.ErrNotExist) {
		log.Warn("no database configuration, sessions and roles are kept in memory (development only)", "path", dbConfig)
		return dbStores{}, func() {}, nil
	}
	if err != nil {
		return dbStores{}, nil, fmt.Errorf("%w – napraw poleceniem: sudo adminaxis db repair", err)
	}
	pool, err := cfg.Open(ctx)
	if err != nil {
		return dbStores{}, nil, err
	}
	deadline := time.Now().Add(2 * time.Minute)
	for {
		applied, err := db.Migrate(ctx, pool)
		if err == nil {
			if len(applied) > 0 {
				log.Info("database schema updated", "migrations", applied)
			}
			break
		}
		if errors.Is(err, db.ErrNewerSchema) || time.Now().After(deadline) {
			pool.Close()
			return dbStores{}, nil, fmt.Errorf("baza danych: %w (sprawdź: sudo adminaxis db status)", err)
		}
		log.Warn("database not reachable yet, retrying", "addr", cfg.Addr, "err", err)
		select {
		case <-ctx.Done():
			pool.Close()
			return dbStores{}, nil, ctx.Err()
		case <-time.After(3 * time.Second):
		}
	}
	log.Info("using PostgreSQL", "addr", cfg.Addr, "schema", db.LatestVersion())
	return dbStores{sessions: db.NewSessions(pool, ttl), roles: db.NewRoles(pool),
		states: db.NewAccountStates(pool), audit: db.NewAudit(pool), requests: db.NewChangeRequests(pool),
		sms: db.NewSMS(pool), mail: db.NewMail(pool), resets: db.NewPasswordResets(pool)}, pool.Close, nil
}
