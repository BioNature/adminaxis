#!/usr/bin/env bash
# AdminAxis – instalator pojedynczego węzła (k3s + Control Plane).
#
# Uruchamiany jako root WEWNĄTRZ przygotowanego kontenera LXC (Proxmox)
# albo maszyny wirtualnej. Wymagania wobec LXC: docs/INSTALACJA.md, punkt 2.
#
#   curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | bash
#
# Co robi:
#   1. sprawdza system (dystrybucja, architektura, RAM, dysk, porty)
#      i ustawienia kontenera LXC wymagane przez k3s,
#   2. instaluje brakujące pakiety,
#   3. instaluje k3s (jeden węzeł) i czeka, aż będzie gotowy,
#   4. pobiera binarkę adminaxis z GitHub Releases i sprawdza sumę SHA-256,
#   5. zakłada usługę systemd "adminaxis" (Control Plane na porcie 8443),
#   6. otwiera port w zaporze (firewalld/ufw, jeśli działa),
#   7. sprawdza, czy wszystko odpowiada, i wypisuje dane logowania.
#
# Skrypt można uruchomić ponownie: zaktualizuje binarkę, zachowa hasło konta 0
# i pominie k3s, jeśli już działa. Opcje: install.sh --help
#
# Docelowo instalacją k3s zajmie się samo "adminaxis install" (Control Plane);
# ten skrypt jest wtedy tylko cienkim etapem startowym.

set -Eeuo pipefail

REPO="BioNature/adminaxis"
INSTALL_BIN="/usr/local/bin/adminaxis"
CONF_DIR="/etc/adminaxis"
ENV_FILE="${CONF_DIR}/adminaxis.env"
DATA_DIR="/var/lib/adminaxis"
CERT_FILE="${DATA_DIR}/tls/cert.pem"
UNIT_FILE="/etc/systemd/system/adminaxis.service"
LOG_FILE="/var/log/adminaxis-install.log"
PORT=8443

ADMINAXIS_VERSION="${ADMINAXIS_VERSION:-latest}"
K3S_VERSION="${K3S_VERSION:-}"
BINARY_FILE=""
BINARY_URL=""
UNINSTALL=0
UNINSTALL_K3S=0
SKIP_K3S=0
FORCE=0

# --- wyjście na ekran ---------------------------------------------------------

if [[ -t 1 ]]; then
	C_B=$'\e[1m' C_G=$'\e[32m' C_Y=$'\e[33m' C_R=$'\e[31m' C_C=$'\e[36m' C_0=$'\e[0m'
else
	C_B="" C_G="" C_Y="" C_R="" C_C="" C_0=""
fi
STEP=0
step() { STEP=$((STEP + 1)); printf '\n%s[%d] %s%s\n' "$C_B$C_C" "$STEP" "$*" "$C_0"; }
ok()   { printf '    %s✓%s %s\n' "$C_G" "$C_0" "$*"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '    %s! %s%s\n' "$C_Y" "$*" "$C_0"; }
die()  { printf '\n%sBŁĄD: %s%s\n' "$C_R$C_B" "$*" "$C_0" >&2; exit 1; }
trap 'die "polecenie w linii $LINENO zakończyło się błędem (pełny log: $LOG_FILE)"' ERR

usage() {
	cat <<EOF
AdminAxis – instalator pojedynczego węzła

Użycie: install.sh [opcje]

  --version vX.Y.Z    wersja AdminAxis (domyślnie: najnowsza)
  --k3s-version V     wersja k3s, np. v1.34.2+k3s1 (domyślnie: kanał stable)
  --skip-k3s          nie instaluj k3s (tylko Control Plane)
  --binary PLIK       użyj lokalnej binarki zamiast pobierać z GitHuba
  --binary-url URL    pobierz binarkę z podanego adresu (testy)
  --force             kontynuuj mimo ostrzeżeń o nieobsługiwanym systemie
  --uninstall         usuń AdminAxis (k3s zostaje)
  --uninstall-all     usuń AdminAxis i k3s ze wszystkimi danymi klastra
  -h, --help          ta pomoc

Zmienne środowiskowe:
  GITHUB_TOKEN               token GitHub (tylko gdyby repozytorium było prywatne)
  ADMINAXIS_ADMIN_PASSWORD   własne hasło konta 0 (domyślnie losowe)
EOF
}

