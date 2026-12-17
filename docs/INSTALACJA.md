# Instalacja AdminAxis – jeden węzeł w kontenerze LXC (Proxmox)

Instrukcja dla osoby, która zna Proxmoxa z poziomu GUI. Kontener LXC przygotowujesz sam (punkt 2), a AdminAxis instalujesz w nim **jednym poleceniem** (punkt 3). Instalator pobiera AdminAxis z GitHuba, instaluje wszystko, czego potrzebuje, i na końcu sprawdza, czy działa.

> **Stan projektu (grudzień 2026):** instalujesz rdzeń – klaster k3s i Control Plane z API do logowania i listy użytkowników. **Panelu webowego jeszcze nie ma**, obsługa jest przez polecenie `adminaxis` w terminalu. Użytkownicy są na razie trzymani w pamięci – po restarcie zostaje tylko konto 0 (`admin`). OpenLDAP, step-ca i moduły dojdą w kolejnych wersjach.

---

## 1. Co zostanie zainstalowane

```
Serwer Proxmox (host)
└── Twój kontener LXC (uprzywilejowany)
    ├── k3s – jednowęzłowy Kubernetes (port 6443, tylko lokalnie)
    │   └── tu w przyszłości: OpenLDAP, step-ca, moduły
    └── usługa systemd „adminaxis” – Control Plane (API na porcie 8443, HTTPS)
```

- **k3s** to lekki Kubernetes. AdminAxis od początku działa na nim, żeby później nie przenosić usług pod działającą firmą.
- **Control Plane** to jeden plik `adminaxis` uruchamiany przez systemd **obok** k3s, nie w nim – bo to on będzie instalował i naprawiał k3s.

## 2. Wymagania wobec kontenera LXC

Instalator sam sprawdza te ustawienia. Jeśli czegoś brakuje, **zatrzymuje się przed instalacją** i wypisuje polecenia do wklejenia na hoście.

### 2.1. Parametry kontenera

| | Minimum | Zalecane |
|---|---|---|
| Typ | **uprzywilejowany** (odznaczone „Unprivileged container”) | |
| System (szablon) | Rocky Linux 9, AlmaLinux 9, Debian 12, Ubuntu 22.04/24.04 | **Rocky Linux 9** (`rockylinux-9-default`) |
| CPU | 2 rdzenie | 2–4 |
| RAM | 2 GB | **4 GB**, swap 0 |
| Dysk | 10 GB | **32 GB** |
| Sieć | dostęp do internetu w trakcie instalacji | stały adres IP (albo rezerwacja DHCP) |
| Opcje (Options → Features) | **nesting** i **keyctl** zaznaczone | |

### 2.2. Ustawienia na hoście Proxmox

Wykonaj raz, w konsoli **hosta** (GUI: **Datacenter → nazwa węzła → Shell**). W poleceniach zamień `105` na numer swojego kontenera.

**Moduły jądra** (kontener korzysta z jądra hosta, więc ładuje się je na hoście):

```bash
printf 'overlay\nbr_netfilter\n' > /etc/modules-load.d/adminaxis-k3s.conf
modprobe overlay; modprobe br_netfilter
```

**Opcje kontenera** (to samo co zaznaczenie nesting i keyctl w GUI):

```bash
pct set 105 --features nesting=1,keyctl=1
```

**Dodatkowa konfiguracja LXC** – dopisz na końcu pliku `/etc/pve/lxc/105.conf` (np. `nano /etc/pve/lxc/105.conf`):

```
lxc.apparmor.profile: unconfined
lxc.cgroup2.devices.allow: a
lxc.cap.drop:
lxc.mount.auto: proc:rw sys:rw
lxc.mount.entry: /dev/kmsg dev/kmsg none defaults,bind,create=file
```

albo jednym poleceniem:

```bash
printf '%s\n' 'lxc.apparmor.profile: unconfined' 'lxc.cgroup2.devices.allow: a' 'lxc.cap.drop:' 'lxc.mount.auto: proc:rw sys:rw' 'lxc.mount.entry: /dev/kmsg dev/kmsg none defaults,bind,create=file' >> /etc/pve/lxc/105.conf
```

