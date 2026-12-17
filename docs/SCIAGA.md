# AdminAxis – ściąga do testowania

Polecenia do sprawdzenia, jak działa zainstalowana wersja (v0.5.0). Wszystko wpisujesz w VM, na swoim koncie (np. `TWOJ-LOGIN`). `sudo` jest potrzebne tylko tam, gdzie je widać.

## 0. Hasło konta 0 (admin)

Plik z hasłem **już istnieje** – instalator zapisał je przy pierwszej instalacji:

```bash
sudo grep ADMINAXIS_ADMIN_PASSWORD /etc/adminaxis/adminaxis.env
```

- Plik może czytać tylko root (prawa `600`) i tak ma zostać – nie kopiuj hasła do zwykłych plików.
- To jest hasło **z instalacji**. Jeśli zmienisz je poleceniem `ldap reset-admin-password` (punkt 6), plik dalej pokazuje stare hasło.
- Zapomniałeś hasła? `sudo adminaxis ldap reset-admin-password` ustawia nowe.

## 1. Aktualizacja do najnowszej wersji

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | sudo bash
adminaxis version
```

Konta i hasła zostają.

## 2. Konsola

```bash
adminaxis
```

Login: Enter (= `admin`), potem hasło z punktu 0. W konsoli:

| Polecenie | Co robi |
|---|---|
| `help` | lista poleceń; `help users`, `users create --help` – szczegóły |
| Tab | podpowiada polecenia i opcje |
| strzałka w górę | poprzednie polecenia |
| `whoami` | kto jest zalogowany i z jakimi rolami |
| `login -u jan` | przelogowanie na inne konto |
| `logout` | wylogowanie |
| `exit` albo Ctrl+D | wyjście z konsoli |

## 3. Pierwszy krok: wybór bazy użytkowników

Po instalacji (i po aktualizacji z wersji < 0.4.0) AdminAxis jest **nieskonfigurowany**.

```
directory status            # pokaże: nieskonfigurowana
users list                  # błąd: baza nie jest skonfigurowana – tak ma być
directory setup internal    # tryb 1 – wewnętrzny OpenLDAP (wybór jest jednorazowy!)
directory status            # tryb 1, data wyboru, dostępne role
```

## 4. Konta i role

```
users create jan --name "Jan Kowalski" --email jan@firma.pl --role AASuper
users create ewa --name "Ewa Nowak"          # bez roli: widoczna, ale nie zaloguje się
users list                                    # kolumna ROLE
users set-roles ewa AASuper                   # nadanie roli
users set-roles ewa                           # odebranie wszystkich ról
```

Hasło nowego konta wpisujesz dwa razy (minimum 12 znaków).

## 5. Scenariusze do sprawdzenia

| Sprawdź | Jak | Oczekiwany wynik |
|---|---|---|
| Konto bez roli nie loguje się | `users create ewa` (bez `--role`), potem `login -u ewa` | „to konto nie ma żadnej roli AdminAxis” |
| Rola daje dostęp | jako admin `users set-roles ewa AASuper`, potem `login -u ewa`, `users list` | logowanie i lista działają |
| Odebranie roli działa od razu | w **drugim oknie** zaloguj się jako `ewa`; w pierwszym (admin) `users set-roles ewa`; w drugim `users list` | „sesja wygasła albo jest nieważna” |
| Konta 0 nie da się „zdegradować” | `users set-roles admin` | błąd: konto 0 ma zawsze wszystkie uprawnienia |
| Tryb wybiera się raz | `directory setup internal` drugi raz | błąd: baza już skonfigurowana |
| Walidacja | `users create Jan`, `users create ola --role AAMagic`, krótkie hasło | czytelne błędy po polsku |
| Restart serwera | `sudo systemctl restart adminaxis`, potem `whoami` | sesja działa dalej (sesje są w bazie danych), tryb zapamiętany |
| Restart całej VM | `sudo reboot`, po ~30 s `adminaxis`, `users list` | konta i role są |

## 6. OpenLDAP (polecenia serwisowe, wymagają sudo)

```bash
sudo adminaxis ldap status                 # stan kontenera, konto 0
sudo adminaxis ldap logs --tail 50         # logi OpenLDAP
sudo adminaxis ldap repair                 # naprawa / ponowne wdrożenie, dane zostają
sudo adminaxis ldap reset-admin-password   # nowe hasło konta 0
```

Test awarii (dane powinny przetrwać):

```bash
sudo k3s kubectl -n adminaxis-system delete statefulset openldap
adminaxis users list                       # błąd: katalog niedostępny
sudo adminaxis ldap repair
adminaxis users list                       # wszystko wraca
```

## 6a. Baza danych PostgreSQL (wymagają sudo)

```bash
sudo adminaxis db status                   # stan, szyfrowane połączenie, wersja schematu, aktywne sesje
sudo adminaxis db logs --tail 50           # logi PostgreSQL
sudo adminaxis db repair                   # naprawa, dane zostają
```

Test: sesja przetrwa restart. Zaloguj się (`adminaxis login`), potem `sudo systemctl restart adminaxis` albo nawet `sudo reboot` – po chwili `adminaxis whoami` działa bez ponownego logowania.

Test awarii bazy:

```bash
sudo k3s kubectl -n adminaxis-system delete statefulset postgres
adminaxis whoami                           # błąd: baza danych nie odpowiada
sudo adminaxis db repair
adminaxis whoami                           # działa, sesja została
```

## 7. Usługa i klaster

```bash
systemctl status adminaxis                 # usługa Control Plane
sudo journalctl -u adminaxis -n 50         # jej logi
sudo k3s kubectl get nodes                 # STATUS: Ready
sudo k3s kubectl -n adminaxis-system get pods,pvc
sudo firewall-cmd --list-all               # z sieci dostępne powinny być tylko ssh (22) i 8443
```

## 8. Z innego komputera w LAN (opcjonalnie)

Na swoim komputerze (Linux), z binarką `adminaxis` pobraną z GitHub Releases:

```bash
scp TWOJ-LOGIN@ADRES-SERWERA:/var/lib/adminaxis/tls/cert.pem adminaxis-ca.pem
adminaxis login --server https://ADRES-SERWERA:8443 --ca-cert adminaxis-ca.pem
adminaxis users list
```

## 9. Od zera

Wszystko usunąć (AdminAxis, OpenLDAP, konta; k3s zostaje) i zainstalować na nowo – np. żeby jeszcze raz przejść „pierwszy krok”:

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | sudo bash -s -- --uninstall
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | sudo bash
```

Nowe hasło admina pokaże instalator na końcu (i będzie w pliku z punktu 0).
