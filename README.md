# AdminAxis

Platforma dla małych firm: administrator po podaniu minimum informacji tworzy całe środowisko (k3s, OpenLDAP z „kontem 0”, step-ca, moduły). Działa tylko w sieci lokalnej.

Obecny etap: **logowanie + użytkownicy** – kontrakt API, serwer (Control Plane), autoryzacja, CLI z konsolą oraz **wewnętrzny OpenLDAP w k3s z kontem 0** i **baza danych PostgreSQL w k3s** (sesje) (decyzje: `plan-backendu.md`, sekcja 7, w dokumentach projektu).

## Struktura

```
proto/adminaxis/v1/   kontrakt API (Protobuf, pisany ręcznie)
  auth.proto            AuthService: Login, Logout, WhoAmI
  user.proto            UserService: ListUsers, GetUser, CreateUser, UpdateUserRoles
  directory.proto       DirectoryService: wybór trybu bazy użytkowników
  mail.proto            MailService: serwer SMTP (konto 0), wiadomość testowa
  password_reset.proto  PasswordResetService: link e-mailem, kod SMS, nowe hasło bez logowania
buf.yaml, buf.gen.yaml  konfiguracja Buf (lint, generowanie kodu)
app/                  Flutter: panel webowy (logowanie, menu, Moje konto, Użytkownicy: konta (zakładanie, zmiana, link do hasła e-mailem lub hasło stałe, wyłączanie, usuwanie) i role, źródło kont / AD) – cienki klient API
  lib/gen/              wygenerowane przez `buf generate` – nie edytować
  fonts/                Sora i Chakra Petch (SIL OFL 1.1), hostowane lokalnie
scripts/build-panel.sh  buduje panel i kładzie go w backend/internal/webui/dist
backend/              Go: jedna binarka `adminaxis` (serwer + CLI + wbudowany panel)
  cmd/adminaxis/        komendy: serve, login, logout, whoami, users …, directory …, ldap …, konsola
  internal/server/      HTTPS (HTTP/2 + TLS), rejestracja usług, certyfikat deweloperski
  internal/webui/       podaje wbudowany panel webowy (nagłówki CSP, pliki skompresowane gzip)
  internal/auth/        AuthService, sesje, interceptor autoryzacji
  internal/users/       UserService
  internal/directory/   interfejs katalogu użytkowników i role: OpenLDAP (produkcja) i w pamięci (testy)
  internal/directorysvc/ DirectoryService: wybór trybu bazy użytkowników
  internal/dirsettings/ zapis wybranego trybu (/etc/adminaxis/directory.json)
  internal/fsutil/      zapis plików odporny na zanik prądu
  internal/ldapsys/     wdrażanie i naprawa OpenLDAP w k3s (manifesty, konfiguracja)
  internal/pgsys/       wdrażanie i naprawa PostgreSQL w k3s (manifesty, konfiguracja)
  internal/db/          połączenie z bazą, migracje schematu (internal/db/migrations), sesje
  internal/k3s/         wspólne narzędzia kubectl / k3s
  internal/pki/         wewnętrzne CA dla połączeń w klastrze (OpenLDAP, PostgreSQL)
  internal/stepca/      urząd certyfikacji firmy: certyfikat główny i pośredni, wdrożenie step-ca w k3s, wystawianie
  internal/casvc/       CertificateService (inicjalizacja urzędu, certyfikat główny)
  internal/tlscert/     certyfikat HTTPS Control Plane: samopodpisany, potem z urzędu firmy (odnawiany)
  internal/password/    hashowanie haseł (argon2id)
  internal/mail/        poczta wychodząca (SMTP: STARTTLS, TLS, bez szyfrowania), MailService
  internal/pwreset/     reset hasła przez osobę: link e-mailem (1 h), kod SMS (10 min), limity
  gen/                  wygenerowane przez `buf generate` – nie edytować
app/lib/gen/          wygenerowany klient Dart dla przyszłej aplikacji Flutter
images/openldap/      obraz OpenLDAP (Alpine), budowany przy każdym wydaniu
images/postgres/      wersja oficjalnego obrazu PostgreSQL dołączanego do wydań
images/step-ca/       wersja oficjalnego obrazu step-ca dołączanego do wydań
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
git tag v0.4.0 && git push origin v0.4.0
```

GitHub Actions (`.github/workflows/release.yml`) testuje kod, buduje binarki i obrazy OpenLDAP (`adminaxis-openldap-linux-*.tar`), dołącza obraz PostgreSQL (`adminaxis-postgres-linux-*.tar.gz`) dla linux/amd64 i linux/arm64 i publikuje je razem z `SHA256SUMS` jako GitHub Release. Z tego wydania korzysta `scripts/install.sh`; obraz trafia bezpośrednio do k3s, bez rejestru kontenerów.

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

