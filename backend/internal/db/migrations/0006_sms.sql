-- SMS module (backend/internal/sms): the gateway setup (the script, its
-- address, login and password encrypted with the server key) – the active
-- one and the one waiting for its confirmation code – and the history of
-- sent messages.
CREATE TABLE sms_setups (
    slot             text        PRIMARY KEY CHECK (slot IN ('active', 'pending')),
    script_name      text        NOT NULL,
    script           bytea       NOT NULL,
    address          text        NOT NULL,
    login            text        NOT NULL DEFAULT '',
    password_sealed  bytea,
    configured_by    text        NOT NULL DEFAULT '',
    configured_at    timestamptz NOT NULL DEFAULT now(),
    activated_at     timestamptz,
    test_phone       text        NOT NULL DEFAULT '',
    code_hash        bytea,
    code_expires_at  timestamptz,
    code_attempts    integer     NOT NULL DEFAULT 0
);

CREATE TABLE sms_messages (
    id          bigserial   PRIMARY KEY,
    sent_at     timestamptz NOT NULL DEFAULT now(),
    sender      text        NOT NULL,
    message     text        NOT NULL,
    deliveries  jsonb       NOT NULL
);
