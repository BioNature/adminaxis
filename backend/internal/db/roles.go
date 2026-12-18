package db

import (
	"context"
	"errors"
	"slices"
	"strings"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/BioNature/adminaxis/backend/internal/rbac"
)

// Roles is the PostgreSQL role store.
type Roles struct {
	pool *pgxpool.Pool
}

var _ rbac.Store = (*Roles)(nil)

// NewRoles returns the role store.
func NewRoles(pool *pgxpool.Pool) *Roles { return &Roles{pool: pool} }

func (s *Roles) List(ctx context.Context) ([]rbac.Role, error) {
	rows, err := s.pool.Query(ctx, `
		SELECT r.name, r.description, r.all_permissions, r.builtin, r.created_at, r.updated_at,
		       coalesce(array_agg(p.permission) FILTER (WHERE p.permission IS NOT NULL), '{}')
		FROM roles r LEFT JOIN role_permissions p ON p.role = r.name
		GROUP BY r.name`)
	if err != nil {
		return nil, err
	}
	out, err := pgx.CollectRows(rows, func(row pgx.CollectableRow) (rbac.Role, error) {
		var r rbac.Role
		var perms []string
		err := row.Scan(&r.Name, &r.Description, &r.AllPermissions, &r.Builtin, &r.CreatedAt, &r.UpdatedAt, &perms)
		// Permissions of a module that is no longer installed are kept in
		// the table but not reported.
		r.Permissions, _ = rbac.NormalizePermissions(perms)
		return r, err
	})
	if err != nil {
		return nil, err
	}
	rbac.SortRoles(out)
	return out, nil
}

func isUniqueViolation(err error) bool {
	var pe *pgconn.PgError
	return errors.As(err, &pe) && pe.Code == "23505"
}

func (s *Roles) Create(ctx context.Context, r rbac.Role) error {
	return pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		_, err := tx.Exec(ctx, `INSERT INTO roles (name, description, all_permissions, builtin) VALUES ($1, $2, $3, $4)`,
			r.Name, r.Description, r.AllPermissions, r.Builtin)
		if isUniqueViolation(err) {
			return rbac.ErrExists
		}
		if err != nil {
			return err
		}
		return insertPermissions(ctx, tx, r.Name, r.Permissions)
	})
}

func insertPermissions(ctx context.Context, tx pgx.Tx, role string, perms []string) error {
	if len(perms) == 0 {
		return nil
	}
	_, err := tx.Exec(ctx, `INSERT INTO role_permissions (role, permission) SELECT $1, unnest($2::text[])`, role, perms)
	return err
}

func (s *Roles) Update(ctx context.Context, name string, r rbac.Role) error {
	return pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		var current string
		err := tx.QueryRow(ctx, `SELECT name FROM roles WHERE lower(name) = lower($1) FOR UPDATE`, name).Scan(&current)
		if errors.Is(err, pgx.ErrNoRows) {
			return rbac.ErrNotFound
		}
		if err != nil {
			return err
		}
		_, err = tx.Exec(ctx, `UPDATE roles SET name = $2, description = $3, all_permissions = $4, updated_at = now() WHERE name = $1`,
			current, r.Name, r.Description, r.AllPermissions)
		if isUniqueViolation(err) {
			return rbac.ErrExists
		}
		if err != nil {
			return err
		}
		// Keep permissions of modules that are not installed now: they come
		// back if the module does.
		var stored []string
		if err := tx.QueryRow(ctx, `SELECT coalesce(array_agg(permission), '{}') FROM role_permissions WHERE role = $1`, r.Name).Scan(&stored); err != nil {
			return err
		}
		var drop []string
		for _, p := range stored {
			if rbac.IsPermission(p) && !slices.Contains(r.Permissions, p) {
				drop = append(drop, p)
			}
		}
		if _, err := tx.Exec(ctx, `DELETE FROM role_permissions WHERE role = $1 AND permission = ANY($2::text[])`, r.Name, drop); err != nil {
			return err
		}
		var add []string
		for _, p := range r.Permissions {
			if !slices.Contains(stored, p) {
				add = append(add, p)
			}
		}
		return insertPermissions(ctx, tx, r.Name, add)
	})
}

func (s *Roles) Delete(ctx context.Context, name string) error {
	tag, err := s.pool.Exec(ctx, `DELETE FROM roles WHERE lower(name) = lower($1)`, strings.TrimSpace(name))
	if err != nil {
		return err
	}
	if tag.RowsAffected() == 0 {
		return rbac.ErrNotFound
	}
	return nil
}
