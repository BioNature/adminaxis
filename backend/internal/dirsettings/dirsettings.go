// Package dirsettings stores which user directory mode was chosen. Until a
// mode is chosen AdminAxis is "not configured": only account 0 can log in
// (docs/architektura/plan-backendu.md, section 7).
package dirsettings

import (
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"sync"
	"time"

	"github.com/BioNature/adminaxis/backend/internal/fsutil"
	"github.com/BioNature/adminaxis/backend/internal/loginpattern"
)

// Mode is the source of user accounts.
type Mode string

const (
	Unconfigured    Mode = ""
	Internal        Mode = "internal"         // mode 1
	ActiveDirectory Mode = "active-directory" // mode 2
	ExternalLDAP    Mode = "external-ldap"    // mode 3
)

// ErrAlreadyConfigured is returned when a mode was chosen before. Changing
// it is a migration, not a setting.
var ErrAlreadyConfigured = errors.New("dirsettings: user directory already configured")

// Settings is the stored state.
type Settings struct {
	Mode         Mode      `json:"mode"`
	ConfiguredAt time.Time `json:"configured_at,omitzero"`
	// AD is the Active Directory connection (mode 2).
	AD *ADConfig `json:"active_directory,omitempty"`
	// LoginPattern is how logins of new accounts are made; nil – the
	// default (loginpattern.Default).
	LoginPattern *loginpattern.Pattern `json:"login_pattern,omitempty"`
	// EmailPattern makes e-mail addresses of new accounts; nil – they are
	// typed in.
	EmailPattern *EmailPattern `json:"email_pattern,omitempty"`
}

// EmailLoginAtDomain is the scheme login@domain.
const EmailLoginAtDomain = "login@domain"

// EmailPattern is how an e-mail address of a new account is made.
type EmailPattern struct {
	Scheme string `json:"scheme"`
	Domain string `json:"domain"`
}

var domainRE = regexp.MustCompile(`^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$`)

// ErrBadEmailDomain is returned for a domain that is not a DNS name.
var ErrBadEmailDomain = errors.New("dirsettings: e-mail domain is not a valid domain name")

// Email is the address made for login, or "" when addresses are not made.
func (s Settings) Email(login string) string {
	if s.EmailPattern == nil || s.EmailPattern.Scheme != EmailLoginAtDomain || s.EmailPattern.Domain == "" {
		return ""
	}
	return login + "@" + s.EmailPattern.Domain
}

// ADDomain is the Active Directory domain from the start branch, e.g.
// "firma.lan" for OU=Biuro,DC=firma,DC=lan ("" without an AD connection).
func (s Settings) ADDomain() string {
	if s.AD == nil {
		return ""
	}
	var parts []string
	for _, p := range strings.Split(s.AD.BaseDN, ",") {
		p = strings.TrimSpace(p)
		if len(p) > 3 && strings.EqualFold(p[:3], "DC=") {
			parts = append(parts, strings.ToLower(p[3:]))
		}
	}
	return strings.Join(parts, ".")
}

// Pattern returns the login pattern in force.
func (s Settings) Pattern() loginpattern.Pattern {
	if s.LoginPattern == nil {
		return loginpattern.Default()
	}
	return *s.LoginPattern
}

// ADConfig is how AdminAxis reaches Active Directory. The file holding it
// is readable by root only: it contains the service account's password.
type ADConfig struct {
	// Addr is host:port of the LDAPS (or, with Plain, LDAP) endpoint.
	Addr string `json:"addr"`
	// Plain is plain LDAP without encryption, chosen explicitly for a
	// controller without a certificate: passwords cross the network as
	// clear text and AD refuses to set passwords over it.
	Plain bool `json:"plain_ldap,omitempty"`
	// ServerName is the name in the controller's certificate.
	ServerName string `json:"server_name"`
	// BaseDN is the start branch: nothing above it is visible.
	BaseDN string `json:"base_dn"`
	// BindUser is the service account (UPN or DN).
	BindUser     string `json:"bind_user"`
	BindPassword string `json:"bind_password"`
	// CACert is the PEM of the CA(s) trusted for this connection, in
	// addition to the system's trusted CAs.
	CACert string `json:"ca_cert,omitempty"`
}

