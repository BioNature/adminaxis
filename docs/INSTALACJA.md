# Instalacja AdminAxis – jeden węzeł w maszynie wirtualnej (Proxmox)

Instrukcja dla osoby, która zna Proxmoxa z poziomu GUI. Maszynę wirtualną (VM) tworzysz i instalujesz w niej system tak jak każdą inną (punkt 2). AdminAxis instalujesz w niej **jednym poleceniem** (punkt 3). Instalator pobiera AdminAxis z GitHuba, instaluje wszystko, czego potrzebuje, i na końcu sprawdza, czy działa.

**Na hoście Proxmox nic nie trzeba zmieniać** – żadnych modułów jądra ani ręcznej konfiguracji. Wszystko dzieje się wewnątrz VM.

> **Stan projektu (grudzień 2026):** instalujesz rdzeń – klaster k3s, Control Plane z API, wewnętrzny OpenLDAP z kontem 0 (`admin`) i bazę PostgreSQL. Konta osób mogą być w wewnętrznym katalogu albo w Active Directory. Administracja odbywa się poleceniem `adminaxis` w terminalu; **panel webowy** (`https://ADRES:8443/`) ma na razie logowanie, „Moje konto” oraz „Użytkownicy”: listę kont z zakładaniem, zmianą danych, resetem hasła (link e-mailem lub hasło stałe), wyłączaniem i usuwaniem kont oraz nadawaniem ról, a także wybór źródła kont (w tym podłączenie Active Directory). step-ca i moduły dojdą w kolejnych wersjach.

---

## 1. Co zostanie zainstalowane

```
Serwer Proxmox (host) – bez zmian
└── VM „adminaxis” (Rocky Linux 9)
    ├── k3s – jednowęzłowy Kubernetes (port 6443, tylko lokalnie; wbudowany router HTTP Traefik wyłączony)
    │   ├── OpenLDAP – wewnętrzny katalog użytkowników z kontem 0 (tylko wewnątrz VM)
    │   ├── PostgreSQL – baza danych AdminAxis: sesje, później role i dane modułów (tylko wewnątrz VM)
    │   ├── step-ca – urząd certyfikacji firmy (po inicjalizacji przez konto 0)
    │   └── moduły (np. kontener skryptu SMS)
    └── usługa systemd „adminaxis” – Control Plane (API na porcie 8443, HTTPS)
```

- **k3s** to lekki Kubernetes. AdminAxis od początku działa na nim, żeby później nie przenosić usług pod działającą firmą.
- **Control Plane** to jeden plik `adminaxis` uruchamiany przez systemd **obok** k3s, nie w nim – bo to on będzie instalował i naprawiał k3s.
- **Baza danych PostgreSQL** powstaje przy każdej instalacji. Na razie trzyma sesje logowania (restart AdminAxis albo całej VM nikogo nie wylogowuje); później role, uprawnienia i dane modułów.
- **Wewnętrzny OpenLDAP** powstaje przy każdej instalacji. Są w nim konta użytkowników i **konto 0** (`admin`) – pierwszy administrator. Można zamiast tego dołączyć Active Directory (tryb 2; zewnętrzny LDAP wkrótce), ale konto 0 zawsze zostaje w wewnętrznym katalogu, więc awaria AD nie odetnie dostępu do AdminAxis.

> Kontenery LXC nie są obsługiwane – k3s wymagałby w nich zmian w jądrze i konfiguracji hosta Proxmox. Instalator uruchomiony w kontenerze zatrzyma się z komunikatem.

## 2. Przygotowanie maszyny wirtualnej

### 2.1. Parametry VM

| | Minimum | Zalecane |
|---|---|---|
| System | Rocky Linux 9, AlmaLinux 9, RHEL 9, Debian 12, Ubuntu 22.04/24.04 | **Rocky Linux 9 – Minimal** |
| CPU | 2 rdzenie | 2–4, typ **host** |
| RAM | 2 GB | **4 GB** |
| Dysk | 10 GB | **32 GB** |
| Sieć | dostęp do internetu w trakcie instalacji | **stały adres IP** (albo rezerwacja DHCP) |

### 2.2. Utworzenie VM w Proxmoxie

1. **Obraz systemu:** węzeł → `local` → **ISO Images → Download from URL**, adres:
   `https://download.rockylinux.org/pub/rocky/9/isos/x86_64/Rocky-9-latest-x86_64-minimal.iso` → **Query URL** → **Download**.
2. **Create VM** (prawy górny róg):

   | Zakładka | Ustawienie |
   |---|---|
   | General | Name: `adminaxis` |
   | OS | ISO image: `Rocky-9-latest-x86_64-minimal.iso`, Type: Linux |
   | System | zaznacz **Qemu Agent**, resztę zostaw |
   | Disks | Disk size: **32**, Bus: SCSI (VirtIO SCSI single), zaznacz **Discard** |
   | CPU | Cores: **2**, Type: **host** |
   | Memory | **4096** MB |
   | Network | Bridge: `vmbr0`, Model: VirtIO |
   | Confirm | zaznacz **Start after created** → **Finish** |

### 2.3. Instalacja systemu (Rocky Linux 9)

VM → **Console**, wybierz **Install Rocky Linux 9**, potem w instalatorze:

| Pozycja | Ustawienie |
|---|---|
| Language | dowolny (np. Polski) |
| Installation Destination | zaznacz dysk → **Done** (podział automatyczny) |
| Software Selection | **Minimal Install** |
| Network & Host Name | włącz kartę (**ON**), Host Name: `adminaxis` → **Apply**; najlepiej ustaw stały adres: **Configure → IPv4 Settings → Manual** |
| Root Password | ustaw hasło (zapisz je – przyda się w awarii); **nie** zaznaczaj „Allow root SSH login with password” |
| User Creation | utwórz swoje konto (np. `jan`) z hasłem i zaznacz **Make this user administrator** – trafi do grupy `wheel` i będzie mógł używać `sudo` |

**Begin Installation**, po zakończeniu **Reboot System**. Adres IP VM zobaczysz po zalogowaniu poleceniem `ip -4 addr` (albo w Proxmoxie: VM → **Summary → IPs**, gdy działa agent QEMU).

> Debian 12 też działa: z instalatora `netinst` wybierz tylko **SSH server** i **standard system utilities** (bez środowiska graficznego). Jeśli przy pytaniu o hasło roota zostawisz je **puste**, utworzone konto dostanie `sudo` automatycznie (grupa `sudo` zamiast `wheel`).

## 3. Instalacja AdminAxis

### Krok 1 – połącz się z VM przez SSH

Z własnego komputera (Windows: PowerShell, macOS/Linux: Terminal):

```bash
ssh jan@ADRES_IP_VM
```

(`jan` zamień na nazwę konta utworzonego w punkcie 2.3.)

> Konsola Proxmoxa (noVNC) też działa, ale nie da się do niej wygodnie wklejać tekstu – SSH jest wygodniejsze.
>
> Pracujesz na koncie z grupy `wheel`, a nie jako root. Polecenia wymagające uprawnień administratora poprzedzasz `sudo` (zapyta o **Twoje** hasło).
>
> AdminAxis na serwerze mogą uruchamiać **tylko konta z grupy `adminaxis`** (i root przez `sudo`). Instalator zakłada tę grupę i dopisuje do niej Twoje konto – **po instalacji wyloguj się i zaloguj ponownie**, żeby sesja ją widziała. Inne konto: `sudo usermod -aG adminaxis LOGIN`. Konto spoza grupy dostanie komunikat „brak dostępu”.

