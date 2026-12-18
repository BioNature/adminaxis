-- Account management (docs/architektura/plan-backendu.md, section 7,
-- "Zarządzanie kontami i samoobsługa").

-- State of accounts in the internal directory (mode 1) that OpenLDAP does
-- not keep: disabled, temporary password. Active Directory keeps its own.
CREATE TABLE account_state (
    username              text        PRIMARY KEY,
    disabled              boolean     NOT NULL DEFAULT false,
    must_change_password  boolean     NOT NULL DEFAULT false,
    updated_at            timestamptz NOT NULL DEFAULT now()
);

-- Who changed what. In Active Directory the author of every change is the
-- service account; this log keeps the real person.
CREATE TABLE audit_log (
    id      bigserial   PRIMARY KEY,
    at      timestamptz NOT NULL DEFAULT now(),
    actor   text        NOT NULL,
    action  text        NOT NULL,
    target  text        NOT NULL,
    details text        NOT NULL DEFAULT ''
);
CREATE INDEX audit_log_target ON audit_log (lower(target), at DESC);
CREATE INDEX audit_log_at ON audit_log (at DESC);
