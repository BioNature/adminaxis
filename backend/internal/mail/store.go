// Package mail is AdminAxis's outgoing mail: the company's SMTP server,
// set up by account 0, through which links to set a new password are sent.
package mail

import (
	"context"
	"errors"
	"sync"
	"time"
)

// Security is how the connection to the SMTP server is encrypted.
type Security string

const (
	StartTLS Security = "starttls"
	TLS      Security = "tls"
	None     Security = "none"
)

// Settings of the SMTP server. The password is sealed with the server key.
type Settings struct {
	Host           string
	Port           int
	Security       Security
	Username       string
	PasswordSealed []byte
	FromAddress    string
	FromName       string
	PanelURL       string
	ConfiguredBy   string
	ConfiguredAt   time.Time
}

// ErrNotFound: no settings saved yet.
var ErrNotFound = errors.New("mail: not configured")

// Store keeps the settings.
type Store interface {
	Get(ctx context.Context) (Settings, error)
	Put(ctx context.Context, s Settings) error
}

// Memory is a Store in memory (development and tests).
type Memory struct {
	mu  sync.Mutex
	set *Settings
}

func (m *Memory) Get(context.Context) (Settings, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.set == nil {
		return Settings{}, ErrNotFound
	}
	return *m.set, nil
}

func (m *Memory) Put(_ context.Context, s Settings) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.set = &s
	return nil
}