### Krok 2 – uruchom instalator

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | sudo bash
```

`sudo` zapyta o Twoje hasło – instalator potrzebuje uprawnień administratora, bo instaluje pakiety, k3s i usługę systemową.

> Wolisz przejrzeć skrypt przed uruchomieniem? `curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh -o install.sh`, potem `less install.sh` (wyjście: `q`) i `sudo bash install.sh`.

Instalator działa sam, zwykle 1–3 minuty (zależnie od łącza):

```
[1] Sprawdzanie systemu              ← system, RAM, dysk, porty
[2] Instalowanie pakietów            ← m.in. agent QEMU dla Proxmoxa
[3] Instalowanie k3s (jeden węzeł)   ← na Rocky także polityki SELinux dla k3s
[4] Pobieranie AdminAxis             ← z GitHub Releases, ze sprawdzeniem sumy SHA-256
[5] Konfigurowanie usługi adminaxis
[6] Zapora sieciowa                  ← otwiera port 8443
[7] Sprawdzanie działania
```

### Krok 3 – zapisz dane logowania

Na końcu zobaczysz:

```
==========================================================
 AdminAxis zainstalowany
==========================================================

  Adres API:     https://ADRES-SERWERA:8443
  Login:         admin
  Hasło:         (losowe, 24 znaki)
  Certyfikat:    /var/lib/adminaxis/tls/cert.pem
  SHA-256:       A5:E5:E9:…
```

**Zapisz hasło w menedżerze haseł.** Gdybyś je zgubił, odczytasz je w VM:

```bash
sudo grep PASSWORD /etc/adminaxis/adminaxis.env
```

### Krok 4 – zaloguj się i wybierz bazę użytkowników

Wyloguj się z VM i zaloguj ponownie (grupa `adminaxis` z instalacji). Potem na swoim koncie (bez `sudo`) wpisz samo:

```bash
adminaxis
```

Otworzy się **konsola AdminAxis**. Za pierwszym razem zapyta o login (Enter = `admin`) i hasło z kroku 3. Zaraz po instalacji AdminAxis jest **nieskonfigurowany**: może się logować tylko konto 0, a pierwszym krokiem jest wybór bazy użytkowników.

| Tryb | Kiedy | Polecenie |
|---|---|---|
| 1. wewnętrzna baza OpenLDAP | **start od zera** – firma nie ma katalogu użytkowników | `directory-services setup internal` |
| 2. konto 0 + Active Directory | dołączenie do istniejącej domeny Windows | `directory-services setup ad …` (niżej) |
| 3. konto 0 + zewnętrzny OpenLDAP | dołączenie do istniejącego katalogu Linux | wkrótce |

Wyboru dokonuje się **raz**. Konto 0 działa zawsze, w każdym trybie. Przykład dla trybu 1:

```
Zalogowano jako admin. Sesja ważna do 2026-12-18 03:12.

