package db

import (
	"context"
	"strings"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/BioNature/adminaxis/backend/internal/audit"
	"github.com/BioNature/adminaxis/backend/internal/directory"
)

// AccountStates keeps the state of internal directory accounts.
type AccountStates struct{ pool *pgxpool.Pool }

var _ directory.StateStore = (*AccountStates)(nil)

func NewAccountStates(pool *pgxpool.Pool) *AccountStates { return &AccountStates{pool: pool} }

func (s *AccountStates) States(ctx context.Context) (map[string]directory.AccountState, error) {
	rows, err := s.pool.Query(ctx, `SELECT username, disabled, must_change_password FROM account_state`)
	if err != nil {
		return nil, err
	}
	out := map[string]directory.AccountState{}
	defer rows.Close()
	for rows.Next() {
		var name string
		var st directory.AccountState
		if err := rows.Scan(&name, &st.Disabled, &st.MustChangePassword); err != nil {
			return nil, err
		}
		out[strings.ToLower(name)] = st
	}
	return out, rows.Err()
}

func (s *AccountStates) SetState(ctx context.Context, username string, st directory.AccountState) error {
	if st == (directory.AccountState{}) {
		_, err := s.pool.Exec(ctx, `DELETE FROM account_state WHERE username = $1`, strings.ToLower(username))
		return err
	}
	_, err := s.pool.Exec(ctx, `
		INSERT INTO account_state (username, disabled, must_change_password) VALUES ($1, $2, $3)
		ON CONFLICT (username) DO UPDATE SET disabled = $2, must_change_password = $3, updated_at = now()`,
		strings.ToLower(username), st.Disabled, st.MustChangePassword)
	return err
}

// Audit is the change log.
type Audit struct{ pool *pgxpool.Pool }

var _ audit.Log = (*Audit)(nil)

func NewAudit(pool *pgxpool.Pool) *Audit { return &Audit{pool: pool} }

func (a *Audit) Record(ctx context.Context, e audit.Entry) error {
	_, err := a.pool.Exec(ctx, `INSERT INTO audit_log (actor, action, target, details) VALUES ($1, $2, $3, $4)`,
		e.Actor, e.Action, e.Target, e.Details)
	return err
}

func (a *Audit) List(ctx context.Context, target string, limit int) ([]audit.Entry, error) {
	if limit <= 0 || limit > 1000 {
		limit = 100
	}
	rows, err := a.pool.Query(ctx, `
		SELECT at, actor, action, target, details FROM audit_log
		WHERE $1 = '' OR lower(target) = lower($1)
		ORDER BY at DESC, id DESC LIMIT $2`, target, limit)
	if err != nil {
		return nil, err
	}
	return pgx.CollectRows(rows, func(row pgx.CollectableRow) (audit.Entry, error) {
		var e audit.Entry
		err := row.Scan(&e.At, &e.Actor, &e.Action, &e.Target, &e.Details)
		return e, err
	})
}
