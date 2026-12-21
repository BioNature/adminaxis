# Obraz step-ca

AdminAxis używa **oficjalnego obrazu step-ca** (Smallstep), bez zmian.
Wersja jest w pliku `source` – czyta go wydanie (`release.yml`) i CI.

Wydanie buduje z niego (`Dockerfile`, bez zmian w obrazie) plik dla amd64 i arm64, nadaje mu nazwę
`localhost/adminaxis-step-ca:<wersja AdminAxis>` i dołącza jako plik
`adminaxis-step-ca-linux-<arch>.tar.gz`. Instalator importuje go wprost do k3s (`adminaxis ca deploy`) –
bez zewnętrznego rejestru obrazów.

Konfiguracja (`ca.json`, certyfikat pośredni i jego zaszyfrowany klucz, provisioner JWK) jest w
`backend/internal/stepca` i trafia do kontenera jako Secret – nie w obrazie. Klucz certyfikatu głównego
nigdy nie trafia ani do obrazu, ani na serwer.

Test zgodności z daną wersją step-ca (bez k3s, przez podman albo docker):

    ADMINAXIS_TEST_STEPCA_IMAGE=$(cat images/step-ca/source) go test ./internal/stepca/ -run Integration
