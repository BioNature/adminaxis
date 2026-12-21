# AdminAxis – ściąga do testowania

Polecenia do sprawdzenia, jak działa zainstalowana wersja (v0.12.0). Wszystko wpisujesz w VM, na swoim koncie (z grupy wheel). `sudo` jest potrzebne tylko tam, gdzie je widać.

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

Uruchomią ją tylko konta z grupy `adminaxis` (Twoje dopisał instalator; po pierwszej instalacji zaloguj się na serwer ponownie). Inne konto: `sudo usermod -aG adminaxis LOGIN`. Grupa daje tylko program: przed zalogowaniem widać `login`, `help`, `exit`, a resztę – według konta, którym się zalogujesz.

Login: Enter (= `admin`), potem hasło z punktu 0. W konsoli:

| Polecenie | Co robi |
|---|---|
| `?` | to samo co `help`, szybciej: `?` – polecenia poziomu, `users ?` – co dalej, `ro?` – polecenia na „ro” |
| `help` | lista poleceń, które **Ty** możesz wykonać (przed zalogowaniem tylko `login`, `help`, `exit`); `help users`, `users create --help` – szczegóły |
| Tab | podpowiada polecenia, opcje, a także nazwy ról i loginy (np. `roles show A` + Tab) |
| `users` | przejście na poziom `adminaxis(users)>` – tam wystarczy `list`, `show jan`; `exit` wraca poziom wyżej, `end` na samą górę |
| strzałka w górę | poprzednie polecenia |
| `whoami` | kto jest zalogowany i z jakimi rolami |
| `login -u jan` | przelogowanie na inne konto |
| `logout` | wylogowanie |
| `exit` (na najwyższym poziomie) albo Ctrl+D | wyjście z konsoli |

## 3. Pierwszy krok: wybór bazy użytkowników

Po instalacji (i po aktualizacji z wersji < 0.4.0) AdminAxis jest **nieskonfigurowany**.

```
directory-services status            # pokaże: nieskonfigurowana
users list                  # błąd: baza nie jest skonfigurowana – tak ma być
directory-services setup internal    # tryb 1 – wewnętrzny OpenLDAP (wybór jest jednorazowy!)
# albo tryb 2 – Active Directory (opis w INSTALACJA.md, „Tryb 2”; najpierw z --test = bez zapisu):
directory-services setup ad --address DC01.firma.lan --base "OU=Biuro,DC=firma,DC=lan" --bind-user svc-adminaxis --ca-cert firma-ca.crt
# kontroler bez certyfikatu: zamiast --ca-cert dodaj --plain-ldap (LDAP bez szyfrowania, port 389;
# hasła jawnym tekstem, bez zakładania kont i haseł; ostrzeżenie na kafelku Użytkownicy)
directory-services status            # tryb 1, data wyboru, dostępne role
```

## 4. Konta i role

```
users create jan --given-name Jan --surname Kowalski --title Kadrowy --department Kadry \
  --company "Firma Sp. z o.o." --mobile "+48 600 100 200" --email jan@firma.pl --role AAAdmin
users create --given-name Ewa --surname Nowak --email ewa@firma.pl   # login według wzorca (np. ewa.nowak), rola AAUser
users suggest-login Jan Kowalski              # jaki login dostałaby osoba (zajęty – z numerem)
users create gosc --given-name Gość --surname Testowy --email gosc@firma.pl --no-role   # bez roli: nie zaloguje się
users list                                    # kolumny ROLE i STAN
users show jan                                # dane (imię, nazwisko, stanowisko, dział, firma, komórka, e-mail), role i uprawnienia
users set-roles ewa AAAdmin                   # nadanie roli
directory-services login-pattern              # wzorzec loginów; zmiana (tylko konto 0), np.:
directory-services login-pattern --given-letters 1 --separator "" --test   # podgląd: jkowalski, jkowalski2
directory-services email-pattern --on         # adresy e-mail login@domena AD (--domain firma.pl – inna); --off – ręcznie
users set-roles ewa                           # odebranie wszystkich ról
users edit jan --title "Główny księgowy" --mobile "+48 600 100 201"   # zmiana danych ("" czyści pole)
users send-reset-link jan                     # link e-mailem do ustawienia hasła (1 h; wymaga poczty, 8c)
users reset-password jan                      # hasło stałe (wpisuje sama osoba, stoi obok)
users disable jan                             # wyłączenie (odwracalne)
users enable jan                              # włączenie i odblokowanie
users remove jan                              # usunięcie wyłączonego konta (pyta o login)
users ous                                     # jednostki AD do --ou przy zakładaniu (tryb 2)
```

