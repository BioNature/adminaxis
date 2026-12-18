// Package audit records who changed what (docs/architektura/plan-backendu.md,
// section 7: in Active Directory every change is made by the service
// account, so AdminAxis keeps the real person).
package audit

import (
	"context"
	"slices"
	"strings"
	"sync"
	"time"
)

// Entry is one change.
type Entry struct {
	At      time.Time
	Actor   string // who did it (login)
	Action  string // e.g. "user.create"
	Target  string // whose account
	Details string
}

// Log stores entries.
type Log interface {
	Record(ctx context.Context, e Entry) error
	// List returns the newest entries, for one target or all ("").
	List(ctx context.Context, target string, limit int) ([]Entry, error)
}

// Memory is a Log kept in memory (development and tests).
type Memory struct {
	mu sync.Mutex
	e  []Entry
}

func (m *Memory) Record(_ context.Context, e Entry) error {
	if e.At.IsZero() {
		e.At = time.Now()
	}
	m.mu.Lock()
	m.e = append(m.e, e)
	m.mu.Unlock()
	return nil
}

func (m *Memory) List(_ context.Context, target string, limit int) ([]Entry, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	var out []Entry
	for _, e := range slices.Backward(m.e) {
		if target == "" || strings.EqualFold(e.Target, target) {
			out = append(out, e)
		}
		if limit > 0 && len(out) == limit {
			break
		}
	}
	return out, nil
}