while [[ $# -gt 0 ]]; do
	case "$1" in
		--version) ADMINAXIS_VERSION="${2:?brak wartości dla --version}"; shift 2 ;;
		--k3s-version) K3S_VERSION="${2:?brak wartości dla --k3s-version}"; shift 2 ;;
		--skip-k3s) SKIP_K3S=1; shift ;;
		--binary) BINARY_FILE="${2:?brak wartości dla --binary}"; shift 2 ;;
		--binary-url) BINARY_URL="${2:?brak wartości dla --binary-url}"; shift 2 ;;
		--force) FORCE=1; shift ;;
		--uninstall) UNINSTALL=1; shift ;;
		--uninstall-all) UNINSTALL=1; UNINSTALL_K3S=1; shift ;;
		-h | --help) usage; exit 0 ;;
		*) usage >&2; die "nieznana opcja: $1" ;;
	esac
done

[[ $EUID -eq 0 ]] || die "uruchom jako root (np. sudo bash install.sh)"

# Wszystko, co widać na ekranie, trafia też do logu.
# Log zawiera hasło konta 0 (podsumowanie na końcu), więc tylko dla root.
mkdir -p "$(dirname "$LOG_FILE")"
touch "$LOG_FILE"
chmod 0600 "$LOG_FILE"
exec > >(tee -a "$LOG_FILE") 2>&1
printf '\n===== %s: install.sh %s =====\n' "$(date -Is)" "$*" >>"$LOG_FILE"

# --- odinstalowanie -----------------------------------------------------------

if [[ $UNINSTALL -eq 1 ]]; then
	step "Usuwanie AdminAxis"
	systemctl disable --now adminaxis.service 2>/dev/null || true
	rm -f "$UNIT_FILE" "$INSTALL_BIN" /etc/profile.d/adminaxis.sh
	systemctl daemon-reload
	rm -rf "$CONF_DIR" "$DATA_DIR"
	ok "usunięto usługę, binarkę, konfigurację i dane AdminAxis"
	if [[ $UNINSTALL_K3S -eq 1 ]]; then
		if [[ -x /usr/local/bin/k3s-uninstall.sh ]]; then
			/usr/local/bin/k3s-uninstall.sh
			ok "usunięto k3s"
		else
			info "k3s nie jest zainstalowany"
		fi
	else
		info "k3s zostaje (usuń go: install.sh --uninstall-all)"
	fi
	exit 0
fi

# --- 1. sprawdzenie systemu ----------------------------------------------------

step "Sprawdzanie systemu"

case "$(uname -m)" in
	x86_64 | amd64) ARCH=amd64 ;;
	aarch64 | arm64) ARCH=arm64 ;;
	*) die "nieobsługiwana architektura procesora: $(uname -m) (obsługiwane: x86_64, arm64)" ;;
esac

[[ -r /etc/os-release ]] || die "brak /etc/os-release – nie rozpoznaję systemu"
# shellcheck disable=SC1091
. /etc/os-release
OS_ID="${ID:-unknown}"
OS_MAJOR="${VERSION_ID%%.*}"
case "$OS_ID" in
	rocky | almalinux | rhel | centos | ol) PKG=dnf; MIN_MAJOR=9 ;;
	debian) PKG=apt; MIN_MAJOR=12 ;;
	ubuntu) PKG=apt; MIN_MAJOR=22 ;;
	*) PKG=""; MIN_MAJOR=0 ;;
esac
if [[ -z "$PKG" ]]; then
	[[ $FORCE -eq 1 ]] || die "system ${PRETTY_NAME:-$OS_ID} nie jest obsługiwany (Rocky/Alma/RHEL 9+, Debian 12+, Ubuntu 22.04+). Użyj --force na własne ryzyko."
	warn "nieobsługiwany system ${PRETTY_NAME:-$OS_ID} – kontynuuję (--force)"
	if command -v dnf >/dev/null; then PKG=dnf; elif command -v apt-get >/dev/null; then PKG=apt; else die "nie znalazłem dnf ani apt-get"; fi
