-- Requests to change one's own data that need approval
-- (docs/architektura/plan-backendu.md, section 7, "Zarządzanie kontami i
-- samoobsługa"): given name, surname, job title.
CREATE TABLE change_requests (
    id                bigserial   PRIMARY KEY,
    username          text        NOT NULL,
    changes           jsonb       NOT NULL,
    comment           text        NOT NULL DEFAULT '',
    state             text        NOT NULL DEFAULT 'pending'
                      CHECK (state IN ('pending', 'approved', 'rejected', 'cancelled')),
    created_at        timestamptz NOT NULL DEFAULT now(),
    decided_by        text        NOT NULL DEFAULT '',
    decided_at        timestamptz,
    decision_comment  text        NOT NULL DEFAULT ''
);
-- At most one pending request per person.
CREATE UNIQUE INDEX change_requests_one_pending ON change_requests (lower(username)) WHERE state = 'pending';
CREATE INDEX change_requests_state ON change_requests (state, created_at DESC);

-- AAUser may ask; approving is a permission of the users module.
INSERT INTO role_permissions (role, permission)
SELECT name, 'self.request_changes' FROM roles WHERE lower(name) = 'aauser'
ON CONFLICT DO NOTHING;