Przed hasłem konsola pokazuje wymagania (w AD – zasady domeny). Hasło nowego konta jest **tymczasowe**: przy pierwszym `login` osoba od razu ustawia własne. Hasła tymczasowego przy resecie już nie ma – zamiast niego jest link e-mailem albo hasło stałe.

## 4b. Moje konto (samoobsługa)

```
profile show                                  # moje dane i role
profile set-mobile "+48 600 100 200"          # mój telefon komórkowy
profile password                              # moje hasło (obecne + nowe)
profile request --surname Kowalska --comment "po ślubie"   # zgłoszenie zmiany (imię, nazwisko, stanowisko)
profile requests                              # moje zgłoszenia i odpowiedzi
profile cancel 3                              # wycofanie czekającego zgłoszenia
```

Zatwierdzający (`users.approve_changes`, np. AAAdmin):

```
users requests                                # czekające zgłoszenia (--all: wszystkie)
users approve 3                               # zatwierdzenie – zmiana trafia do katalogu
users reject 3 --comment "powód"              # odrzucenie
```

## 4a. Role i uprawnienia

```
roles list                                    # SuperAdmin, AAAdmin i własne role, liczba osób
roles permissions                             # wszystkie uprawnienia, według modułów
roles create AARegistrar --description "Sekretariat" --permission users.view,users.create
roles show AARegistrar                        # uprawnienia zaznaczone [x]
users set-roles ewa AARegistrar               # ewa może przeglądać i zakładać konta, nic więcej
roles update AARegistrar --permission users.view   # odebranie jednego uprawnienia
roles update AARegistrar --name AASekretariat      # zmiana nazwy (osoby zachowują rolę)
roles delete AASekretariat --force            # usunięcie (--force, bo ktoś ją ma)
whoami                                        # Twoje role i uprawnienia
```

## 5. Scenariusze do sprawdzenia

| Sprawdź | Jak | Oczekiwany wynik |
|---|---|---|
| Konto bez roli nie loguje się | `users create ewa` (bez `--role`), potem `login -u ewa` | „to konto nie ma żadnej roli AdminAxis” |
| Rola daje dostęp | jako admin `users set-roles ewa AAAdmin`, potem `login -u ewa`, `users list` | logowanie i lista działają |
| Rola daje tylko swoje uprawnienia | `roles create AAPodglad --permission users.view`, `users set-roles ewa AAPodglad`, `login -u ewa`, `users list`, potem `users create test` | lista działa; zakładanie: „brak uprawnienia "users.create"” |
| Bez nadawania sobie więcej | jako `ewa` z rolą, która ma `users.set_roles`, spróbuj `users set-roles ewa AAAdmin` | błąd: AAAdmin nadaje tylko SuperAdmin |
| Usunięcie roli działa od razu | w drugim oknie zalogowana `ewa`; jako admin `roles delete AAPodglad --force`; w drugim `users list` | „sesja wygasła albo jest nieważna” |
| Role wbudowane są chronione | `roles delete AAAdmin`, `roles update SuperAdmin --description x` | czytelne błędy |
| Odebranie roli działa od razu | w **drugim oknie** zaloguj się jako `ewa`; w pierwszym (admin) `users set-roles ewa`; w drugim `users list` | „sesja wygasła albo jest nieważna” |
| Konta 0 nie da się „zdegradować” | `users set-roles admin` | błąd: konto 0 ma zawsze wszystkie uprawnienia |
| Tryb wybiera się raz | `directory-services setup internal` drugi raz | błąd: baza już skonfigurowana |
| Samoobsługa | `users create kasia`, `login -u kasia` (zmiana hasła tymczasowego), `profile show`, `profile set-mobile "+48 600 100 200"`, `users list` | dane i nowa komórka; `users` niedostępne |
| Zgłoszenie zmiany | jako `kasia`: `profile request --surname Kowalska`; jako admin: `users requests`, `users approve NR`, `users show kasia` | nowe nazwisko i nazwa; `profile requests` u kasi: „zatwierdzone (admin)” |
| Hasło tymczasowe | `users create test --role AAAdmin`, potem `login -u test` | prośba o nowe hasło, potem logowanie |
| Link do hasła | `users send-reset-link jan`; link z e-maila otworzyć w przeglądarce (albo `password-reset link LINK`) | nowe hasło działa; drugi raz ten sam link – „link wygasł albo został już użyty” |
| Kod SMS | wyloguj się, `password-reset sms jan` (osoba z komórką, bez roli administratora) | SMS z kodem, nowe hasło działa; dla administratora SMS nie przychodzi, a odpowiedź jest taka sama |
| Usuwanie tylko wyłączonych | `users remove test`, potem `users disable test`, `users remove test` | najpierw błąd „jest włączone”, potem usunięte |
| Walidacja | `users create Jan` (zła wielkość liter), `users create ola` bez imienia/nazwiska/e-maila, `users create ola --role AAMagic`, krótkie hasło, `roles create Kierownicy` | czytelne błędy po polsku |
| Restart serwera | `sudo systemctl restart adminaxis`, potem `whoami` | sesja działa dalej (sesje są w bazie danych), tryb zapamiętany |
| Restart całej VM | `sudo reboot`, po ~30 s `adminaxis`, `users list` | konta i role są |

