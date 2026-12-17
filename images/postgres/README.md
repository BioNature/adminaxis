# Obraz PostgreSQL

AdminAxis używa **oficjalnego obrazu PostgreSQL** (wariant Alpine), bez zmian.
Wersja jest w pliku `source` – czyta go wydanie (`release.yml`) i CI.

Wydanie buduje z niego (`Dockerfile`, bez zmian w obrazie) plik dla amd64 i arm64, nadaje mu nazwę
`localhost/adminaxis-postgres:<wersja AdminAxis>` i dołącza jako plik
`adminaxis-postgres-linux-<arch>.tar.gz` (skompresowany – k3s importuje go wprost). Instalator importuje go wprost do k3s –
bez zewnętrznego rejestru obrazów, tak jak obraz OpenLDAP.

Konfiguracja serwera (TLS, `pg_hba.conf`, prawa) jest w
`backend/internal/pgsys` – nie w obrazie.

Zmiana **głównej** wersji PostgreSQL (np. 18 → 19) wymaga migracji danych
(`pg_upgrade`) – nie zmieniaj jej tutaj bez przygotowanej procedury.
