# AdminAxis

Platforma dla małych firm: administrator po podaniu minimum informacji tworzy całe środowisko (k3s, OpenLDAP z „kontem 0”, step-ca, moduły). Działa tylko w sieci lokalnej.

Ten etap to **pierwszy przekrój pionowy: logowanie + użytkownicy** – kontrakt API, serwer (Control Plane), autoryzacja i CLI.

## Struktura

```
proto/adminaxis/v1/   kontrakt API (Protobuf, pisany ręcznie)
  auth.proto            AuthService: Login, Logout, WhoAmI
  user.proto            UserService: ListUsers, GetUser, CreateUser
buf.yaml, buf.gen.yaml  konfiguracja Buf (lint, generowanie kodu)
backend/              Go: jedna binarka `adminaxis` (serwer + CLI)
  cmd/adminaxis/        komendy: serve, login, logout, whoami, users list
  internal/server/      HTTPS (HTTP/2 + TLS), rejestracja usług, certyfikat deweloperski
  internal/auth/        AuthService, sesje, interceptor autoryzacji
  internal/users/       UserService
  internal/directory/   interfejs katalogu użytkowników + implementacja w pamięci
  internal/password/    hashowanie haseł (argon2id)
  gen/                  wygenerowane przez `buf generate` – nie edytować
app/lib/gen/          wygenerowany klient Dart dla przyszłej aplikacji Flutter
scripts/install.sh    instalator: k3s + AdminAxis w VM albo na serwerze
docs/INSTALACJA.md    instrukcja instalacji
```

## Instalacja na serwerze

Jeden węzeł k3s w maszynie wirtualnej (np. VM w Proxmoxie, Rocky Linux 9) albo na zwykłym serwerze. Kontenery LXC nie są obsługiwane. Przygotowanie VM i instrukcja krok po kroku: **[docs/INSTALACJA.md](docs/INSTALACJA.md)**. W skrócie, w VM na koncie z grupy `wheel`:

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | sudo bash
```

## Wydanie nowej wersji

```bash
git tag v0.2.0 && git push origin v0.2.0
```

GitHub Actions (`.github/workflows/release.yml`) testuje kod, buduje binarki dla linux/amd64 i linux/arm64 i publikuje je razem z `SHA256SUMS` jako GitHub Release. Z tego wydania korzysta `scripts/install.sh`.

## Rozwój: wymagania

- Go 1.27+
- [Buf](https://buf.build/docs/cli/installation/) (`go install github.com/bufbuild/buf/cmd/buf@latest`)

## Budowanie i testy

```bash
buf lint                  # sprawdza kontrakt
buf generate              # generuje kod Go i Dart z plików .proto
cd backend
go build -o adminaxis ./cmd/adminaxis
go test ./...
```

Po każdej zmianie plików `.proto`: `buf lint`, `buf breaking --against '.git#branch=main'`, `buf generate`.

## Uruchomienie serwera

```bash
ADMINAXIS_ADMIN_PASSWORD='twoje-haslo' ./adminaxis serve
```

- Nasłuchuje na `:8443` (HTTPS). Zmiana: `--addr`.
- Bez `--tls-cert`/`--tls-key` tworzy przy pierwszym uruchomieniu **certyfikat deweloperski** w `~/.config/adminaxis/dev-tls/` (docelowo certyfikat wyda step-ca).
- Użytkownicy są na razie **w pamięci** i znikają po restarcie. Konto 0 ma login `admin` (zmiana: `--admin-user`). Bez zmiennej `ADMINAXIS_ADMIN_PASSWORD` hasło jest losowane i wypisywane raz w terminalu.
- `--debug` loguje każde wywołanie API.
- `GET /healthz` zwraca `ok` – sprawdzenie, czy proces działa (dla systemd/monitoringu; to nie jest część API).

## CLI

CLI to cienki klient tego samego API – nie ma własnej logiki.

```bash
./adminaxis login                     # pyta o hasło; domyślnie https://localhost:8443, login admin
./adminaxis login --server https://panel.lan:8443 --ca-cert ca.pem -u admin
./adminaxis whoami
./adminaxis users list
./adminaxis logout
```

Sesja jest zapisywana w `~/.config/adminaxis/cli.json` (uprawnienia 600).
Na tej samej maszynie co serwer `login` sam ufa certyfikatowi deweloperskiemu.

## API przez curl (JSON)

Każda metoda ma adres `/<pakiet>.<Serwis>/<Metoda>` i przyjmuje POST z JSON-em.

```bash
CA=~/.config/adminaxis/dev-tls/cert.pem
URL=https://localhost:8443

# Logowanie – zwraca sessionToken i ustawia ciasteczko HttpOnly
curl --cacert $CA -X POST $URL/adminaxis.v1.AuthService/Login \
  -H 'Content-Type: application/json' \
  -d '{"username":"admin","password":"twoje-haslo"}'
# {"sessionToken":"…","expireTime":"…","user":{"username":"admin",…}}

# Bez sesji → HTTP 401
curl --cacert $CA -X POST $URL/adminaxis.v1.UserService/ListUsers \
  -H 'Content-Type: application/json' -d '{}'
# {"code":"unauthenticated","message":"missing or expired session"}

# Z sesją (nagłówek Bearer – tak robi CLI)
TOKEN=…   # sessionToken z odpowiedzi Login
curl --cacert $CA -X POST $URL/adminaxis.v1.UserService/ListUsers \
  -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" -d '{}'

# Odczyty bez skutków ubocznych działają też przez GET
curl --cacert $CA -H "Authorization: Bearer $TOKEN" \
  "$URL/adminaxis.v1.UserService/ListUsers?encoding=json&message=%7B%7D"

# Nowy użytkownik (tylko administrator)
curl --cacert $CA -X POST $URL/adminaxis.v1.UserService/CreateUser \
  -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" \
  -d '{"username":"jan","displayName":"Jan Kowalski","password":"co-najmniej-12-znakow"}'

# Wylogowanie
curl --cacert $CA -X POST $URL/adminaxis.v1.AuthService/Logout \
  -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" -d '{}'
```

## Autoryzacja (rozwiązanie tymczasowe)

- Hasła: argon2id (64 MiB, 3 przebiegi, 4 wątki).
- Sesja: losowy 256-bitowy token, w pamięci serwera trzymany tylko jego skrót SHA-256. Ważność 12 h (`--session-ttl`).
- Token przyjmowany z nagłówka `Authorization: Bearer` (CLI) albo z ciasteczka `adminaxis_session` (`HttpOnly`, `Secure`, `SameSite=Strict`) dla panelu webowego.
- Interceptor sprawdza każde wywołanie, zanim serwer odczyta treść żądania. Bez sesji: `unauthenticated`; `CreateUser` wymaga administratora: `permission_denied`. Nowa metoda domyślnie wymaga sesji – publiczny jest tylko `Login`.
- Docelowy model sesji i ról zostanie ustalony razem z warstwą tożsamości (LDAP/SSO).
