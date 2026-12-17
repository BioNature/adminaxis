# Instalacja AdminAxis – jeden węzeł (Proxmox LXC)

Instrukcja dla osoby, która zna Proxmoxa z poziomu GUI, ale nie musi znać Kubernetesa ani Linuksa w szczegółach. Całość to **jedno polecenie** wklejone w konsolę Proxmoxa; reszta dzieje się automatycznie.

> **Stan projektu (grudzień 2026):** instalujesz rdzeń – klaster k3s i Control Plane z API do logowania i listy użytkowników. **Panelu webowego jeszcze nie ma**, obsługa jest przez polecenie `adminaxis` w terminalu. Użytkownicy są na razie trzymani w pamięci – po restarcie zostaje tylko konto 0 (`admin`). OpenLDAP, step-ca i moduły dojdą w kolejnych wersjach.

---

## 1. Co zostanie zainstalowane

```
Serwer Proxmox (host)
└── Kontener LXC „adminaxis” (Rocky Linux 9, uprzywilejowany)
    ├── k3s – jednowęzłowy Kubernetes (port 6443, tylko lokalnie)
    │   └── tu w przyszłości: OpenLDAP, step-ca, moduły
    └── usługa systemd „adminaxis” – Control Plane (API na porcie 8443, HTTPS)
```

- **k3s** to lekki Kubernetes. AdminAxis od początku działa na nim, żeby później nie przenosić usług pod działającą firmą (decyzja w `plan-backendu.md`).
- **Control Plane** to jeden plik `adminaxis` uruchamiany przez systemd **obok** k3s, nie w nim – bo to on będzie instalował i naprawiał k3s.

## 2. Czego potrzebujesz

| | Minimum | Zalecane |
|---|---|---|
| Proxmox VE | 8.x | 8.2 lub nowszy |
| CPU dla kontenera | 2 rdzenie | 2–4 rdzenie |
| RAM dla kontenera | 2 GB | **4 GB** |
| Dysk kontenera | 10 GB | **32 GB** |
| Sieć | dostęp do internetu w trakcie instalacji | adres stały (DHCP z rezerwacją albo `--ip`) |
| Twój czas | ok. 10 minut | |

Dodatkowo: dostęp do konsoli węzła Proxmox jako `root` (w GUI: **Datacenter → nazwa węzła → Shell**).

### Dlaczego kontener „uprzywilejowany” i czy to bezpieczne?

k3s uruchamia własne kontenery, więc potrzebuje w LXC uprawnień, których zwykły (nieuprzywilejowany) kontener nie daje. **Uprzywilejowany kontener jest słabiej odizolowany od hosta** – root w kontenerze jest bardzo blisko roota na Proxmoxie.

