// Package pwreset lets people set a new password themselves: by a link an
// administrator e-mails them, or by a code sent by SMS from the login
// screen (docs/architektura/plan-backendu.md, "Reset hasła przez osobę").
package pwreset

import (
	"bytes"
	"context"
	"errors"
	"slices"
	"strings"
	"sync"
	"time"
)

// Method is how the person proves who they are.
type Method string

const (
	Email Method = "email"
	SMS   Method = "sms"
)

// Reset is one link or one SMS code. Tokens and codes are kept as hashes.
type Reset struct {
	ID       int64
	Username string
	Method   Method
	// TokenHash: the reset token; for SMS set once the code is right.
	TokenHash []byte
	CodeHash  []byte
	Attempts  int
	// CreatedBy: the administrator who sent a link; empty for SMS.
	CreatedBy  string
	ClientAddr string
	CreatedAt  time.Time
	ExpiresAt  time.Time
	VerifiedAt time.Time
	UsedAt     time.Time
}

// ErrNotFound: no such reset.
var ErrNotFound = errors.New("pwreset: not found")

// Store keeps resets.
type Store interface {
	Add(ctx context.Context, r Reset) (Reset, error)
	ByToken(ctx context.Context, tokenHash []byte) (Reset, error)
	// LatestSMS is the newest unused SMS reset of the user.
	LatestSMS(ctx context.Context, username string) (Reset, error)
	// Count counts the user's resets of a method created since then.
	Count(ctx context.Context, username string, m Method, since time.Time) (int, error)
	// Save writes the token, attempts, verification and expiry.
	Save(ctx context.Context, r Reset) error
	// Claim marks a reset used, if it was not; false when it was.
	Claim(ctx context.Context, id int64, at time.Time) (bool, error)
	// Release undoes Claim (the password was not accepted).
	Release(ctx context.Context, id int64) error
	// Revoke marks all the user's unused resets used.
	Revoke(ctx context.Context, username string, at time.Time) error
}

// Memory is a Store in memory (development and tests).
type Memory struct {
	mu   sync.Mutex
	next int64
	all  []Reset
}

func same(a, b string) bool { return strings.EqualFold(a, b) }

func (m *Memory) Add(_ context.Context, r Reset) (Reset, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.next++
	r.ID = m.next
	m.all = append(m.all, r)
	return r, nil
}

func (m *Memory) ByToken(_ context.Context, h []byte) (Reset, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	for _, r := range m.all {
		if len(r.TokenHash) > 0 && bytes.Equal(r.TokenHash, h) {
			return r, nil
		}
	}
	return Reset{}, ErrNotFound
}

func (m *Memory) LatestSMS(_ context.Context, username string) (Reset, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	for _, r := range slices.Backward(m.all) {
		if r.Method == SMS && same(r.Username, username) && r.UsedAt.IsZero() {
			return r, nil
		}
	}
	return Reset{}, ErrNotFound
}

func (m *Memory) Count(_ context.Context, username string, method Method, since time.Time) (int, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	n := 0
	for _, r := range m.all {
		if r.Method == method && same(r.Username, username) && !r.CreatedAt.Before(since) {
			n++
		}
	}
	return n, nil
}

func (m *Memory) find(id int64) int {
	return slices.IndexFunc(m.all, func(r Reset) bool { return r.ID == id })
}

func (m *Memory) Save(_ context.Context, r Reset) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	i := m.find(r.ID)
	if i < 0 {
		return ErrNotFound
	}
	c := &m.all[i]
	c.TokenHash, c.Attempts, c.VerifiedAt, c.ExpiresAt = r.TokenHash, r.Attempts, r.VerifiedAt, r.ExpiresAt
	return nil
}

func (m *Memory) Claim(_ context.Context, id int64, at time.Time) (bool, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	i := m.find(id)
	if i < 0 {
		return false, ErrNotFound
	}
	if !m.all[i].UsedAt.IsZero() {
		return false, nil
	}
	m.all[i].UsedAt = at
	return true, nil
}

func (m *Memory) Release(_ context.Context, id int64) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if i := m.find(id); i >= 0 {
		m.all[i].UsedAt = time.Time{}
	}
	return nil
}

func (m *Memory) Revoke(_ context.Context, username string, at time.Time) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	for i := range m.all {
		if same(m.all[i].Username, username) && m.all[i].UsedAt.IsZero() {
			m.all[i].UsedAt = at
		}
	}
	return nil
}