// Store keeps the settings in a JSON file (root-only on a server).
type Store struct {
	path string
	mu   sync.RWMutex
	cur  Settings
}

// Open loads the settings from path; a missing file means not configured.
func Open(path string) (*Store, error) {
	s := &Store{path: path}
	b, err := os.ReadFile(path)
	if errors.Is(err, os.ErrNotExist) {
		return s, nil
	}
	if err != nil {
		return nil, err
	}
	if err := json.Unmarshal(b, &s.cur); err != nil {
		return nil, fmt.Errorf("%s: %w", path, err)
	}
	switch s.cur.Mode {
	case Unconfigured, Internal, ActiveDirectory, ExternalLDAP:
	default:
		return nil, fmt.Errorf("%s: unknown mode %q", path, s.cur.Mode)
	}
	return s, nil
}

// Get returns the current settings.
func (s *Store) Get() Settings {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.cur
}

// Configured reports whether a mode was chosen.
func (s *Store) Configured() bool { return s.Get().Mode != Unconfigured }

// External reports whether people come from an external directory
// (modes 2 and 3).
func (m Mode) External() bool { return m == ActiveDirectory || m == ExternalLDAP }

// MaxUsername is the longest login the directory of mode accepts.
func (m Mode) MaxUsername() int {
	if m == ActiveDirectory {
		return 20 // sAMAccountName
	}
	return 32
}

// Allows reports whether Configure would accept the mode: ErrAlreadyConfigured
// when another mode was chosen before.
func (s *Store) Allows(next Mode) error { return allows(s.Get().Mode, next) }

func allows(cur, next Mode) error {
	if cur != Unconfigured && !(cur.External() && next == cur) {
		return ErrAlreadyConfigured
	}
	return nil
}

// Configure chooses the mode and saves it durably. The mode is chosen once
// (changing it is a migration); afterwards only the connection settings of
// an external directory may change, e.g. a new service account password.
func (s *Store) Configure(next Settings, now time.Time) (Settings, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if err := allows(s.cur.Mode, next.Mode); err != nil {
		return s.cur, err
	}
	next.ConfiguredAt = now.UTC()
	if s.cur.Mode != Unconfigured {
		next.ConfiguredAt = s.cur.ConfiguredAt
	}
	if next.LoginPattern == nil {
		next.LoginPattern = s.cur.LoginPattern // set separately (SetLoginPattern)
	}
	if next.EmailPattern == nil {
		next.EmailPattern = s.cur.EmailPattern // set separately (SetEmailPattern)
	}
	return s.save(next)
}

// SetLoginPattern saves the login pattern; the rest stays.
func (s *Store) SetLoginPattern(p loginpattern.Pattern) (Settings, error) {
	if err := p.Validate(); err != nil {
		return s.Get(), err
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	next := s.cur
	next.LoginPattern = &p
	return s.save(next)
}

// SetEmailPattern saves how e-mail addresses are made; nil turns it off.
// An empty domain means the Active Directory domain.
func (s *Store) SetEmailPattern(p *EmailPattern) (Settings, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	next := s.cur
	if p != nil {
		q := *p
		q.Domain = strings.ToLower(strings.TrimSpace(strings.TrimPrefix(strings.TrimSpace(q.Domain), "@")))
		if q.Domain == "" {
			q.Domain = s.cur.ADDomain()
		}
		if !domainRE.MatchString(q.Domain) {
			return s.cur, ErrBadEmailDomain
		}
		p = &q
	}
	next.EmailPattern = p
	return s.save(next)
}

// save writes next durably and makes it current; s.mu is held.
func (s *Store) save(next Settings) (Settings, error) {
	b, err := json.MarshalIndent(next, "", "  ")
	if err != nil {
		return s.cur, err
	}
	if err := os.MkdirAll(filepath.Dir(s.path), 0o755); err != nil {
		return s.cur, err
	}
	if err := fsutil.WriteFile(s.path, append(b, '\n'), 0o600); err != nil {
		return s.cur, err
	}
	s.cur = next
	return next, nil
}