elif [[ "${OS_MAJOR:-0}" -lt $MIN_MAJOR ]]; then
	[[ $FORCE -eq 1 ]] || die "${PRETTY_NAME} jest za stary (minimum: wersja $MIN_MAJOR). Użyj --force na własne ryzyko."
	warn "${PRETTY_NAME} jest starszy niż zalecany – kontynuuję (--force)"
fi
ok "system: ${PRETTY_NAME:-$OS_ID}, architektura: $ARCH"

command -v systemctl >/dev/null && [[ -d /run/systemd/system ]] || die "system musi działać pod systemd"

VIRT="$(systemd-detect-virt 2>/dev/null || true)"
IN_LXC=0
if [[ "$VIRT" == "lxc" ]] || grep -qa 'container=lxc' /proc/1/environ 2>/dev/null; then
	IN_LXC=1
	# Kontener przygotowuje administrator w Proxmoxie. Sprawdzamy ustawienia,
	# bez których k3s nie wystartuje, i zbieramy wszystkie braki naraz.
	LXC_PROBLEMS=()
	# Kontener nieuprzywilejowany mapuje root (0) na inny UID hosta.
	if awk '$1 == 0 && $2 != 0 { found = 1 } END { exit !found }' /proc/self/uid_map; then
		die "to jest NIEuprzywilejowany kontener LXC – k3s w nim nie zadziała. Utwórz kontener z odznaczoną opcją 'Unprivileged container' (docs/INSTALACJA.md, punkt 2)."
	fi
	# Domyślny profil Proxmoxa to "lxc-container-default-cgns (enforce)".
	for aa in /proc/self/attr/apparmor/current /proc/self/attr/current; do
		[[ -r $aa ]] || continue
		aa_label="$(tr -d '\0' <"$aa" 2>/dev/null)" || aa_label=""
		if [[ "$aa_label" == *"(enforce)"* ]]; then
			LXC_PROBLEMS+=("AppArmor ogranicza kontener ($aa_label) – brak: lxc.apparmor.profile: unconfined")
		fi
		break
	done
	ipf="$(cat /proc/sys/net/ipv4/ip_forward)"
	if ! (echo "$ipf" >/proc/sys/net/ipv4/ip_forward) 2>/dev/null; then
		LXC_PROBLEMS+=("/proc/sys jest tylko do odczytu – brak: lxc.mount.auto: proc:rw sys:rw")
	fi
	if [[ ! -d /sys/module/br_netfilter ]]; then
		LXC_PROBLEMS+=("moduł jądra br_netfilter nie jest załadowany na hoście")
	fi
	if ! grep -qw overlay /proc/filesystems; then
		LXC_PROBLEMS+=("moduł jądra overlay nie jest załadowany na hoście")
	fi
	if [[ ${#LXC_PROBLEMS[@]} -gt 0 ]]; then
		printf '\n%sKontener LXC nie jest gotowy dla k3s:%s\n' "$C_R$C_B" "$C_0"
		printf '  - %s\n' "${LXC_PROBLEMS[@]}"
		cat <<'EOF'

  Popraw to na HOŚCIE Proxmox (Shell węzła), zamień 105 na numer kontenera:

    printf 'overlay\nbr_netfilter\n' > /etc/modules-load.d/adminaxis-k3s.conf
    modprobe overlay; modprobe br_netfilter
    pct set 105 --features nesting=1,keyctl=1
    printf '%s\n' 'lxc.apparmor.profile: unconfined' 'lxc.cgroup2.devices.allow: a' 'lxc.cap.drop:' 'lxc.mount.auto: proc:rw sys:rw' 'lxc.mount.entry: /dev/kmsg dev/kmsg none defaults,bind,create=file' >> /etc/pve/lxc/105.conf
    pct reboot 105

  Potem uruchom instalator ponownie. Szczegóły: docs/INSTALACJA.md, punkt 2.
EOF
		die "kontener LXC wymaga zmian w konfiguracji (powyżej)"
	fi
	if [[ ! -e /dev/kmsg ]]; then
		warn "brak /dev/kmsg – tworzę dowiązanie do /dev/console (lepiej dodać lxc.mount.entry w konfiguracji kontenera)"
		printf 'L /dev/kmsg - - - - /dev/console\n' >/etc/tmpfiles.d/adminaxis-kmsg.conf
		systemd-tmpfiles --create /etc/tmpfiles.d/adminaxis-kmsg.conf
	fi
	[[ -e /dev/kmsg ]] || die "/dev/kmsg nadal nie istnieje – k3s (kubelet) nie wystartuje"
	ok "środowisko: uprzywilejowany kontener LXC z ustawieniami dla k3s"
elif [[ -n "$VIRT" && "$VIRT" != "none" ]]; then
	ok "środowisko: maszyna wirtualna ($VIRT)"
else
	ok "środowisko: fizyczny serwer"
fi

MEM_MB=$(awk '/^MemTotal:/ { print int($2 / 1024) }' /proc/meminfo)
if [[ $MEM_MB -lt 1500 ]]; then
	die "za mało pamięci RAM: ${MEM_MB} MB (minimum 2 GB, zalecane 4 GB)"
elif [[ $MEM_MB -lt 3500 ]]; then
	warn "pamięć RAM: ${MEM_MB} MB – wystarczy na start, zalecane 4 GB"
else
	ok "pamięć RAM: ${MEM_MB} MB"
fi

DISK_GB=$(df -Pk /var | awk 'NR == 2 { print int($4 / 1024 / 1024) }')
if [[ $DISK_GB -lt 5 ]]; then
	die "za mało miejsca na dysku w /var: ${DISK_GB} GB wolne (minimum 10 GB, zalecane 30 GB)"
elif [[ $DISK_GB -lt 15 ]]; then
	warn "wolne miejsce w /var: ${DISK_GB} GB – zalecane co najmniej 30 GB"
else
	ok "wolne miejsce w /var: ${DISK_GB} GB"
fi

if command -v ss >/dev/null; then
	for p in 6443 "$PORT"; do
		owner="$(ss -Hltnp "sport = :$p" 2>/dev/null | sed -n 's/.*users:(("\([^"]*\)".*/\1/p')" || true
		owner="${owner%%$'\n'*}"
		if [[ -n "$owner" && "$owner" != "k3s-server" && "$owner" != "k3s" && "$owner" != "adminaxis" ]]; then
			die "port $p jest zajęty przez proces \"$owner\""
		fi
	done
	ok "porty 6443 (k3s) i $PORT (AdminAxis) są wolne albo zajęte przez AdminAxis/k3s"
fi

curl_ok=0
command -v curl >/dev/null && curl_ok=1

# --- 2. pakiety ----------------------------------------------------------------

step "Instalowanie pakietów"
NEED=()
[[ $curl_ok -eq 1 ]] || NEED+=(curl)
command -v tar >/dev/null || NEED+=(tar)
[[ -s /etc/ssl/certs/ca-certificates.crt || -s /etc/pki/tls/certs/ca-bundle.crt ]] || NEED+=(ca-certificates)
command -v ss >/dev/null || NEED+=(iproute2)
if [[ -n "${GITHUB_TOKEN:-}" ]] && ! command -v jq >/dev/null; then NEED+=(jq); fi
if [[ ${#NEED[@]} -eq 0 ]]; then
	ok "wszystkie potrzebne pakiety są już zainstalowane"
else
	info "instaluję: ${NEED[*]}"
	if [[ $PKG == dnf ]]; then
		# na RHEL pakiet nazywa się "iproute", nie "iproute2"
		dnf -y -q install "${NEED[@]/iproute2/iproute}"
	else
		export DEBIAN_FRONTEND=noninteractive
		apt-get update -qq
		apt-get install -y -qq "${NEED[@]}"
	fi
	ok "pakiety zainstalowane"
fi

# --- 3. k3s ----------------------------------------------------------------------

K3S="/usr/local/bin/k3s"

wait_k3s_ready() {
	info "czekam, aż węzeł k3s będzie gotowy (do 5 minut) …"
	local ready=0
	for _ in $(seq 1 60); do
		if $K3S kubectl get nodes --no-headers 2>/dev/null | grep -w Ready >/dev/null; then ready=1; break; fi
		sleep 5
	done
	if [[ $ready -ne 1 ]]; then
		journalctl -u k3s --no-pager -n 40 || true
		die "k3s nie osiągnął stanu Ready w 5 minut (powyżej ostatnie wpisy z journalctl -u k3s)"
	fi
	ok "k3s działa: $($K3S --version | awk 'NR == 1')"
}
if [[ $SKIP_K3S -eq 1 ]]; then
	step "k3s – pominięte (--skip-k3s)"
elif [[ -x $K3S ]] && systemctl is-active --quiet k3s; then
	step "k3s"
	info "k3s jest już zainstalowany – pomijam instalację"
	wait_k3s_ready
else
	step "Instalowanie k3s (jeden węzeł)"
	K3S_ARGS=(server --write-kubeconfig-mode 0600)

	# containerd potrzebuje overlayfs na dysku z danymi. Gdy nie działa
	# (np. starszy ZFS pod kontenerem), przechodzimy na wolniejszy "native".
	mkdir -p /var/lib/rancher
	probe="$(mktemp -d -p /var/lib/rancher)"
	mkdir -p "$probe"/{lower,upper,work,merged}
	if mount -t overlay overlay -o "lowerdir=$probe/lower,upperdir=$probe/upper,workdir=$probe/work" "$probe/merged" 2>/dev/null; then
		umount "$probe/merged"
		ok "overlayfs działa"
	else
		K3S_ARGS+=(--snapshotter native)
		warn "overlayfs nie działa na tym dysku – k3s użyje trybu \"native\" (wolniejszy, ale działa)"
	fi
	rm -rf "$probe"

	if [[ $IN_LXC -eq 1 ]]; then
		# W LXC kube-proxy nie może zmienić nf_conntrack_max (to ustawienie hosta).
		K3S_ARGS+=(--kube-proxy-arg conntrack-max-per-core=0)
	fi

	info "pobieram instalator k3s z https://get.k3s.io …"
	k3s_installer="$(mktemp)"
	curl -fsSL --retry 3 https://get.k3s.io -o "$k3s_installer"
	env INSTALL_K3S_VERSION="$K3S_VERSION" INSTALL_K3S_CHANNEL=stable \
		INSTALL_K3S_EXEC="${K3S_ARGS[*]}" sh "$k3s_installer"
	rm -f "$k3s_installer"

	wait_k3s_ready
fi

# --- 4. binarka adminaxis -----------------------------------------------------------

step "Pobieranie AdminAxis"
tmp="$(mktemp -d)"
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT
ASSET="adminaxis-linux-${ARCH}"

gh_api() { # gh_api ŚCIEŻKA [nagłówek Accept] -> stdout
	curl -fsSL --retry 3 -H "Authorization: Bearer ${GITHUB_TOKEN}" \
		-H "Accept: ${2:-application/vnd.github+json}" "https://api.github.com$1"
}

if [[ -n "$BINARY_FILE" ]]; then
	[[ -f "$BINARY_FILE" ]] || die "nie ma pliku $BINARY_FILE"
	cp "$BINARY_FILE" "$tmp/adminaxis"
	ok "lokalna binarka: $BINARY_FILE (bez sprawdzania sumy kontrolnej)"
elif [[ -n "$BINARY_URL" ]]; then
	curl -fsSL --retry 3 "$BINARY_URL" -o "$tmp/adminaxis"
	ok "pobrano z $BINARY_URL (bez sprawdzania sumy kontrolnej)"
else
	if [[ "$ADMINAXIS_VERSION" == latest ]]; then rel_path="latest"; else rel_path="tags/${ADMINAXIS_VERSION}"; fi
	if [[ -n "${GITHUB_TOKEN:-}" ]]; then
		# Repozytorium prywatne: pliki z wydania tylko przez API z tokenem.
		gh_api "/repos/${REPO}/releases/${rel_path}" >"$tmp/release.json" ||
			die "nie mogę odczytać wydania $ADMINAXIS_VERSION z github.com/$REPO (sprawdź GITHUB_TOKEN)"
		tag="$(jq -r .tag_name "$tmp/release.json")"
		for name in "$ASSET" SHA256SUMS; do
			id="$(jq -r --arg n "$name" '.assets[] | select(.name == $n) | .id' "$tmp/release.json")"
			[[ -n "$id" ]] || die "wydanie $tag nie zawiera pliku $name"
			gh_api "/repos/${REPO}/releases/assets/${id}" application/octet-stream >"$tmp/$name"
		done
	else
		if [[ "$ADMINAXIS_VERSION" == latest ]]; then
			base="https://github.com/${REPO}/releases/latest/download"
		else
			base="https://github.com/${REPO}/releases/download/${ADMINAXIS_VERSION}"
		fi
		curl -fsSL --retry 3 "$base/$ASSET" -o "$tmp/$ASSET" ||
			die "nie mogę pobrać $base/$ASSET – sprawdź połączenie z internetem i czy wersja $ADMINAXIS_VERSION istnieje (github.com/$REPO/releases)"
		curl -fsSL --retry 3 "$base/SHA256SUMS" -o "$tmp/SHA256SUMS"
	fi
	(cd "$tmp" && grep " ${ASSET}\$" SHA256SUMS | sha256sum -c --quiet -) ||
		die "suma kontrolna SHA-256 pliku $ASSET się nie zgadza – plik uszkodzony albo podmieniony"
	mv "$tmp/$ASSET" "$tmp/adminaxis"
	ok "suma kontrolna SHA-256 zgodna"
fi
chmod 0755 "$tmp/adminaxis"
"$tmp/adminaxis" version >/dev/null || die "pobrana binarka nie uruchamia się na tym systemie"
was_running=0
systemctl is-active --quiet adminaxis 2>/dev/null && was_running=1
install -m 0755 "$tmp/adminaxis" "$INSTALL_BIN"
ok "zainstalowano $INSTALL_BIN ($("$INSTALL_BIN" version))"
# Na Rocky/RHEL PATH roota nie zawiera /usr/local/bin (tam są adminaxis i k3s).
cat >/etc/profile.d/adminaxis.sh <<'EOF'
# AdminAxis: polecenia adminaxis, k3s i kubectl są w /usr/local/bin
case ":$PATH:" in *:/usr/local/bin:*) ;; *) PATH="$PATH:/usr/local/bin"; export PATH ;; esac
EOF
PATH_NOTE=0
case ":$PATH:" in *:/usr/local/bin:*) ;; *) PATH_NOTE=1 ;; esac

# --- 5. usługa systemd --------------------------------------------------------------

step "Konfigurowanie usługi adminaxis"
install -d -m 0700 "$CONF_DIR" "$DATA_DIR"
if [[ -f "$ENV_FILE" ]] && grep -q '^ADMINAXIS_ADMIN_PASSWORD=' "$ENV_FILE"; then
	ok "konfiguracja $ENV_FILE już istnieje – hasło konta 0 bez zmian"
	PW_NEW=0
else
	if [[ -n "${ADMINAXIS_ADMIN_PASSWORD:-}" ]]; then
		pw="$ADMINAXIS_ADMIN_PASSWORD"
	else
		pw="$(head -c 48 /dev/urandom | base64 | tr -d '/+=\n')"
		pw="${pw:0:24}"
	fi
	umask 077
	cat >"$ENV_FILE" <<EOF
# AdminAxis Control Plane – konfiguracja (czyta ją usługa adminaxis.service)
# Hasło konta 0 (login: admin). Po zmianie: systemctl restart adminaxis
ADMINAXIS_ADMIN_PASSWORD=${pw}
ADMINAXIS_ADDR=:${PORT}
EOF
	umask 022
	PW_NEW=1
	ok "zapisano konfigurację w $ENV_FILE (dostęp tylko dla root)"
fi

cat >"$UNIT_FILE" <<'EOF'
[Unit]
Description=AdminAxis Control Plane
Documentation=https://github.com/BioNature/adminaxis
After=network-online.target k3s.service
Wants=network-online.target

[Service]
Type=simple
EnvironmentFile=/etc/adminaxis/adminaxis.env
ExecStart=/usr/local/bin/adminaxis serve --addr ${ADMINAXIS_ADDR} --dev-cert-dir /var/lib/adminaxis/tls
Restart=on-failure
RestartSec=5
NoNewPrivileges=yes

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --quiet adminaxis.service
if [[ $was_running -eq 1 ]]; then
	systemctl restart adminaxis.service
	ok "usługa adminaxis zrestartowana z nową binarką"
else
	systemctl start adminaxis.service
	ok "usługa adminaxis uruchomiona i włączona przy starcie systemu"
fi

# --- 6. zapora -------------------------------------------------------------------------

step "Zapora sieciowa"
if systemctl is-active --quiet firewalld 2>/dev/null; then
	firewall-cmd -q --permanent --add-port="${PORT}/tcp"
	# ruch wewnątrz klastra k3s (pody i usługi) – zalecenie z dokumentacji k3s
	firewall-cmd -q --permanent --zone=trusted --add-source=10.42.0.0/16
	firewall-cmd -q --permanent --zone=trusted --add-source=10.43.0.0/16
	firewall-cmd -q --reload
	ok "firewalld: otwarto port ${PORT}/tcp, sieci k3s dodane do strefy trusted"
elif command -v ufw >/dev/null && ufw status 2>/dev/null | grep '^Status: active' >/dev/null; then
	ufw allow "${PORT}/tcp" >/dev/null
	ufw allow from 10.42.0.0/16 >/dev/null
	ufw allow from 10.43.0.0/16 >/dev/null
	ok "ufw: otwarto port ${PORT}/tcp i sieci k3s"
else
	ok "żadna zapora nie działa – nic do zmiany"
fi

# --- 7. sprawdzenie ------------------------------------------------------------------

step "Sprawdzanie działania"
up=0
for _ in $(seq 1 30); do
	if [[ -s "$CERT_FILE" ]] && curl -fsS --cacert "$CERT_FILE" "https://127.0.0.1:${PORT}/healthz" >/dev/null 2>&1; then
		up=1
		break
	fi
	sleep 1
done
if [[ $up -ne 1 ]]; then
	journalctl -u adminaxis --no-pager -n 30 || true
	die "Control Plane nie odpowiada na https://127.0.0.1:${PORT}/healthz (powyżej ostatnie wpisy z journalctl -u adminaxis)"
fi
ok "Control Plane odpowiada na porcie ${PORT}"
if [[ $SKIP_K3S -eq 0 ]]; then
	ok "k3s: $($K3S kubectl get nodes --no-headers | awk '{ print $1 " – " $2 }')"
fi

IP="$(hostname -I 2>/dev/null | awk '{ print $1 }')"
[[ -n "$IP" ]] || IP="$(ip -4 route get 1.1.1.1 2>/dev/null | sed -n 's/.* src \([0-9.]*\).*/\1/p')"
[[ -n "$IP" ]] || IP="<adres-ip-serwera>"
FPR="$(openssl x509 -in "$CERT_FILE" -noout -fingerprint -sha256 2>/dev/null | cut -d= -f2 || true)"

printf '\n%s==========================================================%s\n' "$C_G$C_B" "$C_0"
printf '%s AdminAxis zainstalowany%s\n' "$C_G$C_B" "$C_0"
printf '%s==========================================================%s\n\n' "$C_G$C_B" "$C_0"
printf '  Adres API:     https://%s:%s\n' "$IP" "$PORT"
printf '  Login:         admin\n'
if [[ $PW_NEW -eq 1 ]]; then
	printf '  Hasło:         %s%s%s\n' "$C_B" "$pw" "$C_0"
	printf '                 (zapisane w %s – zapisz je też w menedżerze haseł)\n' "$ENV_FILE"
else
	printf '  Hasło:         bez zmian (w %s)\n' "$ENV_FILE"
fi
printf '  Certyfikat:    %s\n' "$CERT_FILE"
[[ -z "$FPR" ]] || printf '  SHA-256:       %s\n' "$FPR"
cat <<EOF

  Sprawdzenie na tym serwerze (jako root):
    adminaxis login          (login: admin, hasło jak wyżej)
    adminaxis users list

  Przydatne polecenia:
    systemctl status adminaxis       stan usługi
    journalctl -u adminaxis -f       logi Control Plane
    k3s kubectl get pods -A          stan klastra k3s

  Panelu webowego jeszcze nie ma – na razie API i CLI.
  Log instalacji: $LOG_FILE
EOF
if [[ $PATH_NOTE -eq 1 ]]; then
	cat <<EOF

  ${C_Y}Uwaga:${C_0} polecenia adminaxis i k3s zadziałają w nowej sesji terminala
  (albo od razu po wpisaniu: source /etc/profile.d/adminaxis.sh).
EOF
fi