## 6. OpenLDAP (w konsoli po zalogowaniu kontem 0; awaryjnie z sudo)

Stan i logi widzi konto z uprawnieniem `system.view` (konto 0, AAAdmin), naprawy – tylko konto 0, na serwerze. Gdy AdminAxis albo OpenLDAP nie działa (nie da się zalogować), te same polecenia z `sudo adminaxis …`.

```bash
ldap status                                # stan kontenera, konto 0
ldap logs --tail 50                        # logi OpenLDAP
ldap repair                                # naprawa / ponowne wdrożenie, dane zostają (konto 0)
sudo adminaxis ldap reset-admin-password   # nowe hasło konta 0 – także gdy go nie pamiętasz
```

Test awarii (dane powinny przetrwać):

```bash
sudo k3s kubectl -n adminaxis-system delete statefulset openldap
adminaxis users list                       # błąd: katalog niedostępny
sudo adminaxis ldap repair
adminaxis users list                       # wszystko wraca
```

## 6a. Baza danych PostgreSQL (tak samo jak OpenLDAP)

```bash
db status                                  # stan, szyfrowane połączenie, wersja schematu, aktywne sesje
db logs --tail 50                          # logi PostgreSQL
db repair                                  # naprawa, dane zostają (konto 0)
sudo adminaxis db status                   # awaryjnie, gdy AdminAxis nie działa
```

Test: sesja przetrwa restart. Zaloguj się (`adminaxis login`), potem `sudo systemctl restart adminaxis` albo nawet `sudo reboot` – po chwili `adminaxis whoami` działa bez ponownego logowania.

Test awarii bazy:

```bash
sudo k3s kubectl -n adminaxis-system delete statefulset postgres
adminaxis whoami                           # błąd: baza danych nie odpowiada
sudo adminaxis db repair                   # awaryjnie – bez bazy nie da się zalogować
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

## 8. Panel webowy

W przeglądarce: `https://ADRES-SERWERA:8443/` (ostrzeżenie o certyfikacie: na razie samopodpisany, można zaakceptować).