Baza użytkowników nie jest jeszcze skonfigurowana.
adminaxis> directory-services setup internal
Wybrano tryb 1 – wewnętrzna baza OpenLDAP.
adminaxis> users create jan --given-name Jan --surname Kowalski --email jan@firma.pl --role AAAdmin
Nowe hasło dla jan:
Powtórz hasło:
Utworzono konto jan, role: AAAdmin
adminaxis> users list
LOGIN  NAZWA                    E-MAIL  ROLE                  UTWORZONO
admin  Konto 0 (administrator)  -       SuperAdmin (konto 0)  2026-12-17 15:12
jan    Jan Kowalski             -       AAAdmin               2026-12-17 15:14
adminaxis> exit
```

### Tryb 2 – Active Directory

AdminAxis łączy się z AD przez **LDAPS** (port 636). Gdy kontroler nie ma jeszcze certyfikatu, można wybrać **zwykły LDAP bez szyfrowania** (port 389) – opis niżej, „Kontroler bez certyfikatu”. Domyślnie tylko **czyta** katalog; po nadaniu uprawnień skryptem `scripts/ad-delegation.ps1` (punkt 5 niżej) zarządza też kontami – ale tylko w gałęzi startowej.

**Co przygotowuje administrator domeny:**

1. **Konto serwisowe**, np. `svc-adminaxis` – zwykły użytkownik domeny, bez żadnych grup administracyjnych, z hasłem bez wygasania. AdminAxis loguje się nim tylko po to, żeby wyszukiwać osoby i grupy.
2. **Gałąź startową** (OU), np. `OU=Biuro,OU=Firma,DC=firma,DC=lan`. AdminAxis widzi wyłącznie konta i grupy w niej i niżej – wszystko powyżej (np. zarząd, administratorzy domeny) jest dla niego niewidoczne.
3. **Grupy ról** w gałęzi startowej, nazwane jak role AdminAxis (liczy się nazwa „sprzed Windows 2000”, czyli `sAMAccountName`), np. `AAAdmin`. Do grupy można dodać osoby albo inne grupy – członkostwo zagnieżdżone też się liczy.
4. **Certyfikat CA**, które wystawiło certyfikat kontrolera (LDAPS). Przy AD CS (PowerShell na kontrolerze, jako administrator):
   ```powershell
   certutil -ca.cert C:\firma-ca.cer
   certutil -encode C:\firma-ca.cer C:\firma-ca.crt
   ```
   Plik `firma-ca.crt` skopiuj na serwer AdminAxis. (Panel i konsola przyjmują też sam plik `firma-ca.cer` – format DER – bez kroku z `-encode`.)
5. **(Opcjonalnie) prawo do zarządzania kontami.** Żeby zakładać, zmieniać, wyłączać i usuwać konta oraz resetować hasła z AdminAxis, uruchom na kontrolerze (PowerShell jako administrator domeny) skrypt z repozytorium:
   ```powershell
   .d-delegation.ps1 -BaseDN "OU=Biuro,OU=Firma,DC=firma,DC=lan" -ServiceAccount svc-adminaxis
   ```
   Skrypt daje kontu serwisowemu prawa **tylko w gałęzi startowej** (zakładanie i usuwanie kont, zmiana ich danych i stanu, reset hasła, członkostwo w grupach gałęzi) i zakłada brakującą grupę `AAAdmin`. Konto serwisowe nadal nie należy do żadnej grupy administracyjnej. Konta chronione przez AD (administratorzy domeny) i tak są poza zasięgiem. Odebranie praw: ten sam skrypt z `-Remove`. Wynik widać w `directory-services status` („Zapis kont: tak”).

**Podłączenie w panelu** (jako konto 0): kafelek **Użytkownicy** → zakładka **Źródło kont** → „Podłącz Active Directory” → wypełnij adres kontrolera, nazwę z certyfikatu, plik certyfikatu CA (przycisk „Wybierz plik”), konto serwisowe i gałąź startową → **Sprawdź połączenie**. Test niczego nie zapisuje; pokazuje liczbę kont w gałęzi, czy AdminAxis może zapisywać konta i które grupy ról są w AD. Dopiero potem **Zapisz i włącz** (wybór trybu jest jednorazowy). Ten sam kafelek pokazuje później stan połączenia i pozwala zmienić ustawienia (np. nowe hasło konta serwisowego; puste pole hasła i brak nowego pliku CA zostawiają zapisane).

**Podłączenie w konsoli** (jako konto 0):

```
adminaxis> directory-services setup ad --address DC01.firma.lan --base "OU=Biuro,OU=Firma,DC=firma,DC=lan" --bind-user svc-adminaxis --ca-cert firma-ca.crt
Hasło konta svc-adminaxis (Enter = bez zmian):
Podłączono Active Directory (tryb 2). Konto 0 (admin) działa dalej.
Połączenie:        OK, kont w gałęzi startowej: 8
Grupy ról w AD:    AAAdmin
Grupy AA… bez definicji roli (nic nie dają): AAUser – rola: roles create NAZWA
```

- `--test` tylko sprawdza połączenie i pokazuje wynik – niczego nie zapisuje; to samo polecenie bez `--test` zapisuje.
- `--address`: najlepiej **nazwa DNS** kontrolera (np. `DC01.firma.lan`) – zgadza się z certyfikatem i przeżyje zmianę IP. Warunek: serwer AdminAxis musi tę nazwę rozwiązywać (jako DNS ma ustawiony kontroler domeny albo inny serwer, który zna strefę `firma.lan`); sprawdzisz to na serwerze poleceniem `getent hosts DC01.firma.lan`. Można podać IP – wtedy `--server-name` z nazwą z certyfikatu kontrolera jest potrzebne (certyfikaty kontrolerów zwykle nie zawierają IP).
- `--bind-user`: sam login (`svc-adminaxis`) wystarczy – domenę AdminAxis bierze z części `DC=` gałęzi startowej (`DC=firma,DC=lan` → `svc-adminaxis@firma.lan`). Można też podać pełne `login@domena`.
- `directory-services status` (i kafelek **Użytkownicy** w panelu) pokazuje „Ostatnie udane połączenie”: kiedy AdminAxis ostatnio połączył się z AD zapisanymi ustawieniami (od uruchomienia serwera). Osobnej synchronizacji nie ma – AdminAxis czyta AD na bieżąco, a członkostwo w grupach odświeża co najwyżej co minutę.
- **Przed zapisaniem** AdminAxis sprawdza certyfikat, konto serwisowe i gałąź startową, a w razie problemu mówi wprost, co poprawić (np. „certyfikat jest wystawiony na DC01.firma.lan, a nie na …”).
- Hasło konta serwisowego jest zapisywane w pliku dostępnym tylko dla roota i nigdy nie trafia do logów. Gdy zmienisz je w AD, uruchom `directory-services setup ad …` jeszcze raz z nowym hasłem (pominięte `--ca-cert` zostawia zapisany certyfikat).

**Kontroler bez certyfikatu – LDAP bez szyfrowania.** Świeży kontroler domeny bez usługi certyfikatów (AD CS) nie ma certyfikatu, więc LDAPS na nim nie działa. Wtedy w formularzu zaznacz „Kontroler nie ma certyfikatu – połącz bez szyfrowania (LDAP)” (w konsoli: `--plain-ldap`); kroku z certyfikatem CA nie ma, port domyślny to 389. Skutki:

- hasło konta serwisowego i hasła osób przy logowaniu idą przez sieć **jawnym tekstem** – każdy, kto podsłuchuje sieć między AdminAxis a kontrolerem, może je odczytać;
- domena nie przyjmuje haseł przez takie połączenie: **zakładanie kont, ustawianie haseł (link, kod SMS, hasło stałe) i zmiana własnego hasła w AdminAxis nie działają** (zmiany danych, wyłączanie, usuwanie i role – działają). Osoba z hasłem do zmiany zmienia je w Windows (Ctrl+Alt+Del);
- kafelek **Użytkownicy** w menu ma pomarańczowy znak ostrzeżenia, a „Źródło kont” i `directory-services status` pokazują ostrzeżenie;
- kontroler z wymaganym podpisywaniem LDAP (domyślne na nowych kontrolerach Windows Server 2025) odrzuci takie połączenie – test powie to wprost.

To rozwiązanie przejściowe: gdy kontroler dostanie certyfikat, odznacz pole (albo uruchom `setup ad` bez `--plain-ldap`) – AdminAxis wróci na LDAPS.

**Logowanie i role w trybie 2:**

- Login to sama nazwa z AD (`jan.kowalski`), bez domeny (`FIRMA\jan` i `jan@firma.lan` nie zadziałają). Hasło sprawdza AD.
- `admin` jest zawsze kontem 0 – konto `admin` z AD nie może się zalogować.
- Rola działa, gdy jest **zdefiniowana** w AdminAxis (`roles create`) **i** w gałęzi startowej istnieje grupa o tej nazwie. `roles list` pokazuje rolę bez grupy jako „brak grupy w katalogu!”, a `directory-services status` – grupy `AA…` bez definicji roli.
- Zmiana grup w AD dociera do zalogowanych osób w ciągu **najwyżej minuty**; odebranie ostatniej roli albo wyłączenie konta kończy sesję.
- Konta wyłączone i zablokowane dostają czytelny komunikat. Przy haśle tymczasowym (ustawionym przez administratora albo „zmień hasło przy następnym logowaniu” w AD) konsola od razu prosi o nowe hasło – zmiana trafia do domeny i podlega jej zasadom haseł.
- Zarządzanie kontami (`users create/edit/reset-password/disable/enable/remove`, `users set-roles`) działa po uruchomieniu skryptu delegacji (punkt 5); bez niego AdminAxis tylko czyta i podpowiada, co zrobić.
- **Gdy AD nie odpowiada** (kontroler wyłączony, awaria sieci):
  - nikt nie jest wylogowywany – sesje czekają, a po powrocie kontrolera (AdminAxis sprawdza go co 5 s) wszyscy pracują dalej bez ponownego logowania;
  - zalogowani przez najwyżej minutę pracują normalnie, potem dostają odpowiedź „katalog zewnętrzny (Active Directory) nie odpowiada” – od razu, bez czekania;
  - nowe logowania osób z AD są niemożliwe (hasło sprawdza AD);
  - konto 0 działa w pełni: widzi role (grupy i liczba osób jako „?”) i siebie, a `directory-services status` pokazuje przyczynę, np. „kontroler nie odpowiada (wyłączony, zły adres albo blokuje zapora)”.

Na koniec sprawdź klaster:

```bash
sudo k3s kubectl get nodes    # STATUS powinien być „Ready”
```

Gotowe.

### Zarządzanie kontami

Działa w trybie 1 (wewnętrzny OpenLDAP) i w trybie 2 (AD, po skrypcie delegacji). Każde polecenie wymaga osobnego uprawnienia, które można dać własnej roli.

| Polecenie | Co robi | Uprawnienie |
|---|---|---|
| `users create [LOGIN] --given-name Jan --surname Kowalski --email jan@firma.pl [--ou Ludzie]` | zakłada konto (imię, nazwisko i e-mail obowiązkowe; bez LOGIN – według wzorca loginów); w AD w gałęzi startowej albo w jej jednostce (`users ous`) | `users.create` |
| `users suggest-login Jan Kowalski` | wolny login według wzorca (w AD sprawdzany w całej domenie; zajęty dostaje numer) | `users.create` |
| `directory-services login-pattern [--order given\|surname] [--given-letters N] [--surname-letters N] [--separator .] [--digits 1\|2] [--first-number 1\|2] [--extend-given] [--test]` | pokazuje albo ustawia wzorzec loginów nowych kont (panel: Użytkownicy → Źródło kont) | SuperAdmin |
| `directory-services email-pattern [--on [--domain firma.pl] \| --off]` | adresy e-mail nowych kont: automatycznie login@domena (domyślnie domena AD) albo wpisywane; przy włączonych `users create` nie wymaga `--email` | SuperAdmin |
| `users edit jan --title Księgowy --mobile "+48 600 100 200"` | zmienia podane pola (`""` czyści pole) | `users.edit` |
| `users send-reset-link jan` | wysyła na e-mail z danych konta link do ustawienia nowego hasła (ważny godzinę, działa raz; wymaga poczty – niżej „Poczta i reset hasła”) | `users.reset_password` |
| `users reset-password jan` | hasło stałe – wpisuje je sama osoba (stoi obok), bez zmiany przy logowaniu | `users.reset_password` |
| `users disable jan` / `users enable jan` | wyłącza / włącza (i odblokowuje) konto | `users.disable` |
| `users remove jan` | usuwa **wcześniej wyłączone** konto, po ponownym wpisaniu loginu | `users.delete` |

- Przed wpisaniem hasła konsola pokazuje **wymagania hasła** (w AD – zasady domeny: długość, złożoność, historia).
- Hasło nowego konta jest **tymczasowe**: przy pierwszym logowaniu osoba ustawia własne. Przy resecie hasła tymczasowego nie ma (od v0.24): osoba dostaje link e-mailem albo sama wpisuje hasło stałe.
- Nowe konto bez `--role` dostaje rolę **`AAUser`** (samoobsługa). Konto tylko widoczne, bez logowania: `--no-role`.

### Samoobsługa (rola `AAUser`)

Osoba z rolą `AAUser` loguje się do AdminAxis i widzi tylko swoje konto:

| Polecenie | Co robi |
|---|---|
| `profile show` | moje dane i role |
| `profile set-mobile "+48 600 100 200"` | zmienia mój telefon komórkowy (`""` usuwa numer) |
| `profile password` | zmienia moje hasło (obecne + nowe; w AD – hasło do domeny i Windows) |

- Imię, nazwisko i stanowisko osoba **zgłasza** (niżej „Zgłoszenia zmian”); e-mail ustawia osoba z uprawnieniem.
- W AD obowiązują zasady haseł domeny, także **minimalny wiek hasła** (domyślnie 1 dzień): kto zmienił hasło dziś, ponownie zmieni je jutro – albo administrator zrobi reset. Wymagania konsola pokazuje przed wpisaniem hasła.
- Zmiana komórki wymaga uprawnienia `self.edit_mobile` (jest w `AAUser`; można je dać też innej roli albo zabrać z `AAUser`). Własne hasło może zmienić każdy, kto zna obecne.
- W trybie AD rola działa, gdy w gałęzi startowej jest grupa `AAUser` – zakłada ją skrypt `ad-delegation.ps1`.
- Nikt nie zmieni konta 0 ani własnego konta (wyłączenie, usunięcie, reset); konta z rolą `AAAdmin` zmienia tylko SuperAdmin; nie można zmienić osoby, która ma uprawnienia, jakich zmieniający nie ma.
- Każda zmiana trafia do dziennika zmian w bazie AdminAxis (kto, co, komu, kiedy) – w AD autorem zmian jest konto serwisowe, a dziennik zachowuje prawdziwą osobę.

### Zgłoszenia zmian

Zmianę imienia, nazwiska lub stanowiska osoba zgłasza, a zatwierdza ją ktoś z uprawnieniem `users.approve_changes` (ma je `AAAdmin`; można je dać własnej roli, np. kadrom). Dopiero zatwierdzenie zmienia dane w katalogu.

| Kto | Polecenie | Co robi |
|---|---|---|
| osoba (`AAUser`) | `profile request --surname Kowalska --comment "po ślubie"` | zgłasza zmianę (`--given-name`, `--surname`, `--title`) |
| osoba | `profile requests` / `profile cancel NR` | moje zgłoszenia i odpowiedzi / wycofanie czekającego |
| zatwierdzający | `users requests` (`--all` – także rozpatrzone) | zgłoszenia czekające na decyzję |
| zatwierdzający | `users approve NR` / `users reject NR --comment "powód"` | zatwierdzenie (zmiana trafia do katalogu) / odrzucenie |

- Naraz czeka najwyżej jedno zgłoszenie osoby. Po zalogowaniu zatwierdzający widzi, ile zgłoszeń czeka.
- Nikt nie rozpatruje własnego zgłoszenia; zgłoszenia osób z `AAAdmin` rozpatruje tylko SuperAdmin; obowiązują te same zasady co przy `users edit`.
- Gdy nazwa wyświetlana to „imię nazwisko”, zmienia się razem z nimi; w AD zmienia się też nazwa obiektu („Użytkownicy i komputery Active Directory”).
- Zgłoszenia i decyzje trafiają do dziennika zmian.

### Role

Uprawnienia w AdminAxis nadają **role**. Rola to nazwa z przedrostkiem `AA` i zestaw uprawnień (np. „Przeglądanie kont”, „Zakładanie kont”); osoba ma rolę, gdy należy do grupy katalogu o tej samej nazwie. Kilka ról = suma uprawnień.

| Rola | Znaczenie |
|---|---|
| **SuperAdmin** | tylko konto 0 (`admin`): wszystkie uprawnienia oraz wybór trybu bazy użytkowników i zarządzanie rolą `AAAdmin`. Nie da się go nadać nikomu innemu. |
| **`AAAdmin`** | administratorzy: wszystkie uprawnienia, także modułów dodanych później. Nadaje ją i zmienia tylko SuperAdmin. |
| **`AAUser`** | samoobsługa: własne dane, komórka, hasło i zgłoszenia zmian (`self.edit_mobile`, `self.request_changes`). Domyślna rola nowych kont. Wbudowana – nie da się jej usunąć ani zmienić nazwy, ale można zmienić jej uprawnienia. Własna rola `AAUser` sprzed v0.11 staje się wbudowaną i zachowuje swoje uprawnienia. |
| własne, np. `AARegistrar` | tworzy administrator: `roles create AARegistrar --permission users.view,users.create` |

- Konto **bez roli** jest widoczne na liście, ale **nie może się logować** do AdminAxis.
- Nadanie / odebranie roli: `users set-roles jan AARegistrar` / `users set-roles jan`. Odebranie roli (albo jej usunięcie) kończy otwartą sesję od razu.
- Nikt nie nada, nie zmieni ani nie usunie roli, która ma uprawnienia, jakich sam nie ma.
- Lista ról: `roles list`, szczegóły: `roles show AARegistrar`, wszystkie uprawnienia: `roles permissions`.
- Osoba z jej danymi, rolami i uprawnieniami: `users show LOGIN`. Z AD czytane są: imię, nazwisko, telefon komórkowy, e-mail, stanowisko, dział i firma (pola z zakładek Ogólne, Telefony i Organizacja we „Właściwościach” konta). Lista `users list` pokazuje też stanowisko.
- Po aktualizacji z wersji 0.4–0.5 dawna rola `AASuper` sama zmienia się w `AAAdmin` (osoby zachowują dostęp).

### SMS

Moduł wysyła SMS-y przez Twoją bramkę (np. router LTE) skryptem w Pythonie – standard skryptów: [sms/README.md](../sms/README.md).

- **Inicjalizacja – tylko konto 0:** panel → SMS → Inicjalizacja (przed inicjalizacją to jedyna zakładka; potem nazywa się Konfiguracja) albo `sms setup --script send_sms.py --address ADRES-ROUTERA --test-phone TWOJ-NUMER` (konsola zapyta o hasło do routera). Na numer testowy przychodzi SMS z kodem – moduł działa po jego wpisaniu (`sms confirm KOD`). Stan: `sms status`, przerwanie: `sms cancel`.
- **Wysyłanie** (uprawnienie `sms.send`): panel → SMS → Wyślij albo `sms send -m "Treść" -u LOGIN -p NUMER`. Odbiorcy to osoby z numerem komórki w katalogu (`sms contacts`) i dowolne numery.
- **Historia** (uprawnienie `sms.history`): panel → SMS → Historia albo `sms history`. Każda wysyłka trafia też do dziennika zdarzeń.
- Skrypt działa w osobnym kontenerze bez dostępu do AdminAxis i bazy. Instalator wdraża go sam; ręcznie: `sudo adminaxis sms deploy`.

### Poczta i reset hasła

Osoba może sama ustawić nowe hasło na dwa sposoby:

- **Link e-mailem** – administrator (uprawnienie `users.reset_password`) klika w panelu „Wyślij link do hasła” w szczegółach osoby albo wpisuje `users send-reset-link LOGIN`. Link przychodzi na adres e-mail z danych konta, działa **raz, przez godzinę**; nowy link unieważnia poprzedni. Do czasu ustawienia nowego hasła działa stare.
- **Kod SMS z ekranu logowania** – „Nie pamiętam hasła”, login, kod z SMS-a (ważny 10 minut, 5 prób) i nowe hasło. Działa, gdy moduł SMS jest aktywny, a konto ma numer komórki. **Nie dotyczy administratorów** (konto 0, rola `AAAdmin`, administratorzy domeny i konta chronione w AD) – oni ustawiają hasło u innego administratora. Odpowiedź ekranu jest zawsze taka sama, więc nie zdradza, czy konto istnieje. Bez panelu: `password-reset sms LOGIN`.

Ograniczenia: najwyżej 3 SMS-y na godzinę (i 1 na minutę) na konto, 5 linków na godzinę na konto, limity prób z jednego adresu IP. Każdy link, kod i ustawione hasło trafia do dziennika zdarzeń. Nowe hasło musi spełniać zasady haseł domeny.

**Poczta – tylko konto 0:** panel → Poczta albo w konsoli:

```bash
adminaxis mail set --host smtp.firma.pl --port 587 --security starttls --login adminaxis@firma.pl \
  --from adminaxis@firma.pl --panel-url https://ADRES-SERWERA:8443   # zapyta o hasło
