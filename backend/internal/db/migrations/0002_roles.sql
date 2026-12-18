-- AdminAxis roles (docs/architektura/plan-backendu.md, section 7,
-- "Uprawnienia – model RBAC"). Permissions are defined in code; a role is a
-- named set of them. SuperAdmin (account 0) is not stored.
CREATE TABLE roles (
    name             text        PRIMARY KEY CHECK (name ~ '^AA[A-Za-z0-9]{1,30}$'),
    description      text        NOT NULL DEFAULT '',
    all_permissions  boolean     NOT NULL DEFAULT false,
    builtin          boolean     NOT NULL DEFAULT false,
    created_at       timestamptz NOT NULL DEFAULT now(),
    updated_at       timestamptz NOT NULL DEFAULT now()
);
-- Directory groups match regardless of letter case, so role names must too.
CREATE UNIQUE INDEX roles_name_ci ON roles (lower(name));

CREATE TABLE role_permissions (
    role        text NOT NULL REFERENCES roles (name) ON UPDATE CASCADE ON DELETE CASCADE,
    permission  text NOT NULL,
    PRIMARY KEY (role, permission)
);

-- Built-in role for people from the directory: every permission, including
-- future modules'. Stored like any role so it can be narrowed later.
INSERT INTO roles (name, description, all_permissions, builtin)
VALUES ('AAAdmin', 'Administratorzy AdminAxis – wszystkie uprawnienia', true, true);
