package db

import (
	"context"
	"errors"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/BioNature/adminaxis/backend/internal/auth"
)

// Sessions is the PostgreSQL session store.
type Sessions struct {
	pool *pgxpool.Pool
	ttl  time.Duration
	now  func() time.Time
}

var _ auth.SessionStore = (*Sessions)(nil)

// NewSessions returns a store whose sessions last ttl.
func NewSessions(pool *pgxpool.Pool, ttl time.Duration) *Sessions {
	return &Sessions{pool: pool, ttl: ttl, now: time.Now}
}

func (s *Sessions) TTL() time.Duration { return s.ttl }

func (s *Sessions) Create(ctx context.Context, username string) (string, time.Time, error) {
	token, hash, err := auth.NewToken()
	if err != nil {
		return "", time.Time{}, err
	}
	now := s.now()
	expires := now.Add(s.ttl)
	// Expired sessions are removed here, so the table cannot grow forever.
	if _, err := s.pool.Exec(ctx, "DELETE FROM sessions WHERE expires_at <= $1", now); err != nil {
		return "", time.Time{}, err
	}
	_, err = s.pool.Exec(ctx,
		"INSERT INTO sessions (token_hash, username, created_at, expires_at) VALUES ($1, $2, $3, $4)",
		hash[:], username, now, expires)
	if err != nil {
		return "", time.Time{}, err
	}
	return token, expires, nil
}

func (s *Sessions) Lookup(ctx context.Context, token string) (string, bool, error) {
	if token == "" {
		return "", false, nil
	}
	hash := auth.HashToken(token)
	var username string
	err := s.pool.QueryRow(ctx, "SELECT username FROM sessions WHERE token_hash = $1 AND expires_at > $2",
		hash[:], s.now()).Scan(&username)
	if errors.Is(err, pgx.ErrNoRows) {
		return "", false, nil
	}
	if err != nil {
		return "", false, err
	}
	return username, true, nil
}

func (s *Sessions) Delete(ctx context.Context, token string) error {
	hash := auth.HashToken(token)
	_, err := s.pool.Exec(ctx, "DELETE FROM sessions WHERE token_hash = $1", hash[:])
	return err
}