adminaxis mail test TWOJ-ADRES
adminaxis mail status
```

- Szyfrowanie: `starttls` (zwykle port 587), `tls` (465) albo `none` (25, tylko przekaźnik w sieci firmy bez logowania – logowanie bez szyfrowania jest odrzucane). Certyfikat serwera poczty musi być zaufany (systemowe urzędy albo certyfikat główny firmy).
- Przed zapisem AdminAxis łączy się z serwerem i loguje, nic nie wysyłając; błąd połączenia, szyfrowania albo logowania nie zmienia zapisanych ustawień. Hasło jest zapisane zaszyfrowane; `--keep-password` zostawia poprzednie.
- `--panel-url` to adres panelu w linkach (`https://…`) – taki, pod którym osoby otwierają panel.

### Certyfikaty (urząd certyfikacji firmy)

AdminAxis ma własny urząd certyfikacji (**step-ca**). Wystawia on certyfikaty tylko dla nazw w domenie firmy (w trybie Active Directory to domena AD, np. `firma.lan`). Na razie wystawia certyfikat HTTPS panelu. Komputery, które ufają certyfikatowi głównemu firmy, nie pokazują przy panelu ostrzeżeń przeglądarki.

Urząd ma dwa poziomy:

- **Certyfikat główny** (root, ważny 20 lat). Jego klucz prywatny **nie zostaje na serwerze**: dostajesz go raz, zaszyfrowany Twoim hasłem (co najmniej 12 znaków), i przechowujesz offline (pendrive, sejf). Klucz i hasło będą potrzebne do wymiany certyfikatu pośredniego, za ok. 5 lat. Ich utrata oznacza nowy urząd i ponowną instalację certyfikatu głównego na wszystkich komputerach.
- **Certyfikat pośredni** (ważny 5 lat) zostaje na serwerze (zaszyfrowany) i nim step-ca wystawia certyfikaty.