Do sprawdzenia:
- logowanie: puste pola, złe hasło, dobre hasło; przełącznik DARK/LIGHT (zapamiętuje się);
- konto z hasłem tymczasowym (`users create` / `users reset-password`): panel prosi o własne hasło, pokazuje wymagania domeny i od razu loguje;
- odświeżenie strony (F5) – sesja zostaje; ikona w prawym górnym rogu wylogowuje;
- kafelek **Moje konto**: dane, zmiana komórki, zmiana hasła, zgłoszenie zmiany imienia/nazwiska/stanowiska i jego wycofanie; zatwierdzenie w konsoli (`users approve NR`) widać w panelu po odświeżeniu;
- kafelek **Użytkownicy** – widzi go konto 0 i każdy z uprawnieniem „Przeglądanie kont” (`users.view`):
  - zakładka **Konta**: lista z wyszukiwaniem, stany (wyłączone, hasło tymczasowe, bez roli); kliknięcie osoby – jej dane i role; pola wyboru ról i „Zapisz role” (uprawnienie `users.set_roles`); AAAdmin nadaje i odbiera tylko konto 0 (u innych pole jest zablokowane z wyjaśnieniem); zmianę widać w konsoli: `users list`;
  - **Nowe konto** (uprawnienie `users.create`): pola z gwiazdką (imię, nazwisko, e-mail, login, hasło i jego powtórzenie) są obowiązkowe – bez nich komunikat „Wypełnij pola obowiązkowe.” i czerwone obramowanie pustych pól; nazwa wyświetlana wypełnia się sama (wyszarzone „Imię Nazwisko”, z zachowaniem wielkości liter), a przy automatycznych adresach e-mail także adres (wyszarzone login@domena); login podpowiada serwer według wzorca loginów (zajęty – z numerem i wyjaśnieniem pod polem; w AD sprawdzany w całej domenie), w AD wybór jednostki (OU), hasło tymczasowe wpisane albo „Wygeneruj hasło” (pokazuje je do przekazania), role – konto pojawia się na liście; sprawdzenie: `users show LOGIN`, logowanie tym kontem prosi o własne hasło;
  - w szczegółach osoby sekcja **Konto**: „Zmień dane” (`users.edit`), „Wyślij link do hasła” (e-mail z linkiem ważnym godzinę; przycisk nieaktywny z wyjaśnieniem, gdy konto nie ma e-maila albo poczta nie jest ustawiona) i „Hasło stałe” – wpisuje je osoba stojąca obok, bez zmiany przy logowaniu (`users.reset_password`), „Wyłącz” / „Włącz” (`users.disable`, z potwierdzeniem) i „Usuń” (`users.delete`, tylko wyłączone konto, z potwierdzeniem); przyciski są nieaktywne z wyjaśnieniem przy koncie 0, własnym koncie, kontach z AAAdmin (dla innych niż konto 0) i osobach z uprawnieniami, których nie masz; konta chronione (administratorzy domeny, konto serwisowe) odrzuca serwer z czytelnym komunikatem;
  - zakładka **Źródło kont** (tylko konto 0 – `admin`): panel **Adresy e-mail** – „wpisywane ręcznie” albo „tworzone automatycznie: login@domena” (domyślnie domena AD z gałęzi startowej; w kreatorze AD krok 6); panel **Wzorzec loginów** – „Zmień wzorzec”: kolejność, ile liter z imienia i nazwiska, znak między nimi, numer przy powtórce (jedna/dwie cyfry, od 1 albo 2), „najpierw więcej liter imienia”; przykłady zmieniają się od razu, zapis dopiero przyciskiem (sprawdzenie: `directory-services status`, `users suggest-login Jan Kowalski`); przy pierwszym podłączaniu AD wzorzec jest krokiem 5 kreatora; przy nieskonfigurowanej bazie wybór źródła kont – Active Directory albo wbudowany katalog (wbudowany wymaga potwierdzenia); formularz AD: bez pliku CA test kończy się komunikatem o niezaufanym CA, z plikiem (`.cer` albo `.crt`) – wynik testu; zmiana pola po teście blokuje zapis do ponownego testu; po zapisie stan połączenia i „Zmień ustawienia”.

## 8a. SMS

```bash
adminaxis sms status                       # stan modułu (konto 0, sms.send albo sms.history)
sudo k3s kubectl -n adminaxis-system get pods -l app.kubernetes.io/name=sms   # kontener skryptu: Running
# inicjalizacja (konto 0) – skrypt dla Huawei B593 jest w repozytorium: sms/huawei-b593/send_sms.py
adminaxis sms setup --script send_sms.py --address ADRES-ROUTERA --test-phone TWOJ-NUMER
adminaxis sms confirm KOD                  # kod z SMS-a
adminaxis sms contacts                     # osoby z numerem komórki
adminaxis sms send -m "Test" -u LOGIN -p TWOJ-NUMER
adminaxis sms history
```