Po zmianach uruchom kontener ponownie: `pct reboot 105` (albo w GUI: **Reboot**).

| Ustawienie | Po co k3s go potrzebuje |
|---|---|
| uprzywilejowany kontener | k3s uruchamia własne kontenery i zarządza siecią – w kontenerze nieuprzywilejowanym brakuje mu uprawnień |
| nesting, keyctl | kontenery wewnątrz kontenera |
| `apparmor.profile: unconfined` | domyślny profil AppArmor Proxmoxa blokuje operacje k3s |
| `cgroup2.devices.allow: a`, `cap.drop:` | dostęp do urządzeń i uprawnień systemowych |
| `mount.auto: proc:rw sys:rw` | k3s zmienia ustawienia sieci jądra |
| `/dev/kmsg` | wymaga go kubelet (część k3s) |
| moduły `overlay`, `br_netfilter` | system plików kontenerów i sieć klastra |

### Czy uprzywilejowany kontener jest bezpieczny?

Jest **słabiej odizolowany od hosta** – root w kontenerze jest bardzo blisko roota na Proxmoxie. Na start, w zaufanej sieci firmowej (LAN), jest to akceptowalne. **Docelowo, u klienta, zalecana jest maszyna wirtualna** – ten sam instalator działa w niej bez żadnych zmian (punkt 6).

## 3. Instalacja

### Krok 1 – wejdź do kontenera jako root

W GUI: kontener → **Console** (zaloguj się jako `root`), albo na hoście Proxmox: `pct enter 105`.

### Krok 2 – uruchom instalator

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | bash
```

> Jeśli pojawi się `curl: command not found`, najpierw: `dnf -y install curl` (Rocky/Alma) albo `apt-get update && apt-get install -y curl` (Debian/Ubuntu).
>
> Wolisz przejrzeć skrypt przed uruchomieniem? `curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh -o install.sh`, potem `less install.sh` (wyjście: `q`) i `bash install.sh`.

Instalator działa sam, zwykle 2–5 minut (zależnie od łącza):

```
[1] Sprawdzanie systemu              ← system, RAM, dysk, porty, ustawienia LXC
[2] Instalowanie pakietów
[3] Instalowanie k3s (jeden węzeł)
[4] Pobieranie AdminAxis             ← z GitHub Releases, ze sprawdzeniem sumy SHA-256
[5] Konfigurowanie usługi adminaxis
[6] Zapora sieciowa
[7] Sprawdzanie działania
```

Jeśli w kroku [1] kontener nie spełnia wymagań, zobaczysz listę braków i gotowe polecenia dla hosta – wykonaj je, zrestartuj kontener i uruchom instalator jeszcze raz.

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

**Zapisz hasło w menedżerze haseł.** Gdybyś je zgubił, odczytasz je w kontenerze:

```bash
grep PASSWORD /etc/adminaxis/adminaxis.env
```

### Krok 4 – sprawdź, czy działa

W kontenerze:

```bash
adminaxis login               # login: admin, hasło z kroku 3
adminaxis users list
k3s kubectl get nodes         # STATUS powinien być „Ready”
```

> Jeśli `adminaxis: command not found` – zamknij konsolę i otwórz ją ponownie (albo wpisz `source /etc/profile.d/adminaxis.sh`).

Oczekiwany wynik:

```
Zalogowano jako admin. Sesja ważna do 2026-12-18 03:12.
LOGIN  NAZWA                    E-MAIL  UTWORZONO
admin  Konto 0 (administrator)  -       2026-12-17 15:12
NAME        STATUS   ROLES           AGE   VERSION
adminaxis   Ready    control-plane   4m    v1.37.3+k3s1
```

Gotowe.

## 4. Po instalacji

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

## 5. Aktualizacja i odinstalowanie

**Aktualizacja** – uruchom instalator jeszcze raz (w kontenerze):

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | bash
```

Pobierze najnowszą wersję, zrestartuje usługę i **zachowa hasło konta 0**. k3s, który już działa, zostaje bez zmian. Konkretna wersja: `… | bash -s -- --version v0.1.0`.