**Inicjalizacja – tylko konto 0**, w dwóch krokach:

1. Panel → Certyfikaty → Inicjalizacja: wpisz hasło do klucza głównego i kliknij „Utwórz i pobierz klucz główny”. Przeglądarka pobierze plik `DOMENA-root-ca.key`. W konsoli: `ca init --out firma-root-ca.key`.
2. Skopiuj plik offline, potem wskaż go w panelu („Wybierz plik”) z hasłem i kliknij „Sprawdź i uruchom”. W konsoli: `ca confirm --key firma-root-ca.key`. Urząd zaczyna działać dopiero wtedy, gdy kopia się zgadza. Uruchomienie step-ca trwa do 2 minut.

Po kroku 2 panel w ciągu kilku sekund dostaje certyfikat od urzędu (ważny 90 dni, odnawiany automatycznie). Plik klucza usuń potem z komputera. Do momentu potwierdzenia można zacząć od nowa („Zacznij od nowa”, `ca cancel`).

**Certyfikat główny na komputerach:** panel → Certyfikaty → Certyfikat główny („Pobierz certyfikat” i instrukcje dla Windows, GPO, macOS i Linuksa), `ca root -o firma-root-ca.crt` albo bez logowania: `https://ADRES-SERWERA:8443/ca.crt`. Najwygodniej przez zasady grupy (GPO) na kontrolerze domeny: Konfiguracja komputera > Zasady > Ustawienia systemu Windows > Ustawienia zabezpieczeń > Zasady kluczy publicznych > Zaufane główne urzędy certyfikacji > Importuj. Po instalacji sprawdź odcisk SHA-256 (panel, `ca status`).

Stan: `ca status` (konto 0 albo uprawnienie `ca.view`). Gdy step-ca nie działa: `sudo adminaxis ca deploy`. Wewnętrzne połączenia w klastrze (OpenLDAP, PostgreSQL) mają nadal osobne, wewnętrzne CA – urząd firmy ich nie dotyczy.

### Konsola w skrócie

| Klawisz / polecenie | Działanie |
|---|---|
| `help` | lista poleceń; `help users` – opis jednego (np. `users create --help`) |
| **Tab** | uzupełnia polecenie (`us` → `users`); dwa razy Tab – lista możliwości |
| **↑ / ↓** | poprzednie polecenia (historia zostaje między sesjami) |
| **Ctrl+C** | czyści linię albo przerywa działające polecenie |
| `exit`, `quit`, **Ctrl+D** | zamyka konsolę |

Te same polecenia działają też jednorazowo, bez wchodzenia do konsoli – np. `adminaxis users list`. Przydaje się to w skryptach.

## 4. Po instalacji

> Gotowe polecenia do sprawdzenia, jak działa AdminAxis (konta, role, awarie OpenLDAP): [SCIAGA.md](SCIAGA.md).

### Gdzie co jest

| Co | Gdzie |
|---|---|
| Polecenie `adminaxis` (serwer + CLI) | `/usr/local/bin/adminaxis` |
| Konfiguracja i hasło **początkowe** konta 0 | `/etc/adminaxis/adminaxis.env` (tylko root) |
| Wybrany tryb bazy użytkowników | `/etc/adminaxis/directory.json` (tylko root) |
| Ustawienia k3s od AdminAxis (np. wyłączony Traefik) | `/etc/rancher/k3s/config.yaml.d/50-adminaxis.yaml` |
| Konta użytkowników | wewnętrzny OpenLDAP w k3s (przestrzeń nazw `adminaxis-system`), dane w `/var/lib/rancher/k3s/storage/` |
| Połączenie z OpenLDAP (hasło konta serwisowego) | `/etc/adminaxis/ldap.json` (tylko root) |
| Baza danych (sesje, później role i dane modułów) | PostgreSQL w k3s (przestrzeń nazw `adminaxis-system`), dane w `/var/lib/rancher/k3s/storage/` |
| Połączenie z bazą danych (hasło) | `/etc/adminaxis/db.json` (tylko root) |
| Tymczasowe wewnętrzne CA (do czasu step-ca) | `/var/lib/adminaxis/ca/` (tylko root) |
| Certyfikat HTTPS (tymczasowy, samopodpisany) | `/var/lib/adminaxis/tls/` |
| Usługa | `adminaxis.service` (systemd) |
| k3s | usługa `k3s.service`, dane w `/var/lib/rancher/k3s/` |
| Log instalacji | `/var/log/adminaxis-install.log` (tylko root – zawiera hasło) |
| Skróty poleceń (żeby działały z `sudo`) | `/usr/bin/adminaxis`, `/usr/bin/k3s`, `/usr/bin/kubectl` → `/usr/local/bin/…` |

### Codzienne polecenia (w VM, na swoim koncie)

```bash
sudo systemctl status adminaxis      # czy Control Plane działa
sudo journalctl -u adminaxis -f      # logi na żywo (wyjście: Ctrl+C)
sudo systemctl restart adminaxis     # restart Control Plane
sudo k3s kubectl get pods -A         # co działa w klastrze
adminaxis version                    # zainstalowana wersja (bez sudo)
```

Co wymaga `sudo`, a co nie:

| Bez `sudo` | Z `sudo` |
|---|---|
| konsola `adminaxis` i polecenia `adminaxis login`, `users list`, `whoami`, `version` – rozmawiają z API jak każdy inny klient | `adminaxis ldap …` (stan i naprawa katalogu), zarządzanie usługami (`systemctl`, `journalctl`), klaster (`k3s kubectl`), konfiguracja w `/etc/adminaxis/`, instalator |

Sesja `adminaxis login` jest zapisywana osobno dla każdego konta systemowego (`~/.config/adminaxis/cli.json`).

### Zmiana hasła konta 0

Hasło konta 0 jest w OpenLDAP. Zmienisz je na serwerze, bez logowania do AdminAxis (działa też, gdy hasło zginęło):

```bash
sudo adminaxis ldap reset-admin-password
```

Zalogowany kontem 0 możesz też wpisać w konsoli samo `ldap reset-admin-password` (bez `sudo`).

Polecenie dwa razy zapyta o nowe hasło (co najmniej 12 znaków). Hasło w `/etc/adminaxis/adminaxis.env` to tylko hasło **początkowe** z instalacji – po zmianie jest nieaktualne.

