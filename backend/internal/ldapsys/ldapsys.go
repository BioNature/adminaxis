// Package ldapsys deploys and repairs the internal OpenLDAP in k3s, and holds
// the Control Plane's configuration for reaching it (/etc/adminaxis/ldap.json).
// These are local, root-only operations on the server: they must work when
// LDAP – and therefore every login – is down.
package ldapsys

import (
	"bytes"
	"context"
	"crypto/rand"
	"crypto/x509"
	_ "embed"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"
	"text/template"
	"time"

	"github.com/BioNature/adminaxis/backend/internal/directory"
	"github.com/BioNature/adminaxis/backend/internal/password"
	"github.com/BioNature/adminaxis/backend/internal/pki"

	"github.com/BioNature/adminaxis/backend/internal/fsutil"
	"github.com/BioNature/adminaxis/backend/internal/k3s"
)

const (
	DefaultConfigPath = "/etc/adminaxis/ldap.json"
	DefaultCADir      = "/var/lib/adminaxis/ca"
	DefaultBaseDN     = "dc=adminaxis,dc=internal"
	DefaultAdminGroup = "AASuper"
	ImageRepo         = "localhost/adminaxis-openldap"

	Namespace  = k3s.Namespace
	Name       = "openldap"
	ServerName = Name + "." + Namespace + ".svc"

	leafCert     = "openldap.crt"
	leafKey      = "openldap.key"
	leafValidity = 2 * 365 * 24 * time.Hour
	renewMargin  = 60 * 24 * time.Hour
)

// Config is what the Control Plane needs to use the internal OpenLDAP. It
// contains the service account password: the file is root-only (0600).
type Config struct {
	BaseDN              string `json:"base_dn"`
	ServiceDN           string `json:"service_dn"`
	ServicePassword     string `json:"service_password"`
	ServicePasswordHash string `json:"service_password_hash"`
	Addr                string `json:"addr"`
	ServerName          string `json:"server_name"`
	CACert              string `json:"ca_cert"`
	AdminUser           string `json:"admin_user"`
	AdminGroup          string `json:"admin_group"`
	Image               string `json:"image"`
}

// LoadConfig reads the configuration; os.ErrNotExist means OpenLDAP was not
// deployed on this machine.
func LoadConfig(path string) (Config, error) {
	var c Config
	b, err := os.ReadFile(path)
	if err != nil {
		return c, err
	}
	if err := json.Unmarshal(b, &c); err != nil {
		return c, fmt.Errorf("%s: %w", path, err)
	}
	return c, nil
}

// SaveConfig writes the configuration atomically, readable only by root.
func SaveConfig(path string, c Config) error {
	b, err := json.MarshalIndent(c, "", "  ")
	if err != nil {
		return err
	}
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return err
	}
	return fsutil.WriteFile(path, append(b, '\n'), 0o600)
}

// Directory returns a directory client for this configuration.
func (c Config) Directory() (*directory.LDAP, error) {
	pemBytes, err := os.ReadFile(c.CACert)
	if err != nil {
		return nil, fmt.Errorf("certyfikat CA dla LDAP: %w", err)
	}
	pool := x509.NewCertPool()
	if !pool.AppendCertsFromPEM(pemBytes) {
		return nil, fmt.Errorf("%s nie zawiera certyfikatu PEM", c.CACert)
	}
	if c.Addr == "" {
		return nil, errors.New("brak adresu OpenLDAP w konfiguracji – uruchom: sudo adminaxis ldap repair")
	}
	return directory.NewLDAP(directory.LDAPConfig{
		Addr: c.Addr, ServerName: c.ServerName, RootCAs: pool, BaseDN: c.BaseDN,
		ServiceDN: c.ServiceDN, ServicePassword: c.ServicePassword,
		AdminUser: c.AdminUser,
	}), nil
}

// Deployer runs kubectl and the k3s image tools. Out receives progress.
type Deployer struct {
	ConfigPath string
	CADir      string
	Out        io.Writer
	// StartWait is how long Check waits for an OpenLDAP that does not
	// answer yet (default 60 s).
	StartWait time.Duration
}

// Options for Deploy.
type Options struct {
	// Image is the image reference to run (ImageRepo:version).
	Image string
	// ImageArchive, if set, is imported into k3s first.
	ImageArchive string
	// BaseDN is used only on the first deployment.
	BaseDN string
	// AdminUser is account 0's username (first deployment only).
	AdminUser string
	// AdminPassword creates account 0 when it does not exist yet.
	AdminPassword string
	// Restart forces a restart of the OpenLDAP pod (repair).
	Restart bool
}

// Result of Deploy.
type Result struct {
	Config       Config
	AddrChanged  bool
	AdminCreated bool
	Created      []string
	// Recovered is true when a damaged configuration was rebuilt.
	Recovered bool
}

func (d *Deployer) logf(format string, a ...any) {
	if d.Out != nil {
		fmt.Fprintf(d.Out, format+"\n", a...)
	}
}