Testy katalogu na prawdziwym OpenLDAP (potrzebny podman albo docker; w CI uruchamiane zawsze):

```bash
podman build -t localhost/adminaxis-openldap:dev images/openldap
cd backend && ADMINAXIS_TEST_LDAP_IMAGE=localhost/adminaxis-openldap:dev go test -run LDAP ./internal/directory/
```

Testy bazy danych na prawdziwym PostgreSQL (skonfigurowanym jak w k3s):

```bash
cd backend && ADMINAXIS_TEST_POSTGRES_IMAGE=$(cat ../images/postgres/source) go test -run Postgres ./internal/db/
```

Nowa zmiana struktury bazy = nowy plik w `backend/internal/db/migrations/` (kolejny numer, np. `0002_roles.sql`). Migracje uruchamiają się same przy starcie usługi; raz wykonanych plików się nie zmienia.

Po każdej zmianie plików `.proto`: `buf lint`, `buf breaking --against '.git#branch=main'`, `buf generate`.

## Uruchomienie serwera

```bash
ADMINAXIS_ADMIN_PASSWORD='twoje-haslo' ./adminaxis serve
```

- Nasłuchuje na `:8443` (HTTPS). Zmiana: `--addr`.
- Bez `--tls-cert`/`--tls-key` tworzy przy pierwszym uruchomieniu **certyfikat samopodpisany** w `~/.config/adminaxis/dev-tls/`. Gdy urząd certyfikacji firmy jest aktywny, wymienia go na certyfikat od step-ca (90 dni, odnawiany po 2/3 ważności); obok leży wtedy `ca.pem` – certyfikat główny firmy.
- Na serwerze (po `scripts/install.sh`) użytkownicy są w **wewnętrznym OpenLDAP w k3s** – `serve` czyta połączenie z `/etc/adminaxis/ldap.json` (`--ldap-config`), które tworzy instalator (`adminaxis ldap deploy`: tworzy OpenLDAP, jeśli go nie ma, aktualizuje po zmianie wersji, a działającego nie rusza).
- Bez tej konfiguracji (praca deweloperska) użytkownicy są **w pamięci** i znikają po restarcie. Konto 0 ma login `admin` (zmiana: `--admin-user`). Bez zmiennej `ADMINAXIS_ADMIN_PASSWORD` hasło jest losowane i wypisywane raz w terminalu.
- `--debug` loguje każde wywołanie API.
- `GET /healthz` zwraca `ok` – sprawdzenie, czy proces działa (dla systemd/monitoringu; to nie jest część API).

## CLI i konsola

CLI to cienki klient tego samego API – nie ma własnej logiki.

**Konsola:** `adminaxis` uruchomione bez argumentów w terminalu otwiera konsolę. Jeśli nie ma ważnej sesji, najpierw pyta o login i hasło; potem przyjmuje te same polecenia bez przedrostka:

```
$ adminaxis
AdminAxis – konsola. Wpisz help, aby zobaczyć polecenia; exit albo Ctrl+D kończy.
Logowanie do https://localhost:8443
Login [admin]:
Hasło dla admin:
Zalogowano jako admin. Sesja ważna do 2026-12-18 03:12.
adminaxis> users list
LOGIN  NAZWA                    E-MAIL  UTWORZONO
admin  Konto 0 (administrator)  -       2026-12-17 15:12
adminaxis> exit
```