### Katalog użytkowników (OpenLDAP) – stan i naprawa

Kto może czego użyć:

- **stan i logi** (`status`, `logs`) – po zalogowaniu do AdminAxis kontem z uprawnieniem `system.view` (konto 0, rola AAAdmin), także z innego komputera;
- **naprawy** (`repair`, `reset-admin-password`) – na serwerze, w konsoli po zalogowaniu **kontem 0** (`admin`), bez `sudo`;
- **awaryjnie**, gdy AdminAxis albo OpenLDAP nie działa (wtedy nie da się zalogować) albo gdy zapomnisz hasła konta 0: te same polecenia z `sudo` – bez logowania, np. `sudo adminaxis ldap repair`.

Samo członkostwo w grupie `adminaxis` pozwala tylko uruchomić program – przed zalogowaniem konsola pokazuje wyłącznie `login`, `help` i `exit`.

| Polecenie | Co robi |
|---|---|
| `adminaxis ldap status` | stan kontenera i dysku, test połączenia, liczba kont, czy istnieje konto 0 |
| `adminaxis ldap logs` | ostatnie logi OpenLDAP (`--tail 300` – więcej) |
| `adminaxis ldap repair` | ponownie wdraża OpenLDAP, odnawia certyfikat, restartuje kontener; **konta i hasła zostają** |
| `adminaxis ldap reset-admin-password` | nowe hasło konta 0; jeśli konta 0 brakuje – tworzy je |

OpenLDAP nie jest wystawiony na zewnątrz VM: przyjmuje tylko szyfrowane połączenia (LDAPS) z wnętrza serwera.

Z sieci widać tylko port **8443** (AdminAxis) i **22** (SSH). Traefik – wbudowany w k3s router HTTP, który otwierałby porty 80 i 443 z pominięciem zapory – jest wyłączony, dopóki nie będą go potrzebowały moduły. Instalator wyłącza go także w instalacjach sprzed v0.3.1.

### Baza danych (PostgreSQL) – stan i naprawa

Tak jak przy OpenLDAP: stan i logi po zalogowaniu (`system.view`), naprawa na serwerze po zalogowaniu kontem 0, awaryjnie z `sudo`.

| Polecenie | Co robi |
|---|---|
| `adminaxis db status` | stan kontenera i dysku, test szyfrowanego połączenia, wersja schematu bazy, liczba aktywnych sesji |
| `adminaxis db logs` | ostatnie logi PostgreSQL (`--tail 300` – więcej) |
| `adminaxis db repair` | ponownie wdraża bazę, odnawia certyfikat, ustawia hasło połączenia, restartuje kontener; **dane zostają** |

Baza przyjmuje tylko szyfrowane połączenia (TLS) i tylko od AdminAxis; konto administratora bazy nie loguje się przez sieć w ogóle. Struktura bazy jest aktualizowana automatycznie przy starcie nowej wersji AdminAxis.

Po restarcie VM AdminAxis czeka na bazę (zwykle ok. 30–40 s od startu systemu), zanim zacznie przyjmować logowania.

### Panel webowy

W przeglądarce: `https://<adres-VM>:8443/`. Do czasu inicjalizacji urzędu certyfikacji (wyżej, „Certyfikaty”) certyfikat jest samopodpisany i przeglądarka ostrzeże – można go zaakceptować albo dodać `adminaxis-ca.pem` (niżej) do zaufanych. Potem wystarczy zainstalować certyfikat główny firmy. Logujesz się tym samym loginem i hasłem co w konsoli. Na razie panel ma ekran logowania, zmianę hasła tymczasowego, „Moje konto” i „Użytkownicy” (lista kont, role, źródło kont); zakładanie, zmianę i wyłączanie kont robi się na razie w konsoli.

### Dostęp z innego komputera w sieci

API jest dostępne pod `https://<adres-VM>:8443`. Na drugim komputerze trzeba wskazać certyfikat, któremu ufać. Z aktywnym urzędem certyfikacji to certyfikat główny firmy:

```bash
curl -k -o firma-root-ca.crt https://<adres-VM>:8443/ca.crt    # porównaj odcisk SHA-256 z panelem
adminaxis login --server https://<adres-VM>:8443 --ca-cert firma-root-ca.crt
```

Bez urzędu certyfikacji – samopodpisany certyfikat serwera:

```bash
scp jan@<adres-VM>:/var/lib/adminaxis/tls/cert.pem adminaxis-ca.pem
adminaxis login --server https://<adres-VM>:8443 --ca-cert adminaxis-ca.pem
```

### Kopia zapasowa

Najprościej całą VM: Proxmox → VM → **Backup → Backup now** (albo zaplanowane zadanie w **Datacenter → Backup**). Kopia VM obejmuje też konta z OpenLDAP i bazę danych.

## 5. Aktualizacja i odinstalowanie

**Aktualizacja** – uruchom instalator jeszcze raz (w VM):

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | sudo bash
```

Pobierze najnowszą wersję, zrestartuje usługę, zaktualizuje OpenLDAP i bazę danych i **zachowa konta, hasła i dane**. Przy aktualizacji z wersji bez bazy danych (do v0.4.x) baza zostanie utworzona; zalogowanych trzeba będzie raz zalogować ponownie. Przy aktualizacji z wersji bez OpenLDAP (do v0.2.0) konto 0 zostanie utworzone w OpenLDAP z dotychczasowym hasłem. k3s, który już działa, zostaje bez zmian. Działającego OpenLDAP w tej samej wersji instalator nie rusza; jeśli OpenLDAP istnieje, ale nie działa, instalator sam go naprawia (`ldap repair`). Konkretna wersja: `… | sudo bash -s -- --version v0.1.1`.

**Odinstalowanie** (w VM):

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | sudo bash -s -- --uninstall       # AdminAxis razem z OpenLDAP, bazą danych i kontami (k3s zostaje)
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | sudo bash -s -- --uninstall-all   # AdminAxis + k3s
```

Albo usuń całą VM w Proxmoxie.

Wszystkie opcje instalatora: `bash install.sh --help` (sama pomoc nie wymaga `sudo`).

## 6. Gdy coś pójdzie nie tak

Instalator przy błędzie zatrzymuje się i pisze, co poprawić. Pełny przebieg jest w `/var/log/adminaxis-install.log`. Instalator można bezpiecznie uruchamiać wiele razy – po poprawce po prostu uruchom go jeszcze raz.

