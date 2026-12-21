package stepca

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

// DefaultStatePath is where a server keeps the CA (root only).
const DefaultStatePath = "/etc/adminaxis/certificate-authority.json"

// Status of the CA.
type Status string

const (
	NotInitialized Status = ""
	Pending        Status = "pending" // waiting for the root key backup to be confirmed
	Active         Status = "active"
)

// State is what the server keeps. The root key is not here: only its
// certificate. Secrets are sealed with the server key (secretbox).
type State struct {
	Status              Status `json:"status"`
	Domain              string `json:"domain"`
	RootCertPEM         string `json:"root_cert"`
	IntermediateCertPEM string `json:"intermediate_cert"`
	// IntermediateKeyPEM is encrypted with the intermediate password.
	IntermediateKeyPEM string `json:"intermediate_key"`
	// Sealed with the server key.
	IntermediatePasswordSealed []byte    `json:"intermediate_password_sealed"`
	ProvisionerKeySealed       []byte    `json:"provisioner_key_sealed"`
	InitializedBy              string    `json:"initialized_by"`
	InitializedAt              time.Time `json:"initialized_at"`
	ActivatedAt                time.Time `json:"activated_at,omitzero"`
}

// Store keeps the State in a JSON file, readable by its owner only.
type Store struct {
	path string
	mu   sync.RWMutex
	cur  State
}

// OpenStore loads the state from path; a missing file means no CA.
func OpenStore(path string) (*Store, error) {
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
	switch s.cur.Status {
	case NotInitialized, Pending, Active:
	default:
		return nil, fmt.Errorf("%s: unknown status %q", path, s.cur.Status)
	}
	return s, nil
}

// Get returns the current state.
func (s *Store) Get() State {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.cur
}

// Update changes the state with fn and saves it durably; fn's error stops
// the change.
func (s *Store) Update(fn func(*State) error) (State, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	next := s.cur
	if err := fn(&next); err != nil {
		return s.cur, err
	}
	if s.path == "" { // in memory
		s.cur = next
		return next, nil
	}
	b, err := json.MarshalIndent(next, "", "  ")
	if err != nil {
		return s.cur, err
	}
	if err := os.MkdirAll(filepath.Dir(s.path), 0o700); err != nil {
		return s.cur, err
	}
	if err := fsutil.WriteFile(s.path, b, 0o600); err != nil {
		return s.cur, err
	}
	s.cur = next
	return next, nil
}