**Odinstalowanie** (w kontenerze):

```bash
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | bash -s -- --uninstall       # tylko AdminAxis
curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | bash -s -- --uninstall-all   # AdminAxis + k3s
```

Albo usuń cały kontener w Proxmoxie. Moduły jądra na hoście możesz zostawić (nie przeszkadzają) albo usunąć plik `/etc/modules-load.d/adminaxis-k3s.conf`.

Wszystkie opcje instalatora: `bash install.sh --help`.

## 6. Maszyna wirtualna albo zwykły serwer

Zamiast LXC możesz użyć VM (zalecane docelowo) albo fizycznego serwera z systemem z tabeli w punkcie 2.1. Punkt 2.2 wtedy pomijasz – wystarczy krok 2 z punktu 3, wykonany jako `root` (albo po `sudo -i`). Na Rocky/RHEL instalator sam doinstaluje polityki SELinux dla k3s.

## 7. Gdy coś pójdzie nie tak

Instalator przy błędzie zatrzymuje się i pisze, co poprawić. Pełny przebieg jest w `/var/log/adminaxis-install.log`. Instalator można bezpiecznie uruchamiać wiele razy – po poprawce po prostu uruchom go jeszcze raz.

| Komunikat / objaw | Przyczyna | Co zrobić |
|---|---|---|
| „to jest NIEuprzywilejowany kontener LXC” | kontener utworzony z zaznaczonym „Unprivileged container” | tej opcji nie da się zmienić w istniejącym kontenerze – utwórz nowy z odznaczoną opcją albo przywróć kopię zapasową jako uprzywilejowany |
| „Kontener LXC nie jest gotowy dla k3s” + lista | brak ustawień z punktu 2.2 | wykonaj wypisane polecenia na hoście, `pct reboot <NUMER>`, uruchom instalator ponownie |
| „overlayfs nie działa – tryb native” | dysk kontenera na starszym ZFS | to tylko ostrzeżenie, instalacja działa dalej (wolniej startują kontenery w k3s) |
| „k3s nie osiągnął stanu Ready” | zwykle ustawienia LXC albo brak internetu | sprawdź punkt 2.2 i `journalctl -u k3s -n 50`, uruchom instalator ponownie |
| `curl: (6) Could not resolve host` | brak DNS / internetu w kontenerze | sprawdź `ping 1.1.1.1` i ustawienia DNS kontenera (GUI: kontener → DNS) |
| „port 8443 jest zajęty” | inna usługa używa portu | zatrzymaj ją albo zmień `ADMINAXIS_ADDR` w `/etc/adminaxis/adminaxis.env` |
| `adminaxis: command not found` | bieżąca sesja terminala nie zna jeszcze `/usr/local/bin` | zamknij i otwórz konsolę albo `source /etc/profile.d/adminaxis.sh` |
| błąd certyfikatu po zmianie adresu IP | certyfikat zawiera adresy z dnia instalacji | `rm -r /var/lib/adminaxis/tls && systemctl restart adminaxis` (powstanie nowy) |

## 8. Co zostało przetestowane

| Środowisko | Wynik |
|---|---|
| VM KVM, **Rocky Linux 9.9**, SELinux włączony | ✅ instalacja (ok. 70 s), logowanie CLI, dostęp z zewnątrz, restart VM, ponowne uruchomienie, odinstalowanie |
| VM KVM, **Debian 12.15** | ✅ instalacja, logowanie CLI, ponowne uruchomienie (także po przerwanej instalacji) |
| Wykrywanie braków w konfiguracji LXC | ✅ sprawdzone w kontenerach testowych (nieuprzywilejowany, AppArmor, `/proc/sys`, moduły jądra) |
| **Proxmox LXC** – pełna instalacja | ⚠️ **jeszcze nie przetestowane na prawdziwym Proxmoxie** – ustawienia LXC pochodzą z dokumentacji k3s i Proxmoxa. W razie problemu zachowaj `/var/log/adminaxis-install.log` i wynik instalatora. |
