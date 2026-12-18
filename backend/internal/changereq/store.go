// Package changereq keeps requests to change one's own data that need
// approval (docs/architektura/plan-backendu.md, section 7, "Zarządzanie
// kontami i samoobsługa").
package changereq

import (
	"context"
	"errors"
	"slices"
	"strings"
	"sync"
	"time"
)

// State of a request.
type State string

const (
	Pending   State = "pending"
	Approved  State = "approved"
	Rejected  State = "rejected"
	Cancelled State = "cancelled"
)

// Change is one field: its value when asked and the wanted one.
type Change struct {
	Field string `json:"field"`
	Old   string `json:"old"`
	New   string `json:"new"`
}

// Request is one change request.
type Request struct {
	ID              int64
	Username        string
	Changes         []Change
	Comment         string
	State           State
	CreatedAt       time.Time
	DecidedBy       string
	DecidedAt       time.Time
	DecisionComment string
}

var (
	ErrNotFound = errors.New("change request not found")
	// ErrPendingExists: the person already has a pending request.
	ErrPendingExists = errors.New("a pending change request already exists")
	// ErrNotPending: the request was already decided or cancelled.
	ErrNotPending = errors.New("change request is not pending")
)

// Filter selects requests; zero values match everything.
type Filter struct {
	Username string
	State    State
}

// Store keeps requests.
type Store interface {
	// Create stores a pending request and returns it with ID and time.
	Create(ctx context.Context, r Request) (Request, error)
	Get(ctx context.Context, id int64) (Request, error)
	// List returns matching requests, newest first.
	List(ctx context.Context, f Filter) ([]Request, error)
	// Close moves a pending request to state (ErrNotPending otherwise).
	Close(ctx context.Context, id int64, state State, by, comment string) (Request, error)
	// Reopen makes a closed request pending again (a failed approval).
	Reopen(ctx context.Context, id int64) error
}

// Memory is a Store in memory (development and tests).
type Memory struct {
	mu   sync.Mutex
	next int64
	rs   []Request
}

var _ Store = (*Memory)(nil)

func clone(r Request) Request { r.Changes = slices.Clone(r.Changes); return r }

func (m *Memory) Create(_ context.Context, r Request) (Request, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	for _, x := range m.rs {
		if x.State == Pending && strings.EqualFold(x.Username, r.Username) {
			return Request{}, ErrPendingExists
		}
	}
	m.next++
	r.ID, r.State, r.CreatedAt = m.next, Pending, time.Now().UTC()
	m.rs = append(m.rs, clone(r))
	return clone(r), nil
}

func (m *Memory) find(id int64) int {
	return slices.IndexFunc(m.rs, func(r Request) bool { return r.ID == id })
}

func (m *Memory) Get(_ context.Context, id int64) (Request, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if i := m.find(id); i >= 0 {
		return clone(m.rs[i]), nil
	}
	return Request{}, ErrNotFound
}

func (m *Memory) List(_ context.Context, f Filter) ([]Request, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	var out []Request
	for _, r := range slices.Backward(m.rs) {
		if (f.Username == "" || strings.EqualFold(r.Username, f.Username)) && (f.State == "" || r.State == f.State) {
			out = append(out, clone(r))
		}
	}
	return out, nil
}

func (m *Memory) Close(_ context.Context, id int64, state State, by, comment string) (Request, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	i := m.find(id)
	if i < 0 {
		return Request{}, ErrNotFound
	}
	if m.rs[i].State != Pending {
		return Request{}, ErrNotPending
	}
	r := &m.rs[i]
	r.State, r.DecidedBy, r.DecisionComment, r.DecidedAt = state, by, comment, time.Now().UTC()
	return clone(*r), nil
}

func (m *Memory) Reopen(_ context.Context, id int64) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if i := m.find(id); i >= 0 {
		m.rs[i].State, m.rs[i].DecidedBy, m.rs[i].DecisionComment, m.rs[i].DecidedAt = Pending, "", "", time.Time{}
		return nil
	}
	return ErrNotFound
}