- **Tab** uzupełnia polecenia, opcje, nazwy ról i loginy (dwa razy Tab – lista możliwości), **strzałki** przewijają historię (zapisywaną w `~/.config/adminaxis/history`, bez haseł).
- **`?`** jak na przełącznikach: `?` – polecenia bieżącego poziomu, `users ?` – co dalej, `ro?` – co zaczyna się od „ro” (potem Enter).
- **Poziomy** jak na przełącznikach sieciowych: `users` przechodzi do `adminaxis(users)>`, gdzie wystarczy `list` albo `show jan`; `exit` wraca poziom wyżej, `end` na najwyższy poziom. Pełne polecenia działają z każdego poziomu.
- **Widoczność:** przed zalogowaniem konsola zna tylko `login`, `help`, `exit`; po zalogowaniu pokazuje i wykonuje tylko polecenia dozwolone dla Twoich ról (uprawnienia i tak sprawdza serwer).
- **Ctrl+C** czyści bieżącą linię albo przerywa działające polecenie, **Ctrl+D** lub `exit` na najwyższym poziomie zamyka konsolę.
- Konsola to tylko inny sposób wpisywania tych samych poleceń: każda linia jest wykonywana dokładnie tak, jak `adminaxis <linia>`. `serve` nie jest dostępne w konsoli.
- Na serwerze AdminAxis uruchamiają tylko konta z lokalnej grupy `adminaxis` (i root): program ma uprawnienia `root:adminaxis 0750`, a `/usr/bin/adminaxis` wyjaśnia pozostałym, jak uzyskać dostęp.
- Grupa daje program, logowanie daje narzędzia: `ldap`/`db` `status` i `logs` – po zalogowaniu z uprawnieniem `system.view`; naprawy (`repair`, `ldap reset-admin-password`) – na serwerze po zalogowaniu kontem 0 (przez regułę w `/etc/sudoers.d/adminaxis`, którą kopia działająca jako root weryfikuje w Control Plane). Awaryjnie, bez logowania: `sudo adminaxis …`.
- Konsola to narzędzie administratora; funkcje do codziennej pracy będą projektowane pod panel, ale każdą operację da się wykonać także z CLI.

**Polecenia jednorazowe** (skrypty, automatyzacja) działają jak dotąd:

```bash
adminaxis login                     # pyta o hasło; domyślnie https://localhost:8443, login admin
adminaxis login --server https://panel.lan:8443 --ca-cert ca.pem -u admin
adminaxis whoami
adminaxis directory-services status          # wybrany tryb bazy użytkowników
adminaxis directory-services setup internal  # pierwszy krok konfiguracji: tryb 1 (wewnętrzny OpenLDAP)
adminaxis directory-services setup ad --address DC01.firma.lan \
  --base "OU=Biuro,DC=firma,DC=lan" --bind-user svc-adminaxis --ca-cert firma-ca.crt
                                    # albo tryb 2: Active Directory (opis: docs/INSTALACJA.md)
adminaxis users list
adminaxis users create --given-name Jan --surname Kowalski --email jan@firma.pl --role AAAdmin   # login według wzorca
adminaxis users set-roles jan       # odebranie ról: konto widoczne, bez logowania
adminaxis users edit jan --title Księgowy    # zmiana danych osoby
adminaxis users send-reset-link jan # link e-mailem: osoba sama ustawia nowe hasło (ważny 1 h)
adminaxis users reset-password jan  # hasło stałe, wpisuje je sama osoba (stoi obok)
adminaxis mail set --host smtp.firma.pl --from adminaxis@firma.pl --panel-url https://ADRES-SERWERA:8443   # konto 0
adminaxis password-reset sms jan    # bez logowania: kod SMS na komórkę z danych konta, potem nowe hasło
adminaxis users disable jan         # wyłączenie; usunięcie: users remove jan (tylko wyłączone)
adminaxis profile show              # moje konto; profile set-mobile, profile password
adminaxis profile request --surname Kowalska   # zgłoszenie zmiany; zatwierdza: users approve NR
adminaxis roles list                # role (SuperAdmin, AAAdmin i własne)
adminaxis roles permissions         # uprawnienia do wyboru, według modułów
adminaxis roles create AARegistrar --description "Sekretariat" --permission users.view,users.create
adminaxis logout
adminaxis help                      # lista poleceń
```

**Baza użytkowników i role:** po instalacji AdminAxis jest nieskonfigurowany – loguje się tylko konto 0, a pierwszym krokiem jest wybór trybu (1: wewnętrzny OpenLDAP; 2: Active Directory – zarządzanie kontami po skrypcie `scripts/ad-delegation.ps1`; 3: zewnętrzny OpenLDAP – wkrótce). Logować może się konto 0 i każdy, kto ma rolę AdminAxis.

**Uprawnienia (RBAC):** moduł → uprawnienie (w kodzie, `backend/internal/rbac`) → rola (w bazie danych, edytowalna). Rola to nazwa `AA…` i zestaw uprawnień; osoba ma rolę, gdy należy do grupy katalogu o tej nazwie, a jej uprawnienia to suma uprawnień jej ról. Role wbudowane: **SuperAdmin** (tylko konto 0; także wybór trybu bazy i rola AAAdmin) i **`AAAdmin`** (wszystkie uprawnienia; zmienia ją i nadaje tylko SuperAdmin). Nikt nie nada ani nie odbierze roli, która ma uprawnienia, jakich sam nie ma. Grupa `AA…` bez definicji roli nic nie daje (lista kont pokazuje ostrzeżenie). Szczegóły: `docs/architektura/plan-backendu.md`, sekcja 7 (dokumenty projektu).

