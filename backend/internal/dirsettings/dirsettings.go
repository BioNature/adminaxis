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
	"sync"
	"time"

	"github.com/BioNature/adminaxis/backend/internal/fsutil"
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

// Configure chooses the mode once and saves it durably.
func (s *Store) Configure(m Mode, now time.Time) (Settings, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.cur.Mode != Unconfigured {
		return s.cur, ErrAlreadyConfigured
	}
	next := Settings{Mode: m, ConfiguredAt: now.UTC()}
	b, err := json.MarshalIndent(next, "", "  ")
	if err != nil {
		return s.cur, err
	}
	if err := os.MkdirAll(filepath.Dir(s.path), 0o700); err != nil {
		return s.cur, err
	}
	if err := fsutil.WriteFile(s.path, append(b, '\n'), 0o600); err != nil {
		return s.cur, err
	}
	s.cur = next
	return next, nil
}
