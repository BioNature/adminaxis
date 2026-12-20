package db

import (
	"context"
	"encoding/json"
	"errors"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/BioNature/adminaxis/backend/internal/sms"
)

// SMS is the PostgreSQL store of the SMS module.
type SMS struct{ pool *pgxpool.Pool }

var _ sms.Store = (*SMS)(nil)

func NewSMS(pool *pgxpool.Pool) *SMS { return &SMS{pool: pool} }

const smsSetupColumns = `script_name, script, address, login, password_sealed, configured_by, configured_at,
	activated_at, test_phone, code_hash, code_expires_at, code_attempts`

func scanSetup(row pgx.Row) (sms.Setup, error) {
	var s sms.Setup
	var activated, expires *time.Time
	err := row.Scan(&s.ScriptName, &s.Script, &s.Address, &s.Login, &s.PasswordSealed, &s.ConfiguredBy, &s.ConfiguredAt,
		&activated, &s.TestPhone, &s.CodeHash, &expires, &s.Attempts)
	if errors.Is(err, pgx.ErrNoRows) {
		return s, sms.ErrNotFound
	}
	if activated != nil {
		s.ActivatedAt = *activated
	}
	if expires != nil {
		s.ExpiresAt = *expires
	}
	return s, err
}

func nullTime(t time.Time) *time.Time {
	if t.IsZero() {
		return nil
	}
	return &t
}

func (s *SMS) GetSetup(ctx context.Context, slot sms.Slot) (sms.Setup, error) {
	return scanSetup(s.pool.QueryRow(ctx, `SELECT `+smsSetupColumns+` FROM sms_setups WHERE slot = $1`, string(slot)))
}

func (s *SMS) PutSetup(ctx context.Context, slot sms.Slot, st sms.Setup) error {
	_, err := s.pool.Exec(ctx, `INSERT INTO sms_setups (slot, `+smsSetupColumns+`)
		VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)
		ON CONFLICT (slot) DO UPDATE SET script_name = EXCLUDED.script_name, script = EXCLUDED.script,
			address = EXCLUDED.address, login = EXCLUDED.login, password_sealed = EXCLUDED.password_sealed,
			configured_by = EXCLUDED.configured_by, configured_at = EXCLUDED.configured_at,
			activated_at = EXCLUDED.activated_at, test_phone = EXCLUDED.test_phone, code_hash = EXCLUDED.code_hash,
			code_expires_at = EXCLUDED.code_expires_at, code_attempts = EXCLUDED.code_attempts`,
		string(slot), st.ScriptName, st.Script, st.Address, st.Login, st.PasswordSealed, st.ConfiguredBy, st.ConfiguredAt,
		nullTime(st.ActivatedAt), st.TestPhone, st.CodeHash, nullTime(st.ExpiresAt), st.Attempts)
	return err
}

func (s *SMS) DeleteSetup(ctx context.Context, slot sms.Slot) error {
	_, err := s.pool.Exec(ctx, `DELETE FROM sms_setups WHERE slot = $1`, string(slot))
	return err
}

func (s *SMS) Activate(ctx context.Context, at time.Time) (sms.Setup, error) {
	var out sms.Setup
	err := pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		if _, err := tx.Exec(ctx, `DELETE FROM sms_setups WHERE slot = 'active'
			AND EXISTS (SELECT FROM sms_setups WHERE slot = 'pending')`); err != nil {
			return err
		}
		var err error
		out, err = scanSetup(tx.QueryRow(ctx, `UPDATE sms_setups SET slot = 'active', activated_at = $1,
			test_phone = '', code_hash = NULL, code_expires_at = NULL, code_attempts = 0
			WHERE slot = 'pending' RETURNING `+smsSetupColumns, at))
		return err
	})
	return out, err
}

func (s *SMS) AddMessage(ctx context.Context, m sms.Message) (sms.Message, error) {
	d, err := json.Marshal(m.Deliveries)
	if err != nil {
		return m, err
	}
	if m.SentAt.IsZero() {
		m.SentAt = time.Now()
	}
	err = s.pool.QueryRow(ctx, `INSERT INTO sms_messages (sent_at, sender, message, deliveries)
		VALUES ($1, $2, $3, $4) RETURNING id`, m.SentAt, m.Sender, m.Text, d).Scan(&m.ID)
	return m, err
}

func (s *SMS) ListMessages(ctx context.Context, beforeID int64, limit int) ([]sms.Message, error) {
	rows, err := s.pool.Query(ctx, `SELECT id, sent_at, sender, message, deliveries FROM sms_messages
		WHERE $1 = 0 OR id < $1 ORDER BY id DESC LIMIT $2`, beforeID, limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []sms.Message
	for rows.Next() {
		var m sms.Message
		var d []byte
		if err := rows.Scan(&m.ID, &m.SentAt, &m.Sender, &m.Text, &d); err != nil {
			return nil, err
		}
		if err := json.Unmarshal(d, &m.Deliveries); err != nil {
			return nil, err
		}
		out = append(out, m)
	}
	return out, rows.Err()
}
