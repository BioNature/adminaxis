// Package sms is the SMS module: messages sent through a gateway by a Python
// script that follows the AdminAxis SMS script standard (sms/README.md).
// Account 0 initializes it (script, address, optional login and password, a
// test message with a code); people with sms.send send, with sms.history
// read the history.
package sms

import (
	"context"
	"errors"
	"slices"
	"sync"
	"time"
)

// Slot names a stored setup: the one in use and the one waiting for its
// confirmation code.
type Slot string

const (
	Active  Slot = "active"
	Pending Slot = "pending"
)

// ErrNotFound means there is no setup in the slot.
var ErrNotFound = errors.New("sms: no such setup")

// Setup is a gateway configuration: the script and its parameters.
type Setup struct {
	ScriptName string
	Script     []byte
	Address    string
	Login      string
	// PasswordSealed is the gateway password encrypted with the server key
	// (package secretbox); empty when there is no password.
	PasswordSealed []byte
	ConfiguredBy   string
	ConfiguredAt   time.Time
	// ActivatedAt: when the code was confirmed (Active only).
	ActivatedAt time.Time

	// Pending only: where the test message went, the hash of its code,
	// until when it is valid and how many wrong codes were typed.
	TestPhone string
	CodeHash  []byte
	ExpiresAt time.Time
	Attempts  int
}

// Delivery is the result for one number.
type Delivery struct {
	Phone       string `json:"phone"`
	Username    string `json:"username,omitempty"`
	DisplayName string `json:"display_name,omitempty"`
	Sent        bool   `json:"sent"`
	Error       string `json:"error,omitempty"`
}

// Message is one sent message in the history.
type Message struct {
	ID         int64
	SentAt     time.Time
	Sender     string
	Text       string
	Deliveries []Delivery
}

// Store keeps the setups and the history.
type Store interface {
	GetSetup(ctx context.Context, slot Slot) (Setup, error)
	PutSetup(ctx context.Context, slot Slot, s Setup) error
	DeleteSetup(ctx context.Context, slot Slot) error
	// Activate makes the pending setup the active one (replacing it),
	// with ActivatedAt = at, and clears the test fields.
	Activate(ctx context.Context, at time.Time) (Setup, error)
	AddMessage(ctx context.Context, m Message) (Message, error)
	// ListMessages returns up to limit messages with ID < beforeID (all
	// when beforeID is 0), newest first.
	ListMessages(ctx context.Context, beforeID int64, limit int) ([]Message, error)
}

// Memory is a Store kept in memory (development and tests).
type Memory struct {
	mu     sync.Mutex
	setups map[Slot]Setup
	msgs   []Message
}

var _ Store = (*Memory)(nil)

func (m *Memory) GetSetup(_ context.Context, slot Slot) (Setup, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	s, ok := m.setups[slot]
	if !ok {
		return Setup{}, ErrNotFound
	}
	return s, nil
}

func (m *Memory) PutSetup(_ context.Context, slot Slot, s Setup) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.setups == nil {
		m.setups = map[Slot]Setup{}
	}
	m.setups[slot] = s
	return nil
}

func (m *Memory) DeleteSetup(_ context.Context, slot Slot) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	delete(m.setups, slot)
	return nil
}

func (m *Memory) Activate(_ context.Context, at time.Time) (Setup, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	s, ok := m.setups[Pending]
	if !ok {
		return Setup{}, ErrNotFound
	}
	s.ActivatedAt = at
	s.TestPhone, s.CodeHash, s.ExpiresAt, s.Attempts = "", nil, time.Time{}, 0
	m.setups[Active] = s
	delete(m.setups, Pending)
	return s, nil
}

func (m *Memory) AddMessage(_ context.Context, msg Message) (Message, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	msg.ID = int64(len(m.msgs) + 1)
	if msg.SentAt.IsZero() {
		msg.SentAt = time.Now()
	}
	msg.Deliveries = slices.Clone(msg.Deliveries)
	m.msgs = append(m.msgs, msg)
	return msg, nil
}

func (m *Memory) ListMessages(_ context.Context, beforeID int64, limit int) ([]Message, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	var out []Message
	for _, msg := range slices.Backward(m.msgs) {
		if beforeID > 0 && msg.ID >= beforeID {
			continue
		}
		out = append(out, msg)
		if len(out) == limit {
			break
		}
	}
	return out, nil
}