// Deploy creates or repairs everything: configuration, CA and certificate,
// Kubernetes objects, waits for OpenLDAP, then creates the base entries and
// account 0 if they are missing. Running it again is safe.
func (d *Deployer) Deploy(ctx context.Context, o Options) (Result, error) {
	var r Result
	if os.Geteuid() != 0 {
		return r, errors.New("potrzebne uprawnienia administratora – uruchom przez sudo")
	}
	cfg, err := LoadConfig(d.ConfigPath)
	var syntaxErr *json.SyntaxError
	switch {
	case err == nil, errors.Is(err, os.ErrNotExist):
	case errors.As(err, &syntaxErr) || strings.Contains(err.Error(), "unexpected end of JSON input"):
		// Damaged, e.g. empty after a power failure. Start from a fresh
		// configuration: a new service password is set in OpenLDAP below
		// (directory data is not touched).
		moved, merr := fsutil.MoveAside(d.ConfigPath)
		if merr != nil {
			return r, fmt.Errorf("uszkodzona konfiguracja %s (%v), nie mogę jej odsunąć: %w", d.ConfigPath, err, merr)
		}
		d.logf("Konfiguracja %s była uszkodzona – odtwarzam ją (stara kopia: %s).", d.ConfigPath, moved)
		cfg, r.Recovered = Config{}, true
	default:
		return r, err
	}
	oldAddr := cfg.Addr
	if cfg.BaseDN == "" {
		cfg.BaseDN = o.BaseDN
		if cfg.BaseDN == "" {
			cfg.BaseDN = DefaultBaseDN
		}
	}
	cfg.ServiceDN = "cn=adminaxis-control-plane," + cfg.BaseDN
	newServicePassword := false
	if cfg.ServicePassword == "" {
		cfg.ServicePassword = rand.Text() + rand.Text()
		cfg.ServicePasswordHash = ""
		newServicePassword = true // OpenLDAP reads it at start: restart below
	}
	if cfg.ServicePasswordHash == "" {
		h, err := password.Hash(cfg.ServicePassword)
		if err != nil {
			return r, err
		}
		cfg.ServicePasswordHash = directory.LDAPPasswordValue(h)
	}
	if cfg.AdminUser == "" {
		cfg.AdminUser = o.AdminUser
		if cfg.AdminUser == "" {
			cfg.AdminUser = "admin"
		}
	}
	if cfg.AdminGroup == "" {
		cfg.AdminGroup = DefaultAdminGroup
	}
	cfg.ServerName = ServerName
	if o.Image != "" {
		cfg.Image = o.Image
	}
	if cfg.Image == "" {
		return r, errors.New("nie podano obrazu OpenLDAP")
	}

	ca, err := pki.EnsureCA(d.CADir)
	if err != nil {
		return r, fmt.Errorf("wewnętrzne CA: %w", err)
	}
	cfg.CACert = filepath.Join(d.CADir, pki.CertFile)
	certPath, keyPath := filepath.Join(d.CADir, leafCert), filepath.Join(d.CADir, leafKey)
	certPEM, _ := os.ReadFile(certPath)
	keyPEM, _ := os.ReadFile(keyPath)
	renewed := false
	if ca.NeedsRenewal(certPEM, renewMargin) || len(keyPEM) == 0 {
		d.logf("Wystawiam certyfikat dla OpenLDAP (wewnętrzne CA)…")
		certPEM, keyPEM, err = ca.Issue([]string{ServerName, Name + "." + Namespace + ".svc.cluster.local", Name + "." + Namespace, Name}, leafValidity)
		if err != nil {
			return r, err
		}
		if err := fsutil.WriteFile(keyPath, keyPEM, 0o600); err != nil {
			return r, err
		}
		if err := fsutil.WriteFile(certPath, certPEM, 0o644); err != nil {
			return r, err
		}
		renewed = true
	}
	// Save before touching the cluster: the service password must never be
	// lost once it may be in use.
	if err := SaveConfig(d.ConfigPath, cfg); err != nil {
		return r, err
	}

	if o.ImageArchive != "" {
		d.logf("Importuję obraz OpenLDAP do k3s…")
		if err := k3s.ImportImage(ctx, o.ImageArchive); err != nil {
			return r, err
		}
	}

	manifest, err := Render(cfg, certPEM, keyPEM, ca.CertPEM)
	if err != nil {
		return r, err
	}
	d.logf("Wdrażam OpenLDAP w k3s (przestrzeń nazw %s)…", Namespace)
	created, err := k3s.Apply(ctx, manifest, Name)
	if err != nil {
		return r, err
	}
	// A StatefulSet created just now starts with the new settings anyway;
	// restarting it at once is refused by kubectl.
	if (renewed || o.Restart || newServicePassword) && !created {
		if err := k3s.RestartStatefulSet(ctx, Name); err != nil {
			return r, err
		}
	}
	d.logf("Czekam, aż OpenLDAP będzie gotowy…")
	if err := k3s.WaitReady(ctx, Name); err != nil {
		return r, fmt.Errorf("OpenLDAP nie wystartował: %w (sprawdź: sudo adminaxis ldap logs)", err)
	}
	if cfg.Addr, err = k3s.ServiceAddr(ctx, Name, "636"); err != nil {
		return r, err
	}
	if err := SaveConfig(d.ConfigPath, cfg); err != nil {
		return r, err
	}
	r.Config, r.AddrChanged = cfg, cfg.Addr != oldAddr

	dir, err := cfg.Directory()
	if err != nil {
		return r, err
	}
	var lastErr error
	for i := 0; i < 30; i++ { // the pod is ready; give slapd a moment for TLS
		if lastErr = dir.Ping(ctx); lastErr == nil {
			break
		}
		select {
		case <-ctx.Done():
			return r, ctx.Err()
		case <-time.After(time.Second):
		}
	}
	if lastErr != nil {
		return r, fmt.Errorf("nie mogę połączyć się z OpenLDAP: %w", lastErr)
	}
	adminHash := ""
	if o.AdminPassword != "" {
		if adminHash, err = password.Hash(o.AdminPassword); err != nil {
			return r, err
		}
	}
	b, err := dir.Bootstrap(ctx, adminHash)
	if err != nil {
		return r, err
	}
	r.AdminCreated, r.Created = b.AdminCreated, b.Created
	return r, nil
}

