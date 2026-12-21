-- Outgoing mail (backend/internal/mail): the company's SMTP server, one
-- row; the password is encrypted with the server key.
CREATE TABLE mail_settings (
    id               smallint    PRIMARY KEY CHECK (id = 1),
    host             text        NOT NULL,
    port             integer     NOT NULL,
    security         text        NOT NULL CHECK (security IN ('starttls', 'tls', 'none')),
    username         text        NOT NULL DEFAULT '',
    password_sealed  bytea,
    from_address     text        NOT NULL,
    from_name        text        NOT NULL DEFAULT '',
    panel_url        text        NOT NULL,
    configured_by    text        NOT NULL DEFAULT '',
    configured_at    timestamptz NOT NULL DEFAULT now()
);

-- Password resets by the person (backend/internal/pwreset): links sent by
-- e-mail and codes sent by SMS. Tokens and codes only as hashes.
CREATE TABLE password_resets (
    id           bigserial   PRIMARY KEY,
    username     text        NOT NULL,
    method       text        NOT NULL CHECK (method IN ('email', 'sms')),
    token_hash   bytea       UNIQUE,
    code_hash    bytea,
    attempts     integer     NOT NULL DEFAULT 0,
    created_by   text        NOT NULL DEFAULT '',
    client_addr  text        NOT NULL DEFAULT '',
    created_at   timestamptz NOT NULL DEFAULT now(),
    expires_at   timestamptz NOT NULL,
    verified_at  timestamptz,
    used_at      timestamptz
);

CREATE INDEX password_resets_user ON password_resets (lower(username), method, created_at);