Do sprawdzenia w panelu (kafelek **SMS**): przed inicjalizacją jest tylko zakładka **Inicjalizacja** (konto 0; inni widzą „Moduł nieaktywny”), po wpisaniu kodu – **Wyślij**, **Historia** i **Konfiguracja**. Zakładka **Wyślij** (wybór osób, „Inne numery”, licznik znaków i części SMS-a, wynik dla każdego numeru), **Historia** („wysłano 2 z 3”, powody błędów), **Inicjalizacja** / **Konfiguracja** (tylko konto 0: zły kod zmniejsza liczbę prób, „Przerwij”, „Zainicjalizuj ponownie” z zachowaniem skryptu i hasła). Konto bez `sms.send` i `sms.history` nie widzi kafelka.

## 8c. Poczta i reset hasła przez osobę

```
adminaxis mail status                       # konto 0
adminaxis mail set --host smtp.firma.pl --port 587 --security starttls --login adminaxis@firma.pl \
  --from adminaxis@firma.pl --panel-url https://ADRES-SERWERA:8443   # zapyta o hasło; przed zapisem łączy się i loguje
adminaxis mail test TWOJ-ADRES              # wiadomość testowa
adminaxis users send-reset-link LOGIN       # link do ustawienia hasła
adminaxis password-reset sms LOGIN          # bez logowania: kod SMS i nowe hasło
```

Do sprawdzenia w panelu: kafelek **Poczta** (tylko konto 0) – zły port, złe szyfrowanie i złe hasło dają czytelny błąd, nic się nie zapisuje; „Wiadomość testowa” dochodzi. W **Użytkownicy** → osoba → „Wyślij link do hasła” → potwierdzenie → „Wysłano link na adres … (ważny do …)”. Link z e-maila otwiera ekran „Ustaw nowe hasło” z wymaganiami domeny; po zapisie – logowanie z wpisanym loginem; drugie otwarcie linku – „link wygasł”. Na ekranie logowania (gdy moduł SMS działa) jest „Nie pamiętam hasła”: login → „Wyślij kod SMS” → kod i nowe hasło 2×. Administratorzy (konto 0, AAAdmin, administratorzy domeny) tej drogi nie mają.

## 8b. Certyfikaty (urząd certyfikacji, step-ca)

```bash
adminaxis ca status                        # stan urzędu, step-ca i certyfikatu panelu
adminaxis ca init --out firma-root-ca.key  # konto 0: krok 1 – klucz główny do pliku (zapyta o hasło 2×)
adminaxis ca confirm --key firma-root-ca.key   # krok 2 – sprawdza kopię i uruchamia step-ca
adminaxis ca cancel                        # porzuca niepotwierdzoną inicjalizację
adminaxis ca root -o firma-root-ca.crt     # certyfikat główny do zainstalowania na komputerach
curl -k https://ADRES-SERWERA:8443/ca.crt  # to samo bez logowania
sudo adminaxis ca deploy                   # naprawa: uruchamia step-ca od nowa
sudo k3s kubectl -n adminaxis-system get pods step-ca-0   # Running
```

Do sprawdzenia w panelu (kafelek **Certyfikaty**, konto 0 albo uprawnienie `ca.view`): przed inicjalizacją jest tylko zakładka **Inicjalizacja** (domena z AD, hasło 2×, plik klucza pobiera się sam). Potem: zły plik i złe hasło dają czytelny błąd, działa „Zacznij od nowa”. Po potwierdzeniu: **Certyfikat główny** (pobranie, odcisk, instrukcje) i **Konfiguracja** (stan step-ca, certyfikat panelu „z urzędu certyfikacji”). Po zainstalowaniu certyfikatu głównego i odświeżeniu strony (F5) przeglądarka nie ostrzega przy adresie z nazwą serwera w domenie.

## 9. Z innego komputera w LAN (opcjonalnie)

Na swoim komputerze (Linux), z binarką `adminaxis` pobraną z GitHub Releases:

```bash
scp TWOJ-LOGIN@ADRES-SERWERA:/var/lib/adminaxis/tls/cert.pem adminaxis-ca.pem
adminaxis login --server https://ADRES-SERWERA:8443 --ca-cert adminaxis-ca.pem
adminaxis users list
```

## 10. Od zera

Wszystko usunąć (AdminAxis, OpenLDAP, konta; k3s zostaje) i zainstalować na nowo – np. żeby jeszcze raz przejść „pierwszy krok”:

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | sudo bash -s -- --uninstall
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | sudo bash
```

Nowe hasło admina pokaże instalator na końcu (i będzie w pliku z punktu 0).
