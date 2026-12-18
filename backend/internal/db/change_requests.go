package db

import (
	"context"
	"encoding/json"
	"errors"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/BioNature/adminaxis/backend/internal/changereq"
)

// ChangeRequests is the PostgreSQL change request store.
type ChangeRequests struct{ pool *pgxpool.Pool }

var _ changereq.Store = (*ChangeRequests)(nil)

func NewChangeRequests(pool *pgxpool.Pool) *ChangeRequests { return &ChangeRequests{pool: pool} }

const crColumns = `id, username, changes, comment, state, created_at, decided_by, decided_at, decision_comment`

func scanRequest(row pgx.Row) (changereq.Request, error) {
	var r changereq.Request
	var changes []byte
	var state string
	var decided *time.Time
	if err := row.Scan(&r.ID, &r.Username, &changes, &r.Comment, &state, &r.CreatedAt, &r.DecidedBy, &decided, &r.DecisionComment); err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return r, changereq.ErrNotFound
		}
		return r, err
	}
	r.State = changereq.State(state)
	if decided != nil {
		r.DecidedAt = *decided
	}
	return r, json.Unmarshal(changes, &r.Changes)
}

func (s *ChangeRequests) Create(ctx context.Context, r changereq.Request) (changereq.Request, error) {
	changes, err := json.Marshal(r.Changes)
	if err != nil {
		return r, err
	}
	out, err := scanRequest(s.pool.QueryRow(ctx,
		`INSERT INTO change_requests (username, changes, comment) VALUES ($1, $2, $3) RETURNING `+crColumns,
		r.Username, changes, r.Comment))
	if isUniqueViolation(err) {
		return out, changereq.ErrPendingExists
	}
	return out, err
}

func (s *ChangeRequests) Get(ctx context.Context, id int64) (changereq.Request, error) {
	return scanRequest(s.pool.QueryRow(ctx, `SELECT `+crColumns+` FROM change_requests WHERE id = $1`, id))
}

func (s *ChangeRequests) List(ctx context.Context, f changereq.Filter) ([]changereq.Request, error) {
	rows, err := s.pool.Query(ctx, `SELECT `+crColumns+` FROM change_requests
		WHERE ($1 = '' OR lower(username) = lower($1)) AND ($2 = '' OR state = $2)
		ORDER BY created_at DESC, id DESC LIMIT 500`, f.Username, string(f.State))
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []changereq.Request
	for rows.Next() {
		r, err := scanRequest(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, r)
	}
	return out, rows.Err()
}

func (s *ChangeRequests) Close(ctx context.Context, id int64, state changereq.State, by, comment string) (changereq.Request, error) {
	r, err := scanRequest(s.pool.QueryRow(ctx, `UPDATE change_requests
		SET state = $2, decided_by = $3, decision_comment = $4, decided_at = now()
		WHERE id = $1 AND state = 'pending' RETURNING `+crColumns, id, string(state), by, comment))
	if errors.Is(err, changereq.ErrNotFound) {
		if _, gerr := s.Get(ctx, id); gerr == nil {
			return r, changereq.ErrNotPending
		}
	}
	return r, err
}

func (s *ChangeRequests) Reopen(ctx context.Context, id int64) error {
	_, err := s.pool.Exec(ctx, `UPDATE change_requests SET state = 'pending', decided_by = '', decision_comment = '', decided_at = NULL WHERE id = $1`, id)
	return err
}
