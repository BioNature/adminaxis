package db

import (
	"context"
	"errors"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/BioNature/adminaxis/backend/internal/mail"
)

// Mail is the PostgreSQL store of the mail settings.
type Mail struct{ pool *pgxpool.Pool }

var _ mail.Store = (*Mail)(nil)

func NewMail(pool *pgxpool.Pool) *Mail { return &Mail{pool: pool} }

func (m *Mail) Get(ctx context.Context) (mail.Settings, error) {
	var s mail.Settings
	var sec string
	err := m.pool.QueryRow(ctx, `SELECT host, port, security, username, password_sealed, from_address, from_name,
		panel_url, configured_by, configured_at FROM mail_settings WHERE id = 1`).
		Scan(&s.Host, &s.Port, &sec, &s.Username, &s.PasswordSealed, &s.FromAddress, &s.FromName, &s.PanelURL,
			&s.ConfiguredBy, &s.ConfiguredAt)
	if errors.Is(err, pgx.ErrNoRows) {
		return s, mail.ErrNotFound
	}
	s.Security = mail.Security(sec)
	return s, err
}

func (m *Mail) Put(ctx context.Context, s mail.Settings) error {
	_, err := m.pool.Exec(ctx, `INSERT INTO mail_settings (id, host, port, security, username, password_sealed,
		from_address, from_name, panel_url, configured_by, configured_at)
		VALUES (1, $1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
		ON CONFLICT (id) DO UPDATE SET host = EXCLUDED.host, port = EXCLUDED.port, security = EXCLUDED.security,
			username = EXCLUDED.username, password_sealed = EXCLUDED.password_sealed,
			from_address = EXCLUDED.from_address, from_name = EXCLUDED.from_name, panel_url = EXCLUDED.panel_url,
			configured_by = EXCLUDED.configured_by, configured_at = EXCLUDED.configured_at`,
		s.Host, s.Port, string(s.Security), s.Username, s.PasswordSealed, s.FromAddress, s.FromName, s.PanelURL,
		s.ConfiguredBy, s.ConfiguredAt)
	return err
}