| Komunikat / objaw | Przyczyna | Co zrobić |
|---|---|---|
| „AdminAxis nie instaluje się w kontenerze” | instalator uruchomiony w LXC albo Dockerze | użyj VM (punkt 2) |
| „za mało pamięci RAM” / „za mało miejsca na dysku” | za małe zasoby VM | Proxmox → VM → **Hardware**: zwiększ Memory albo **Disk Action → Resize** |
| „k3s nie osiągnął stanu Ready” | zwykle brak internetu albo za mało zasobów | sprawdź `ping 1.1.1.1` i `journalctl -u k3s -n 50`, uruchom instalator ponownie |
| `curl: (6) Could not resolve host` | brak DNS / internetu w VM | sprawdź `ping 1.1.1.1` i ustawienia sieci (`nmtui` na Rocky) |
| `ssh: connect … Connection refused` | brak serwera SSH | Debian: zainstaluj „SSH server” (`apt install openssh-server` z konsoli Proxmoxa) |
| „potrzebne uprawnienia administratora – uruchom przez sudo” | instalator uruchomiony bez `sudo` | dodaj `sudo` przed `bash`: `… \| sudo bash` |
| `jan is not in the sudoers file` | konto nie jest w grupie `wheel` | z konsoli Proxmoxa zaloguj się jako root i wpisz `usermod -aG wheel jan`, potem wyloguj się i zaloguj ponownie |
| `adminaxis login`: błąd certyfikatu (`x509: certificate signed by unknown authority`) | instalacja starszą wersją instalatora | uruchom instalator ponownie (aktualizacja poprawi uprawnienia certyfikatu) |
| „port 8443 jest zajęty” | inna usługa używa portu | zatrzymaj ją albo zmień `ADMINAXIS_ADDR` w `/etc/adminaxis/adminaxis.env` |
| błąd certyfikatu po zmianie adresu IP | certyfikat zawiera adresy z dnia instalacji | `sudo rm -r /var/lib/adminaxis/tls && sudo systemctl restart adminaxis` (powstanie nowy) |
| w `ldap logs` co ~10 s wpisy `BIND anonymous` / `err=48 … anonymous bind disallowed` | to sprawdzanie stanu przez k3s: łączy się przez LDAPS bez logowania, OpenLDAP odmawia – i tak ma być | nic, to normalne |
| logowanie: „katalog użytkowników (OpenLDAP) nie odpowiada” | kontener OpenLDAP nie działa | `sudo adminaxis ldap status`, potem `sudo adminaxis ldap repair`; szczegóły: `sudo adminaxis ldap logs` |
| AdminAxis nie startuje po nagłym wyłączeniu VM; w `journalctl -u adminaxis`: „…ldap.json: unexpected end of JSON input” | plik konfiguracji uszkodzony przy zaniku zasilania (wersje do v0.3.0) | `sudo adminaxis ldap repair` – odtwarza konfigurację, konta zostają. Od v0.3.1 pliki są zapisywane odpornie na zanik prądu |
| zapomniane hasło konta 0 | – | `sudo adminaxis ldap reset-admin-password` |
| „wdrożenie OpenLDAP nie powiodło się” w instalatorze | zwykle za mało pamięci albo miejsca | `sudo adminaxis ldap status` i `sudo adminaxis ldap logs`, po usunięciu przyczyny uruchom instalator ponownie |
| brak adresu IP w Proxmoxie (Summary → IPs) | wyłączona opcja agenta | VM → **Options → QEMU Guest Agent → Enabled**, potem restart VM |

## 7. Co zostało przetestowane