W skryptach i potokach samo `adminaxis` nie otwiera konsoli, tylko wypisuje pomoc; konsolę można wymusić poleceniem `adminaxis console` (wtedy czyta polecenia ze standardowego wejścia).

Sesja jest zapisywana w `~/.config/adminaxis/cli.json` (uprawnienia 600).
Na tej samej maszynie co serwer `login` sam ufa certyfikatowi serwera (a z aktywnym urzędem certyfikacji – certyfikatowi głównemu firmy, `ca.pem` obok).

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

# Pierwszy krok: wybór bazy użytkowników (tryb 1, raz). Do tego czasu
# UserService odpowiada failed_precondition, a logować może się tylko konto 0.
curl --cacert $CA -X POST $URL/adminaxis.v1.DirectoryService/ConfigureDirectory \
  -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" -d '{"internal":{}}'

# Nowy użytkownik z rolą (uprawnienie users.create); bez "roles" konto nie może się logować
curl --cacert $CA -X POST $URL/adminaxis.v1.UserService/CreateUser \
  -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" \
  -d '{"username":"jan","displayName":"Jan Kowalski","password":"co-najmniej-12-znakow","roles":["AAAdmin"]}'

# Zmiana ról (pusta lista = odebranie; otwarta sesja kończy się od razu)
curl --cacert $CA -X POST $URL/adminaxis.v1.UserService/UpdateUserRoles \
  -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" \
  -d '{"username":"jan","roles":[]}'

# Własna rola i lista ról (uprawnienia roles.manage / roles.view)
curl --cacert $CA -X POST $URL/adminaxis.v1.RoleService/CreateRole \
  -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" \
  -d '{"role":{"name":"AARegistrar","description":"Sekretariat","permissions":["users.view","users.create"]}}'
curl --cacert $CA -X POST $URL/adminaxis.v1.RoleService/ListRoles \
  -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" -d '{}'

# Wylogowanie
curl --cacert $CA -X POST $URL/adminaxis.v1.AuthService/Logout \
  -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" -d '{}'
```

## Autoryzacja (rozwiązanie tymczasowe)

- Hasła: argon2id (64 MiB, 3 przebiegi, 4 wątki).
- Sesja: losowy 256-bitowy token; w bazie PostgreSQL trzymany jest tylko jego skrót SHA-256, więc sesje przetrwają restart usługi i serwera. Ważność 12 h (`--session-ttl`). Bez bazy (praca deweloperska) sesje są w pamięci.
- Token przyjmowany z nagłówka `Authorization: Bearer` (CLI) albo z ciasteczka `adminaxis_session` (`HttpOnly`, `Secure`, `SameSite=Strict`) dla panelu webowego.
- Interceptor sprawdza każde wywołanie, zanim serwer odczyta treść żądania. Bez sesji: `unauthenticated`; bez wymaganego uprawnienia (tabela `Policy` w `backend/internal/server/server.go`): `permission_denied`. `ConfigureDirectory` – tylko SuperAdmin. Przy każdym wywołaniu grupy są czytane z katalogu na nowo, a definicje ról z pamięci podręcznej odświeżanej po każdej zmianie, więc odebranie albo usunięcie roli działa natychmiast. Nowa metoda domyślnie wymaga sesji – publiczne są tylko `Login` i metody `PasswordResetService` potrzebne osobie bez hasła (link, kod SMS); każda z nich ma własne limity.
- `Login` i `WhoAmI` zwracają listę uprawnień, żeby klienci mogli ukryć niedostępne funkcje (to wygoda – serwer sprawdza każde wywołanie).

## Panel webowy

Panel (Flutter, web) jest wbudowany w binarkę i dostępny pod tym samym adresem co API: `https://ADRES-SERWERA:8443/`. Nie pobiera niczego spoza serwera (CanvasKit i czcionki są w binarce; nagłówek `Content-Security-Policy` blokuje inne adresy). Sesja to ciasteczko `adminaxis_session` ustawiane przez `Login`.

Zakres (v0.13): logowanie, wymuszona zmiana hasła tymczasowego, menu, **Moje konto** (dane, komórka, hasło, zgłoszenia zmian). Widoczność sekcji według uprawnień; serwer i tak sprawdza każde wywołanie.

```bash
scripts/build-panel.sh        # wymaga flutter w PATH; potem zwykłe go build
cd app && flutter analyze && flutter test
```

Bez `scripts/build-panel.sh` binarka działa normalnie, a pod adresem panelu jest tylko krótka informacja, że ta kompilacja go nie zawiera. Workflow wydania buduje panel zawsze.

