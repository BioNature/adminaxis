-- AAUser: built-in self-service role, given to new accounts by default
-- (docs/architektura/plan-backendu.md, section 7, "Zarządzanie kontami i
-- samoobsługa"). A role of that name made earlier by hand becomes the
-- built-in one and keeps its permissions.
UPDATE roles SET builtin = true, updated_at = now() WHERE lower(name) = 'aauser';

INSERT INTO roles (name, description, builtin)
SELECT 'AAUser', 'Samoobsługa – własne dane i hasło', true
WHERE NOT EXISTS (SELECT 1 FROM roles WHERE lower(name) = 'aauser');

INSERT INTO role_permissions (role, permission)
SELECT name, 'self.edit_mobile' FROM roles WHERE lower(name) = 'aauser'
ON CONFLICT DO NOTHING;
