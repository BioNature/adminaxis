-- Login sessions: they survive restarts of AdminAxis and of the server.
-- Only the SHA-256 of the token is stored.
CREATE TABLE sessions (
    token_hash  bytea PRIMARY KEY,
    username    text        NOT NULL,
    created_at  timestamptz NOT NULL,
    expires_at  timestamptz NOT NULL
);
CREATE INDEX sessions_expires_at ON sessions (expires_at);
CREATE INDEX sessions_username ON sessions (username);