- Na start, w zaufanej sieci firmowej (LAN) – akceptowalne.
- **Docelowo, u klienta, zalecana jest maszyna wirtualna (VM)** zamiast LXC: pełna izolacja, ten sam skrypt instalacyjny (patrz [ścieżka C](#7-ścieżka-c-maszyna-wirtualna-albo-zwykły-serwer)).

## 3. Repozytorium prywatne – token GitHub

> Ten punkt pomiń, jeśli repozytorium `BioNature/adminaxis` jest **publiczne**.

Pliki z prywatnego repozytorium da się pobrać tylko z tokenem. Utwórz go raz:

1. GitHub → zdjęcie profilu → **Settings → Developer settings → Personal access tokens → Fine-grained tokens → Generate new token**.
2. Nazwa: `adminaxis-instalacja`, ważność: np. 30 dni.
3. **Repository access → Only select repositories →** `BioNature/adminaxis`.
4. **Permissions → Repository permissions → Contents: Read-only.** Nic więcej.
5. **Generate token** i skopiuj go (zaczyna się od `github_pat_`).

W konsoli Proxmoxa, **przed** poleceniami z kroku 5, wpisz (wklej swój token):

```bash
export GITHUB_TOKEN=github_pat_TWÓJ_TOKEN
```

i do pobierania skryptu używaj wersji z tokenem (podana niżej przy każdym poleceniu). Token trafia tylko do instalatora i nie jest nigdzie zapisywany.

## 4. Przed startem: sprawdź nazwy w Proxmoxie

Skrypt ma rozsądne ustawienia domyślne. Sprawdź tylko, czy pasują do Twojego Proxmoxa:

| Ustawienie | Domyślnie | Gdzie sprawdzić w GUI | Opcja skryptu |
|---|---|---|---|
| Magazyn na dysk kontenera | `local-lvm` | drzewo po lewej, pod węzłem (np. `local-lvm`, `local-zfs`) | `--storage` |
| Magazyn na szablony | `local` | jw. – ten, który ma „CT Templates” | `--template-storage` |
| Mostek sieciowy | `vmbr0` | węzeł → **System → Network** | `--bridge` |
| Adres IP | DHCP | – | `--ip ADRES-SERWERA/24 --gw ADRES-BRAMY` |

Jeśli coś się nie zgadza, skrypt sam to wykryje i powie, którą opcję poprawić – nic nie zostanie utworzone.

## 5. Ścieżka A (zalecana): jeden skrypt na hoście Proxmox

### Krok 1 – otwórz konsolę węzła

W GUI Proxmoxa: **Datacenter → nazwa węzła → Shell** (albo SSH na serwer Proxmox jako `root`).

### Krok 2 – pobierz skrypt

Repozytorium publiczne:

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/proxmox-create-lxc.sh -o proxmox-create-lxc.sh
```

Repozytorium prywatne (po `export GITHUB_TOKEN=…` z punktu 3):

```bash
curl -fsSL -H "Authorization: Bearer $GITHUB_TOKEN" https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/proxmox-create-lxc.sh -o proxmox-create-lxc.sh
```

Możesz go przejrzeć przed uruchomieniem: `less proxmox-create-lxc.sh` (wyjście: `q`).

### Krok 3 – uruchom

Z ustawieniami domyślnymi (DHCP):

```bash
bash proxmox-create-lxc.sh
```

albo ze stałym adresem i innym magazynem – przykład:

```bash
bash proxmox-create-lxc.sh --ip ADRES-SERWERA/24 --gw ADRES-BRAMY --storage local-zfs
```

Wszystkie opcje: `bash proxmox-create-lxc.sh --help`.

Skrypt pokaże podsumowanie i zapyta **„Kontynuować? [t/N]”** – wpisz `t` i Enter. Dalej działa sam (zwykle 3–6 minut, zależnie od łącza):

```
[1] Sprawdzanie hosta Proxmox
[2] Moduły jądra na hoście            ← overlay i br_netfilter (potrzebne k3s)
[3] Szablon systemu                   ← pobiera Rocky Linux 9, jeśli go nie ma
[4] Tworzenie kontenera 105
[5] Uruchamianie kontenera
[6] Instalowanie AdminAxis w kontenerze
      [1] Sprawdzanie systemu
      [2] Instalowanie pakietów
      [3] Instalowanie k3s (jeden węzeł)
      [4] Pobieranie AdminAxis           ← z GitHub Releases, ze sprawdzeniem SHA-256
      [5] Konfigurowanie usługi adminaxis
      [6] Zapora sieciowa
      [7] Sprawdzanie działania
```

### Krok 4 – zapisz dane logowania

Na końcu zobaczysz:

```
==========================================================
 AdminAxis zainstalowany
==========================================================

  Adres API:     https://ADRES-SERWERA:8443
  Login:         admin
  Hasło:         W9hbzCc9XjPqi2UBXfC5BrEM
  Certyfikat:    /var/lib/adminaxis/tls/cert.pem
  SHA-256:       A5:E5:E9:…
```

**Zapisz hasło w menedżerze haseł.** Gdybyś je zgubił, odczytasz je na hoście Proxmox:

```bash
pct exec 105 -- grep PASSWORD /etc/adminaxis/adminaxis.env
```

(`105` zamień na numer swojego kontenera.)

### Krok 5 – sprawdź, czy działa

```bash
pct enter 105                 # wejście do kontenera (wyjście: exit)
adminaxis login               # login: admin, hasło z kroku 4
adminaxis users list
k3s kubectl get nodes         # STATUS powinien być „Ready”
```

Oczekiwany wynik:

```
Zalogowano jako admin. Sesja ważna do 2026-12-18 03:12.
LOGIN  NAZWA                    E-MAIL  UTWORZONO
admin  Konto 0 (administrator)  -       2026-12-17 15:12
NAME        STATUS   ROLES           AGE   VERSION
adminaxis   Ready    control-plane   4m    v1.37.3+k3s1
```

Gotowe.

## 6. Ścieżka B: kontener tworzony ręcznie w GUI

Jeśli wolisz klikać zamiast uruchamiać skrypt na hoście:

1. **Na hoście Proxmox** (Shell węzła) włącz moduły jądra:
   ```bash
   printf 'overlay\nbr_netfilter\n' > /etc/modules-load.d/adminaxis-k3s.conf
   modprobe overlay; modprobe br_netfilter
   ```
2. Pobierz szablon: węzeł → `local` → **CT Templates → Templates →** `rockylinux-9-default` → Download.
3. **Create CT:**
   - General: **odznacz „Unprivileged container”**, ustaw hasło roota.
   - Template: `rockylinux-9-default…`
   - Disks: 32 GB · CPU: 2 · Memory: 4096 MB, **Swap: 0**
   - Network: `vmbr0`, DHCP albo stały adres
   - Confirm: **nie** zaznaczaj „Start after created”.
4. Kontener → **Options → Features:** zaznacz **nesting** i **keyctl**.
5. Na hoście dopisz do `/etc/pve/lxc/<NUMER>.conf` (np. `nano /etc/pve/lxc/105.conf`):
   ```
   lxc.apparmor.profile: unconfined
   lxc.cgroup2.devices.allow: a
   lxc.cap.drop:
   lxc.mount.auto: proc:rw sys:rw
   lxc.mount.entry: /dev/kmsg dev/kmsg none defaults,bind,create=file
   ```
6. Uruchom kontener, otwórz jego **Console**, zaloguj się jako `root` i uruchom instalator:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | bash
   ```
   Repozytorium prywatne:
   ```bash
   export GITHUB_TOKEN=github_pat_TWÓJ_TOKEN
   curl -fsSL -H "Authorization: Bearer $GITHUB_TOKEN" https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | bash
   ```
7. Dalej jak w ścieżce A, kroki 4–5.

## 7. Ścieżka C: maszyna wirtualna albo zwykły serwer

Zalecane docelowo (pełna izolacja). Obsługiwane systemy: **Rocky Linux / AlmaLinux / RHEL 9+, Debian 12+, Ubuntu 22.04+**.

1. Zainstaluj system (bez GUI), daj mu 2 CPU, 4 GB RAM, 32 GB dysku i dostęp do internetu.
2. Zaloguj się jako `root` (albo `sudo -i`) i uruchom to samo polecenie co w ścieżce B, krok 6.

Nic więcej nie trzeba ustawiać – skrypt sam rozpozna, że działa w VM, i (na Rocky/RHEL) doinstaluje polityki SELinux dla k3s.

## 8. Po instalacji

### Gdzie co jest

| Co | Gdzie |
|---|---|
| Polecenie `adminaxis` (serwer + CLI) | `/usr/local/bin/adminaxis` |
| Konfiguracja i hasło konta 0 | `/etc/adminaxis/adminaxis.env` (tylko root) |
| Certyfikat HTTPS (tymczasowy, samopodpisany) | `/var/lib/adminaxis/tls/` |
| Usługa | `adminaxis.service` (systemd) |
| k3s | usługa `k3s.service`, dane w `/var/lib/rancher/k3s/` |
| Log instalacji | `/var/log/adminaxis-install.log` (tylko root – zawiera hasło) |

### Codzienne polecenia (w kontenerze, jako root)

```bash
systemctl status adminaxis      # czy Control Plane działa
journalctl -u adminaxis -f      # logi na żywo (wyjście: Ctrl+C)
systemctl restart adminaxis     # restart Control Plane
k3s kubectl get pods -A         # co działa w klastrze
adminaxis version               # zainstalowana wersja
```

### Zmiana hasła konta 0

```bash
nano /etc/adminaxis/adminaxis.env      # zmień ADMINAXIS_ADMIN_PASSWORD=…
systemctl restart adminaxis
```

### Dostęp z innego komputera w sieci

API jest dostępne pod `https://<adres-kontenera>:8443`. Certyfikat jest na razie samopodpisany (docelowo wyda go step-ca), więc na drugim komputerze trzeba wskazać go ręcznie:

```bash
scp root@<adres-kontenera>:/var/lib/adminaxis/tls/cert.pem adminaxis-ca.pem
adminaxis login --server https://<adres-kontenera>:8443 --ca-cert adminaxis-ca.pem
```

## 9. Aktualizacja

Uruchom instalator jeszcze raz (w kontenerze):

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | bash
```

Pobierze najnowszą wersję, zrestartuje usługę i **zachowa hasło konta 0**. k3s, który już działa, zostaje bez zmian. Konkretna wersja: `… | bash -s -- --version v0.1.0`.

## 10. Odinstalowanie

W kontenerze:

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | bash -s -- --uninstall       # tylko AdminAxis
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | bash -s -- --uninstall-all   # AdminAxis + k3s
```

Albo po prostu usuń cały kontener w Proxmoxie: kontener → **More → Remove**. Moduły jądra na hoście możesz zostawić (nie przeszkadzają) albo usunąć plik `/etc/modules-load.d/adminaxis-k3s.conf`.

## 11. Gdy coś pójdzie nie tak

Instalator przy błędzie zatrzymuje się i pisze, co poprawić. Pełny przebieg jest w `/var/log/adminaxis-install.log`.

| Komunikat / objaw | Przyczyna | Co zrobić |
|---|---|---|
| „to jest NIEuprzywilejowany kontener LXC” | kontener utworzony z zaznaczonym „Unprivileged” | utwórz nowy skryptem ze ścieżki A albo według ścieżki B (odznacz „Unprivileged”) |
| „kontener nie ma dostępu do internetu” | brak DHCP, zła brama albo DNS | `pct enter <NUMER>`, sprawdź `ip a` i `ping 1.1.1.1`; przy stałym IP podaj `--gw` |
| „nie ma magazynu …” / „nie ma mostka …” | inna nazwa w Twoim Proxmoxie | patrz tabela w punkcie 4 |
| „overlayfs nie działa – tryb native” | dysk kontenera na starszym ZFS | to tylko ostrzeżenie, instalacja działa dalej (wolniej startują kontenery w k3s) |
| „k3s nie osiągnął stanu Ready” | zwykle brak ustawień LXC z punktu 6.5 albo modułów z 6.1 | sprawdź `/etc/pve/lxc/<NUMER>.conf`, zrestartuj kontener, uruchom instalator ponownie |
| „port 8443 jest zajęty” | inna usługa używa portu | zatrzymaj ją albo zmień `ADMINAXIS_ADDR` w `/etc/adminaxis/adminaxis.env` |
| `adminaxis: command not found` | bieżąca sesja terminala nie zna jeszcze `/usr/local/bin` | wyloguj się i zaloguj ponownie albo `source /etc/profile.d/adminaxis.sh` |
| błąd certyfikatu po zmianie adresu IP | certyfikat zawiera adresy z dnia instalacji | `rm -r /var/lib/adminaxis/tls && systemctl restart adminaxis` (powstanie nowy) |
| „nie mogę pobrać … repozytorium jest prywatne?” | brak tokenu | punkt 3 |

Instalator można bezpiecznie uruchamiać wiele razy – po poprawce po prostu uruchom go jeszcze raz.

## 12. Co zostało przetestowane

| Środowisko | Wynik |
|---|---|
| VM KVM, **Rocky Linux 9.9**, SELinux włączony | ✅ instalacja (ok. 70 s), logowanie CLI, dostęp z zewnątrz, restart VM, ponowne uruchomienie, odinstalowanie |
| VM KVM, **Debian 12.15** | ✅ instalacja, logowanie CLI, ponowne uruchomienie (także po przerwanej instalacji) |
| **Proxmox LXC** (`proxmox-create-lxc.sh`, ścieżki A i B) | ⚠️ **jeszcze nie przetestowane na prawdziwym Proxmoxie** – ustawienia LXC pochodzą z dokumentacji k3s i Proxmoxa. Pierwsza instalacja jest jednocześnie testem; w razie problemu zachowaj `/var/log/adminaxis-install.log` i wynik skryptu. |
