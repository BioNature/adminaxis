package db

import (
	"context"
	"errors"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/BioNature/adminaxis/backend/internal/pwreset"
)

// PasswordResets is the PostgreSQL store of password resets.
type PasswordResets struct{ pool *pgxpool.Pool }

var _ pwreset.Store = (*PasswordResets)(nil)

func NewPasswordResets(pool *pgxpool.Pool) *PasswordResets { return &PasswordResets{pool: pool} }

const resetColumns = `id, username, method, token_hash, code_hash, attempts, created_by, client_addr,
	created_at, expires_at, verified_at, used_at`

func scanReset(row pgx.Row) (pwreset.Reset, error) {
	var r pwreset.Reset
	var method string
	var verified, used *time.Time
	err := row.Scan(&r.ID, &r.Username, &method, &r.TokenHash, &r.CodeHash, &r.Attempts, &r.CreatedBy, &r.ClientAddr,
		&r.CreatedAt, &r.ExpiresAt, &verified, &used)
	if errors.Is(err, pgx.ErrNoRows) {
		return r, pwreset.ErrNotFound
	}
	r.Method = pwreset.Method(method)
	if verified != nil {
		r.VerifiedAt = *verified
	}
	if used != nil {
		r.UsedAt = *used
	}
	return r, err
}

func nullBytes(b []byte) []byte {
	if len(b) == 0 {
		return nil
	}
	return b
}

func (p *PasswordResets) Add(ctx context.Context, r pwreset.Reset) (pwreset.Reset, error) {
	// Old entries are of no use after a month (the audit log keeps what happened).
	if _, err := p.pool.Exec(ctx, `DELETE FROM password_resets WHERE created_at < now() - interval '30 days'`); err != nil {
		return pwreset.Reset{}, err
	}
	return scanReset(p.pool.QueryRow(ctx, `INSERT INTO password_resets (username, method, token_hash, code_hash,
		attempts, created_by, client_addr, created_at, expires_at)
		VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9) RETURNING `+resetColumns,
		r.Username, string(r.Method), nullBytes(r.TokenHash), nullBytes(r.CodeHash), r.Attempts, r.CreatedBy,
		r.ClientAddr, r.CreatedAt, r.ExpiresAt))
}

func (p *PasswordResets) ByToken(ctx context.Context, h []byte) (pwreset.Reset, error) {
	return scanReset(p.pool.QueryRow(ctx, `SELECT `+resetColumns+` FROM password_resets WHERE token_hash = $1`, h))
}

func (p *PasswordResets) LatestSMS(ctx context.Context, username string) (pwreset.Reset, error) {
	return scanReset(p.pool.QueryRow(ctx, `SELECT `+resetColumns+` FROM password_resets
		WHERE lower(username) = lower($1) AND method = 'sms' AND used_at IS NULL
		ORDER BY id DESC LIMIT 1`, username))
}

func (p *PasswordResets) Count(ctx context.Context, username string, m pwreset.Method, since time.Time) (int, error) {
	var n int
	err := p.pool.QueryRow(ctx, `SELECT count(*) FROM password_resets
		WHERE lower(username) = lower($1) AND method = $2 AND created_at >= $3`, username, string(m), since).Scan(&n)
	return n, err
}

func (p *PasswordResets) Save(ctx context.Context, r pwreset.Reset) error {
	tag, err := p.pool.Exec(ctx, `UPDATE password_resets SET token_hash = $2, attempts = $3, verified_at = $4,
		expires_at = $5 WHERE id = $1`, r.ID, nullBytes(r.TokenHash), r.Attempts, nullTime(r.VerifiedAt), r.ExpiresAt)
	if err == nil && tag.RowsAffected() == 0 {
		return pwreset.ErrNotFound
	}
	return err
}

func (p *PasswordResets) Claim(ctx context.Context, id int64, at time.Time) (bool, error) {
	tag, err := p.pool.Exec(ctx, `UPDATE password_resets SET used_at = $2 WHERE id = $1 AND used_at IS NULL`, id, at)
	return err == nil && tag.RowsAffected() == 1, err
}

func (p *PasswordResets) Release(ctx context.Context, id int64) error {
	_, err := p.pool.Exec(ctx, `UPDATE password_resets SET used_at = NULL WHERE id = $1`, id)
	return err
}

func (p *PasswordResets) Revoke(ctx context.Context, username string, at time.Time) error {
	_, err := p.pool.Exec(ctx, `UPDATE password_resets SET used_at = $2
		WHERE lower(username) = lower($1) AND used_at IS NULL`, username, at)
	return err
}