// Kubectl exposes kubectl for the status and logs commands.
func Kubectl(ctx context.Context, args ...string) (string, error) {
	return k3s.Kubectl(ctx, nil, args...)
}

//go:embed openldap.yaml.tmpl
var manifestTemplate string

// probeScript checks slapd from inside its pod over real LDAPS (CA and
// server name verified). An anonymous bind is refused with code 48, which
// is the expected answer; 255 means the TLS connection failed.
var probeScript = `LDAPTLS_CACERT=/etc/openldap/tls/ca.crt ldapwhoami -x -o nettimeout=3 -H ldaps://` + ServerName + `:1636 >/dev/null 2>&1; rc=$?; [ "$rc" -eq 48 ] || [ "$rc" -eq 0 ]`

// Render returns the Kubernetes objects for OpenLDAP.
func Render(cfg Config, certPEM, keyPEM, caPEM []byte) ([]byte, error) {
	t, err := template.New("openldap").Option("missingkey=error").Parse(manifestTemplate)
	if err != nil {
		return nil, err
	}
	b64 := func(b []byte) string { return base64.StdEncoding.EncodeToString(b) }
	var buf bytes.Buffer
	err = t.Execute(&buf, map[string]string{
		"Namespace":        Namespace,
		"Name":             Name,
		"Image":            cfg.Image,
		"BaseDN":           cfg.BaseDN,
		"ServiceHash":      b64([]byte(cfg.ServicePasswordHash)),
		"TLSCert":          b64(certPEM),
		"TLSKey":           b64(keyPEM),
		"CACert":           b64(caPEM),
		"BaseDNQuoted":     k3s.JSONString(cfg.BaseDN),
		"ServerNameQuoted": k3s.JSONString(ServerName),
		"ProbeQuoted":      k3s.JSONString(probeScript),
	})
	return buf.Bytes(), err
}

// State is what Check found on the server.
type State int

const (
	// NotDeployed: there is no internal OpenLDAP yet (no configuration).
	NotDeployed State = iota
	// Healthy: OpenLDAP exists, answers, runs the wanted image and its
	// certificate is not due for renewal: there is nothing to deploy.
	Healthy
	// Outdated: OpenLDAP works, but runs another image (an update) or its
	// certificate is due for renewal.
	Outdated
	// Broken: the configuration exists but is damaged, or OpenLDAP does
	// not answer. "ldap repair" is the way out.
	Broken
)

func (d *Deployer) startWait() time.Duration {
	if d.StartWait > 0 {
		return d.StartWait
	}
	return 60 * time.Second
}

// Check tells whether the internal OpenLDAP exists and works with the given
// image. It changes nothing.
func (d *Deployer) Check(ctx context.Context, image string) (State, Config, error) {
	cfg, err := LoadConfig(d.ConfigPath)
	if errors.Is(err, os.ErrNotExist) {
		return NotDeployed, cfg, nil
	}
	if err != nil {
		return Broken, cfg, fmt.Errorf("uszkodzona konfiguracja %s: %w", d.ConfigPath, err)
	}
	dir, err := cfg.Directory()
	if err != nil {
		return Broken, cfg, err
	}
	// Right after a reboot k3s may still be starting OpenLDAP: give it time
	// before calling it broken.
	deadline := time.Now().Add(d.startWait())
	for {
		if err = dir.Ping(ctx); err == nil || time.Now().After(deadline) {
			break
		}
		select {
		case <-ctx.Done():
			return Broken, cfg, ctx.Err()
		case <-time.After(3 * time.Second):
		}
	}
	if err != nil {
		return Broken, cfg, err
	}
	if image != "" && cfg.Image != image {
		return Outdated, cfg, nil
	}
	certPEM, _ := os.ReadFile(filepath.Join(d.CADir, leafCert))
	if k3s.CertExpiresWithin(certPEM, renewMargin) {
		return Outdated, cfg, nil
	}
	return Healthy, cfg, nil
}