| Środowisko | Wynik |
|---|---|
| VM KVM, **Rocky Linux 9.9**, SELinux włączony | ✅ instalacja (ok. 70 s) z pobraniem z GitHub Releases, logowanie CLI, dostęp z zewnątrz, restart VM, ponowne uruchomienie, odinstalowanie |
| VM KVM, **Rocky Linux 9.9** z włączonym **firewalld** i agentem QEMU | ✅ port 8443 otwarty, API osiągalne z zewnątrz, DNS w klastrze działa, wszystkie pody k3s uruchomione |
| VM KVM, **Debian 12.15** | ✅ instalacja, logowanie CLI, ponowne uruchomienie (także po przerwanej instalacji) |
| Instalator w kontenerze (LXC, Podman) | ✅ zatrzymuje się z komunikatem „użyj VM” |
| Konsola `adminaxis` w prawdziwym terminalu (pty) | ✅ logowanie na starcie (hasło niewidoczne), Tab, dwa razy Tab, historia strzałkami, Ctrl+C czyści linię i przerywa pytanie o hasło, Ctrl+D zamyka, historia bez haseł z prawami 600 |
| VM KVM, **Rocky Linux 9.9**, konto `jan` w grupie **wheel** | ✅ bez `sudo` instalator odmawia z podpowiedzią; `… \| sudo bash` instaluje; `adminaxis login` i `users list` bez `sudo`; `sudo k3s kubectl` działa; aktualizacja z poprzedniej wersji poprawia uprawnienia; odinstalowanie usuwa wszystko |
| VM KVM, **Rocky Linux 9.9**, SELinux włączony – **wewnętrzny OpenLDAP** | ✅ instalacja z OpenLDAP w k3s; logowanie konta 0 przez LDAP; nowe konto przez API; konto bez roli administratora nie może zakładać kont; LDAP niewidoczny z zewnątrz; awaria (usunięty kontener) → `ldap status` wykrywa, `ldap repair` naprawia w kilka sekund, konta zostają; `reset-admin-password`; restart VM (logowanie ok. 12 s po starcie, konta zostają); odinstalowanie i czysta reinstalacja |
| VM KVM, **Rocky Linux 9.9** – v0.3.1 | ✅ czysta instalacja bez Traefika (porty 80/443 zamknięte); instalacja z Traefikiem zaktualizowana – Traefik usunięty, konta zostają; uszkodzony (pusty) `ldap.json` po twardym wyłączeniu VM – `ldap repair` odtwarza konfigurację w 3 s, konta i hasła zostają |
| VM KVM, **Rocky Linux 9.9** – v0.4.0 (role, wybór trybu) | ✅ aktualizacja instalacji z kontami: stan „nieskonfigurowany”, logować może się tylko konto 0; `directory-services setup internal`; stare konto bez roli nie loguje się; nadanie `AASuper` w OpenLDAP – logowanie działa; nowe konto bez roli – logowanie odrzucone; tryb zapamiętany po restarcie usługi |
| VM KVM, **Rocky Linux 9.9** – v0.5.0 (**PostgreSQL**) | ✅ czysta instalacja w 3 min (k3s, OpenLDAP, PostgreSQL; baza zajmuje ok. 45 MB RAM); aktualizacja instalacji z kontami – baza utworzona, schemat zaktualizowany przy starcie; **sesja przetrwała restart usługi i restart całej VM** (AdminAxis czeka na bazę); `db deploy` na działającej bazie nic nie zmienia; usunięty kontener bazy – instalator sam naprawia, sesje zostają; uszkodzony `db.json` – odtworzony z nowym hasłem, sesje zostają; połączenie tylko przez TLS z weryfikacją certyfikatu, administrator bazy bez dostępu z sieci; odinstalowanie usuwa bazę i obrazy |
| VM KVM, **Rocky Linux 9.9** – v0.6.0 (**role i uprawnienia, RBAC**) | ✅ aktualizacja instalacji z kontami: rola `AASuper` sama zamieniona na `AAAdmin` (2 osoby), sesja sprzed aktualizacji działa dalej; własna rola `AARegistrar` daje tylko swoje uprawnienia (lista i zakładanie kont tak, nadawanie ról, role i wybór trybu – odmowa); `AAAdmin` nie nada `AAAdmin` ani jej nie zmieni; zmiana nazwy roli – osoby ją zachowują; usunięcie roli w użyciu wymaga `--force` i od razu kończy sesje; role wbudowane chronione; role zostają po restarcie usługi |
| VM KVM, **Rocky Linux 9.9** + **Windows Server 2019** (AD, AD CS) – v0.7.0 (**tryb 2: Active Directory**) | ✅ podłączenie przez LDAPS z certyfikatem CA firmy; przed zapisem czytelne błędy: nieznane CA, zła nazwa w certyfikacie, złe hasło konta serwisowego, brak gałęzi startowej; logowanie osób z AD (rola z grupy bezpośrednio i przez grupę zagnieżdżoną); konto wyłączone, z wymuszoną zmianą hasła i zablokowane po 5 błędnych hasłach – osobne komunikaty; konto poza gałęzią startową i login z domeną – odmowa; konto `admin` z AD nie loguje się jako konto 0; grupa `AAAdmin` spoza gałęzi nie daje roli; odebranie grupy w AD kończy sesję po ok. 1 min; rola bez grupy oznaczona w `roles list`; zakładanie kont i nadawanie ról odrzucone; gdy AD nie odpowiada – konto 0 działa; tryb i połączenie zostają po restarcie usługi; hasło konta serwisowego tylko w pliku roota, nie w dzienniku |
| VM KVM, **Rocky Linux 9.9** – v0.8.0 (**konsola: poziomy i widoczność**) | ✅ przed zalogowaniem konsola zna tylko `login`, `help`, `exit`; konto z rolą AAUser widzi tylko `users list/show` (bez `roles`, `db`, `ldap`, ustawień katalogu); AAAdmin widzi `db/ldap status` i `logs` bez `sudo`, ale nie naprawy; poziomy `adminaxis(users)>`, `exit`/`end`; polskie komunikaty o brakujących argumentach; `adminaxis db status` działa bez logowania |
| VM KVM, **Rocky Linux 9.9** – v0.8.2 (**grupa `adminaxis`**) | ✅ dopisanie do grupy działa po ponownym zalogowaniu (wcześniej czytelny komunikat); konto spoza wheel, tylko w grupie `adminaxis`: `db status`, `ldap logs`, `ldap repair` bez `sudo` i bez logowania; `ldap deploy` i inne argumenty odrzucone przez regułę sudo; w konsoli przed zalogowaniem widzi tylko `ldap`/`db` (bez `deploy`) i `login`; konto bez grupy dostaje wskazówkę `usermod`/`sudo` |
| VM KVM, **Rocky Linux 9.9** – v0.8.3 (**`?` i `directory-services`**) | ✅ `?`, `ro?`, `users ?`, `show ?` w konsoli; `directory-services` jako poziom i polecenie, stara nazwa `directory` działa; `ldap status` i dziennik usługi mówią wprost, że wewnętrzny OpenLDAP trzyma konto 0, a przy starcie dziennik pokazuje podłączone AD |
| VM KVM, **Rocky Linux 9.9** – v0.8.4 (**dostęp tylko dla grupy `adminaxis`**) | ✅ aktualizacja instalatorem: program `root:adminaxis 0750`; konto spoza grupy (także z `wheel`) dostaje komunikat „brak dostępu” z poleceniem `usermod`; dopisane konto w starej sesji – prośba o ponowne zalogowanie; członek grupy w nowej sesji i `sudo adminaxis` działają; usługa działa dalej |
| VM KVM, **Rocky Linux 9.9** – v0.8.5 (**grupa daje program, logowanie narzędzia**) | ✅ członek grupy przed zalogowaniem widzi tylko `login`, `help`, `exit`; `ldap repair` bez logowania – odmowa; AAAdmin widzi `status`/`logs`, naprawy – odmowa; konto 0 widzi i uruchamia naprawy bez `sudo`; obejście przez bezpośrednie `sudo … --as-operator` z sesją AAAdmin albo bez sesji – odmowa; `sudo adminaxis ldap status` działa bez logowania |
| VM KVM, **Rocky Linux 9.9** + Windows Server 2019 – v0.9.0 (**dane osób**) | ✅ z AD: imię, nazwisko, komórka, e-mail, stanowisko, dział, firma w `users show`, stanowisko w `users list`, puste pola jako „–”; tryb 1: `users create` z tymi polami (nazwa domyślnie „imię nazwisko”), zapis i odczyt z wewnętrznego OpenLDAP; zły numer komórki – czytelny błąd; konta sprzed v0.9 bez fałszywego nazwiska |
| VM KVM, **Rocky Linux 9.9** + Windows Server 2019 – v0.10.0 (**zarządzanie kontami**) | ✅ skrypt delegacji na kontrolerze – `directory-services status`: „Zapis kont: tak”; w AD: założenie konta w jednostce `Ludzie` z rolą, słabe hasło i nieistniejąca OU – czytelne błędy, zmiana stanowiska/komórki/e-maila, pierwsze logowanie z wymuszoną zmianą hasła, reset hasła (stare nie działa), wyłączenie (logowanie odrzucone), włączenie, usunięcie tylko wyłączonego; konto serwisowe i Administrator spoza gałęzi niedostępne; własne konto i konto 0 chronione; tryb 1: to samo w wewnętrznym OpenLDAP (stan „wyłączone” i „hasło tymczasowe” w bazie AdminAxis) |
| VM KVM, **Rocky Linux 9.9** + Windows Server 2019 – v0.11.0 (**samoobsługa, `AAUser`**) | ✅ migracja: istniejąca własna rola `AAUser` stała się wbudowaną z `self.edit_mobile`; nowe konto bez `--role` dostaje `AAUser`, z `--no-role` – bez roli; osoba z `AAUser` po pierwszym logowaniu widzi `profile`, zmienia komórkę (zły numer – błąd), nie ma narzędzi administratora; zmiana własnego hasła tego samego dnia – komunikat o zasadach domeny (minimalny wiek hasła), złe obecne hasło – „nieprawidłowy login lub hasło”; po resecie przez administratora zmiana działa |
| VM KVM, **Rocky Linux 9.9** + Windows Server 2019 – v0.12.0 (**zgłoszenia zmian**) | ✅ osoba z `AAUser` zgłasza zmianę nazwiska i stanowiska z uzasadnieniem; drugie zgłoszenie, nieistniejące i „bez zmian” – czytelne błędy; administrator po zalogowaniu widzi liczbę czekających, zatwierdza – w AD zmienia się nazwisko, stanowisko, nazwa wyświetlana i nazwa obiektu; odrzucenie z powodem i wycofanie widoczne w `profile requests` |
| VM KVM, **Rocky Linux 9.9** + Windows Server 2019 – v0.24.0 (**link do hasła i kod SMS**) | ✅ poczta: STARTTLS do serwera bez TLS, zły port – czytelne błędy, nic nie zapisane; wiadomość testowa; „Wyślij link do hasła” w panelu – e-mail z linkiem, ekran „Ustaw nowe hasło” z zasadami domeny, hasło łamiące zasady odrzucone (link działa dalej), poprawne ustawione i logowanie działa, drugie użycie linku odrzucone; „Nie pamiętam hasła” na ekranie logowania – SMS z kodem przez bramkę, nowe hasło i logowanie; dla osoby z `AAAdmin` SMS nie wychodzi, odpowiedź ta sama; `users reset-password` ustawia już tylko hasło stałe |
| VM KVM, **Rocky Linux 9.9** + Windows Server 2019 – v0.23.1 (**hasło stałe**) | ✅ `users reset-password --permanent` i przycisk „Hasło stałe” w panelu: konto z hasłem tymczasowym traci ten stan (w AD `pwdLastSet` ≠ 0), logowanie nowym hasłem bez wymuszonej zmiany; przyciski obok pola lub innego przycisku zaczynają się ścięciem, pierwszy w linii – prostą krawędzią (także po zawinięciu) |
| VM KVM, **Rocky Linux 9.9** + Windows Server 2019 – v0.22.0 (**LDAP bez szyfrowania**) | ✅ test i zapis połączenia `--plain-ldap` (port 389) z kontrolerem; logowanie osoby z AD przez LDAP; zmiana danych konta działa; zakładanie konta i hasło tymczasowe odrzucone z komunikatem „wymagają LDAPS”; zły port – „kontroler nie odpowiada”; ostrzeżenie w `directory-services status`, w „Źródło kont” i znacznik na kafelku Użytkownicy (komputer i telefon); powrót na LDAPS zostawia zapisany certyfikat CA i usuwa ostrzeżenie |
| VM KVM, **Rocky Linux 9.9** + Windows Server 2019 – v0.23.0 (**urząd certyfikacji, step-ca**) | ✅ inicjalizacja w panelu kontem 0: domena z AD, pobranie zaszyfrowanego klucza głównego; zły plik i złe hasło – czytelne błędy, „Zacznij od nowa”; po potwierdzeniu step-ca w k3s (bez dostępu do sieci, system plików tylko do odczytu) i certyfikat panelu z urzędu (90 dni, nazwy DNS i adresy IP serwera, weryfikacja względem certyfikatu głównego); klucza głównego nie ma nigdzie na serwerze; zepsuty step-ca naprawia `ca deploy`; `ca status`, `ca root` i `/ca.crt` bez logowania; pobranie certyfikatu i instrukcje w panelu (komputer i telefon) |
| VM na **Proxmoxie**, **Rocky Linux 9.9** (czysta instalacja), konto w grupie `wheel` z hasłem do `sudo` | ✅ instalacja v0.3.0 z GitHuba w ok. 2 min (k3s, OpenLDAP, agent QEMU, firewalld – port 8443 otwarty automatycznie); logowanie w VM bez `sudo`; logowanie z innego komputera w sieci z certyfikatem pobranym przez `scp` (odcisk SHA-256 zgodny z podsumowaniem instalatora); `ldap status` bez błędów; restart VM – k3s i AdminAxis działają po ok. 20 s (sesje trzeba odnowić: `adminaxis login`) |
