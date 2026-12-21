#!/usr/bin/env bash
# AdminAxis – instalator pojedynczego węzła (k3s + Control Plane).
#
# Uruchamiany przez sudo (użytkownik z grupy wheel/sudo) albo jako root,
# w maszynie wirtualnej (np. VM w Proxmoxie) albo na
# zwykłym serwerze. Wymagania wobec VM: docs/INSTALACJA.md, punkt 2.
# Kontenery (LXC, Docker itp.) nie są obsługiwane.
#
#   curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/install.sh | sudo bash
#
# Co robi:
#   1. sprawdza system (dystrybucja, architektura, RAM, dysk, porty),
#   2. instaluje brakujące pakiety,
#   3. instaluje k3s (jeden węzeł) i czeka, aż będzie gotowy,
#   4. pobiera binarkę adminaxis i obrazy usług z GitHub Releases, sprawdza SHA-256,
#   5. wdraża w k3s wewnętrzny OpenLDAP (konto 0) i bazę danych PostgreSQL,
#   6. zakłada usługę systemd "adminaxis" (Control Plane na porcie 8443),
#   7. otwiera port w zaporze (firewalld/ufw, jeśli działa),
#   8. sprawdza, czy wszystko odpowiada, i wypisuje dane logowania.
#
# Skrypt można uruchomić ponownie: zaktualizuje binarkę, zachowa hasło konta 0
# i pominie k3s, jeśli już działa. Opcje: install.sh --help
#
# Docelowo instalacją k3s zajmie się samo "adminaxis install" (Control Plane);
# ten skrypt jest wtedy tylko cienkim etapem startowym.

set -Eeuo pipefail

REPO="BioNature/adminaxis"
INSTALL_BIN="/usr/local/bin/adminaxis"
OPERATOR_GROUP="adminaxis"
WRAPPER_MARK="adminaxis-wrapper (install.sh)"
SUDOERS_FILE="/etc/sudoers.d/adminaxis"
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
LDAP_IMAGE_FILE=""
PG_IMAGE_FILE=""
SMS_IMAGE_FILE=""
CA_IMAGE_FILE=""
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
  --openldap-image PLIK  lokalny obraz OpenLDAP (wymagany z --binary/--binary-url)
  --postgres-image PLIK  lokalny obraz PostgreSQL (wymagany z --binary/--binary-url)
  --sms-image PLIK    lokalny obraz modułu SMS (wymagany z --binary/--binary-url)
  --step-ca-image PLIK  lokalny obraz step-ca (wymagany z --binary/--binary-url)
  --force             kontynuuj mimo ostrzeżeń o nieobsługiwanym systemie
  --uninstall         usuń AdminAxis (k3s zostaje)
  --uninstall-all     usuń AdminAxis i k3s ze wszystkimi danymi klastra
  -h, --help          ta pomoc

Zmienne środowiskowe:
  GITHUB_TOKEN               token GitHub (tylko gdyby repozytorium było prywatne)
  ADMINAXIS_ADMIN_PASSWORD   własne hasło konta 0 (domyślnie losowe)
EOF
}

# Dowiązanie /usr/bin/NAZWA -> /usr/local/bin/NAZWA. Nie nadpisuje programu
# z pakietu systemowego o tej samej nazwie.
add_link() {
	local src="/usr/local/bin/$1" dst="/usr/bin/$1"
	[[ -e "$src" ]] || return 0
	if [[ -L "$dst" || ! -e "$dst" ]]; then
		ln -sfn "$src" "$dst"
	fi
}
remove_link() {
	local dst="/usr/bin/$1"
	if [[ -L "$dst" && "$(readlink "$dst")" == "/usr/local/bin/$1" ]]; then rm -f "$dst"; fi
	if [[ -f "$dst" && ! -L "$dst" ]] && grep -q "$WRAPPER_MARK" "$dst" 2>/dev/null; then rm -f "$dst"; fi
}

# /usr/bin/adminaxis: program w /usr/local/bin mogą uruchamiać tylko konta
# z grupy adminaxis (i root). Powłoka pomija plik, którego nie wolno wykonać,
# i trafia tu – osoba spoza grupy dostaje zrozumiały komunikat zamiast
# "Permission denied". "sudo adminaxis" też przechodzi tędy (secure_path).
add_wrapper() {
	local dst="/usr/bin/adminaxis"
	if [[ -e "$dst" && ! -L "$dst" ]] && ! grep -q "$WRAPPER_MARK" "$dst" 2>/dev/null; then
		return 0 # program o tej nazwie z innego źródła – nie ruszamy
	fi
	rm -f "$dst"
	cat >"$dst" <<WRAPPER
#!/bin/sh
# $WRAPPER_MARK
# AdminAxis na tym serwerze mogą uruchamiać tylko konta z grupy $OPERATOR_GROUP.
if [ -x "$INSTALL_BIN" ]; then
	exec "$INSTALL_BIN" "\$@"
fi
me="\$(id -un)"
if getent group "$OPERATOR_GROUP" | cut -d: -f4 | tr , '\n' | grep -qx "\$me"; then
	echo "AdminAxis: konto \$me jest już w grupie $OPERATOR_GROUP, ale ta sesja jeszcze tego nie wie – wyloguj się z serwera i zaloguj ponownie." >&2
else
	echo "AdminAxis: brak dostępu – na tym serwerze AdminAxis mogą uruchamiać tylko konta z grupy $OPERATOR_GROUP." >&2
	echo "Dodanie konta (administrator z sudo): sudo usermod -aG $OPERATOR_GROUP \$me – potem ponowne zalogowanie." >&2
fi
exit 126
WRAPPER
	chmod 0755 "$dst"
}

while [[ $# -gt 0 ]]; do
	case "$1" in
		--version) ADMINAXIS_VERSION="${2:?brak wartości dla --version}"; shift 2 ;;
		--k3s-version) K3S_VERSION="${2:?brak wartości dla --k3s-version}"; shift 2 ;;
		--skip-k3s) SKIP_K3S=1; shift ;;
		--binary) BINARY_FILE="${2:?brak wartości dla --binary}"; shift 2 ;;
		--binary-url) BINARY_URL="${2:?brak wartości dla --binary-url}"; shift 2 ;;
		--openldap-image) LDAP_IMAGE_FILE="${2:?brak wartości dla --openldap-image}"; shift 2 ;;
		--postgres-image) PG_IMAGE_FILE="${2:?brak wartości dla --postgres-image}"; shift 2 ;;
		--sms-image) SMS_IMAGE_FILE="${2:?brak wartości dla --sms-image}"; shift 2 ;;
		--step-ca-image) CA_IMAGE_FILE="${2:?brak wartości dla --step-ca-image}"; shift 2 ;;
		--force) FORCE=1; shift ;;
		--uninstall) UNINSTALL=1; shift ;;
		--uninstall-all) UNINSTALL=1; UNINSTALL_K3S=1; shift ;;
		-h | --help) usage; exit 0 ;;
		*) usage >&2; die "nieznana opcja: $1" ;;
	esac
done

[[ $EUID -eq 0 ]] || die "potrzebne uprawnienia administratora – uruchom przez sudo: curl -fsSL https://raw.githubusercontent.com/${REPO}/main/scripts/install.sh | sudo bash"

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
	if [[ -x /usr/local/bin/k3s ]] && systemctl is-active --quiet k3s 2>/dev/null; then
		# Wewnętrzny OpenLDAP i baza danych razem z danymi – bez konfiguracji
		# z /etc/adminaxis i tak nie dałoby się ich użyć.
		/usr/local/bin/k3s kubectl delete namespace adminaxis-system --ignore-not-found --wait=true --timeout=120s >/dev/null 2>&1 ||
			warn "nie udało się usunąć przestrzeni nazw adminaxis-system z k3s"
		/usr/local/bin/k3s ctr -n k8s.io images ls -q 2>/dev/null | grep -E '^localhost/adminaxis-(openldap|postgres|sms|step-ca):' |
			xargs -r /usr/local/bin/k3s ctr -n k8s.io images rm >/dev/null 2>&1 || true
		ok "usunięto wewnętrzny OpenLDAP, bazę danych, moduł SMS i step-ca z k3s (razem z danymi)"
	fi
	rm -f "$UNIT_FILE" "$INSTALL_BIN" /etc/profile.d/adminaxis.sh "$SUDOERS_FILE"
	groupdel "$OPERATOR_GROUP" 2>/dev/null || true
	remove_link adminaxis
	systemctl daemon-reload
	rm -rf "$CONF_DIR" "$DATA_DIR"
	ok "usunięto usługę, binarkę, konfigurację i dane AdminAxis"
	if [[ $UNINSTALL_K3S -eq 1 ]]; then
		if [[ -x /usr/local/bin/k3s-uninstall.sh ]]; then
			/usr/local/bin/k3s-uninstall.sh
			remove_link k3s
			remove_link kubectl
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

VIRT="$(systemd-detect-virt 2>/dev/null || true)"
[[ -n "$VIRT" ]] || VIRT=none
# k3s w kontenerze wymagałby zmian w jądrze i konfiguracji hosta – obsługujemy
# tylko maszyny wirtualne i zwykłe serwery.
if [[ "$VIRT" == "lxc" || "$VIRT" == "lxc-libvirt" ]] || systemd-detect-virt -cq 2>/dev/null ||
	grep -qa 'container=' /proc/1/environ 2>/dev/null; then
	ctype="$VIRT"
	[[ "$ctype" != none ]] || ctype="$(tr '\0' '\n' </proc/1/environ 2>/dev/null | sed -n 's/^container=//p')" || true
	die "AdminAxis nie instaluje się w kontenerze (wykryto: ${ctype:-kontener}). Użyj maszyny wirtualnej – docs/INSTALACJA.md, punkt 2."
elif [[ -n "$VIRT" && "$VIRT" != "none" ]]; then
	ok "środowisko: maszyna wirtualna ($VIRT)"
else
	ok "środowisko: fizyczny serwer"
fi

command -v systemctl >/dev/null && [[ -d /run/systemd/system ]] || die "system musi działać pod systemd"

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
# Agent QEMU: Proxmox pokazuje dzięki niemu adres IP VM i poprawnie ją wyłącza.
if [[ "$VIRT" == kvm || "$VIRT" == qemu ]] && ! command -v qemu-ga >/dev/null; then NEED+=(qemu-guest-agent); fi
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
if command -v qemu-ga >/dev/null; then
	# Startuje tylko, gdy VM ma włączoną opcję „QEMU Guest Agent” w Proxmoxie.
	systemctl start qemu-guest-agent 2>/dev/null || true
	if systemctl is-active --quiet qemu-guest-agent; then
		ok "agent QEMU działa"
	else
		info "agent QEMU zainstalowany – włącz w Proxmoxie: VM → Options → QEMU Guest Agent (zadziała po restarcie VM)"
	fi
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

# Ustawienia k3s od AdminAxis – osobny plik, który k3s czyta przy starcie.
# Traefik (wbudowany router HTTP k3s) jest wyłączony, dopóki moduły go nie
# potrzebują: inaczej porty 80/443 są otwarte w sieci z pominięciem zapory.
K3S_DROPIN="/etc/rancher/k3s/config.yaml.d/50-adminaxis.yaml"
K3S_CONFIG_CHANGED=0
write_k3s_config() {
	local want
	want="$(printf '%s\n' \
		'# Zarządzane przez instalator AdminAxis – zmiany zostaną nadpisane.' \
		'# Traefik wyłączony, dopóki moduły nie potrzebują routera HTTP (porty 80/443).' \
		'disable:' \
		'  - traefik')"
	if [[ -f $K3S_DROPIN ]] && [[ "$(cat "$K3S_DROPIN")" == "$want" ]]; then
		return
	fi
	install -d -m 0755 "$(dirname "$K3S_DROPIN")"
	printf '%s\n' "$want" >"$K3S_DROPIN"
	chmod 0644 "$K3S_DROPIN"
	sync # na dysk od razu – nagły zanik prądu nie zostawi pustego pliku
	K3S_CONFIG_CHANGED=1
}

# Usuwa Traefika z klastra, w którym już działał (instalacje sprzed v0.3.1).
remove_traefik() {
	if $K3S kubectl -n kube-system get helmchart traefik >/dev/null 2>&1 ||
		$K3S kubectl -n kube-system get helmchart traefik-crd >/dev/null 2>&1; then
		info "usuwam Traefika z klastra …"
		$K3S kubectl -n kube-system delete helmchart traefik traefik-crd --ignore-not-found --wait=true --timeout=180s >/dev/null ||
			warn "nie udało się usunąć Traefika – sprawdź: sudo k3s kubectl -n kube-system get helmchart"
	fi
	local gone=0
	for _ in $(seq 1 36); do
		if ! $K3S kubectl -n kube-system get service traefik >/dev/null 2>&1; then gone=1; break; fi
		sleep 5
	done
	if [[ $gone -eq 1 ]]; then
		ok "Traefik wyłączony – porty 80 i 443 zamknięte"
	else
		warn "usługa traefik wciąż istnieje – porty 80/443 mogą być otwarte (sprawdź: sudo k3s kubectl -n kube-system get svc)"
	fi
}
if [[ $SKIP_K3S -eq 1 ]]; then
	step "k3s – pominięte (--skip-k3s)"
elif [[ -x $K3S ]] && systemctl is-active --quiet k3s; then
	step "k3s"
	info "k3s jest już zainstalowany – pomijam instalację"
	write_k3s_config
	if [[ $K3S_CONFIG_CHANGED -eq 1 ]]; then
		info "zmieniono ustawienia k3s ($K3S_DROPIN) – restartuję k3s"
		systemctl restart k3s
	fi
	wait_k3s_ready
	remove_traefik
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
	write_k3s_config

	info "pobieram instalator k3s z https://get.k3s.io …"
	k3s_installer="$(mktemp)"
	curl -fsSL --retry 3 https://get.k3s.io -o "$k3s_installer"
	env INSTALL_K3S_VERSION="$K3S_VERSION" INSTALL_K3S_CHANNEL=stable \
		INSTALL_K3S_EXEC="${K3S_ARGS[*]}" sh "$k3s_installer"
	rm -f "$k3s_installer"

	wait_k3s_ready
	remove_traefik
fi

# --- 4. binarka adminaxis -----------------------------------------------------------

step "Pobieranie AdminAxis"
tmp="$(mktemp -d)"
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT
ASSET="adminaxis-linux-${ARCH}"
LDAP_ASSET="adminaxis-openldap-linux-${ARCH}.tar"
PG_ASSET="adminaxis-postgres-linux-${ARCH}.tar.gz"
SMS_ASSET="adminaxis-sms-linux-${ARCH}.tar.gz"
CA_ASSET="adminaxis-step-ca-linux-${ARCH}.tar.gz"

gh_api() { # gh_api ŚCIEŻKA [nagłówek Accept] -> stdout
	curl -fsSL --retry 3 -H "Authorization: Bearer ${GITHUB_TOKEN}" \
		-H "Accept: ${2:-application/vnd.github+json}" "https://api.github.com$1"
}

if [[ -n "$BINARY_FILE" || -n "$BINARY_URL" ]]; then
	[[ -n "$LDAP_IMAGE_FILE" ]] || die "z --binary/--binary-url podaj też --openldap-image PLIK"
	if [[ -n "$BINARY_FILE" ]]; then
		[[ -f "$BINARY_FILE" ]] || die "nie ma pliku $BINARY_FILE"
		cp "$BINARY_FILE" "$tmp/adminaxis"
		ok "lokalna binarka: $BINARY_FILE (bez sprawdzania sumy kontrolnej)"
	else
		curl -fsSL --retry 3 "$BINARY_URL" -o "$tmp/adminaxis"
		ok "pobrano z $BINARY_URL (bez sprawdzania sumy kontrolnej)"
	fi
	[[ -f "$LDAP_IMAGE_FILE" ]] || die "nie ma pliku $LDAP_IMAGE_FILE"
	cp "$LDAP_IMAGE_FILE" "$tmp/$LDAP_ASSET"
	ok "lokalny obraz OpenLDAP: $LDAP_IMAGE_FILE"
	if [[ -n "$PG_IMAGE_FILE" ]]; then
		[[ -f "$PG_IMAGE_FILE" ]] || die "nie ma pliku $PG_IMAGE_FILE"
		cp "$PG_IMAGE_FILE" "$tmp/$PG_ASSET"
		ok "lokalny obraz PostgreSQL: $PG_IMAGE_FILE"
	fi
	if [[ -n "$SMS_IMAGE_FILE" ]]; then
		[[ -f "$SMS_IMAGE_FILE" ]] || die "nie ma pliku $SMS_IMAGE_FILE"
		cp "$SMS_IMAGE_FILE" "$tmp/$SMS_ASSET"
		ok "lokalny obraz modułu SMS: $SMS_IMAGE_FILE"
	fi
	if [[ -n "$CA_IMAGE_FILE" ]]; then
		[[ -f "$CA_IMAGE_FILE" ]] || die "nie ma pliku $CA_IMAGE_FILE"
		cp "$CA_IMAGE_FILE" "$tmp/$CA_ASSET"
		ok "lokalny obraz step-ca: $CA_IMAGE_FILE"
	fi
else
	if [[ "$ADMINAXIS_VERSION" == latest ]]; then rel_path="latest"; else rel_path="tags/${ADMINAXIS_VERSION}"; fi
	if [[ -n "${GITHUB_TOKEN:-}" ]]; then
		# Repozytorium prywatne: pliki z wydania tylko przez API z tokenem.
		gh_api "/repos/${REPO}/releases/${rel_path}" >"$tmp/release.json" ||
			die "nie mogę odczytać wydania $ADMINAXIS_VERSION z github.com/$REPO (sprawdź GITHUB_TOKEN)"
		tag="$(jq -r .tag_name "$tmp/release.json")"
		for name in "$ASSET" "$LDAP_ASSET" "$PG_ASSET" "$SMS_ASSET" "$CA_ASSET" SHA256SUMS; do
			id="$(jq -r --arg n "$name" '.assets[] | select(.name == $n) | .id' "$tmp/release.json")"
			if [[ -z "$id" && "$name" == "$PG_ASSET" ]]; then continue; fi  # wydania sprzed v0.5.0
			if [[ -z "$id" && "$name" == "$SMS_ASSET" ]]; then continue; fi # wydania sprzed modułu SMS
			if [[ -z "$id" && "$name" == "$CA_ASSET" ]]; then continue; fi  # wydania sprzed step-ca
			[[ -n "$id" ]] || die "wydanie $tag nie zawiera pliku $name"
			gh_api "/repos/${REPO}/releases/assets/${id}" application/octet-stream >"$tmp/$name"
		done
	else
		if [[ "$ADMINAXIS_VERSION" == latest ]]; then
			base="https://github.com/${REPO}/releases/latest/download"
		else
			base="https://github.com/${REPO}/releases/download/${ADMINAXIS_VERSION}"
		fi
		for name in "$ASSET" "$LDAP_ASSET" SHA256SUMS; do
			curl -fsSL --retry 3 "$base/$name" -o "$tmp/$name" ||
				die "nie mogę pobrać $base/$name – sprawdź połączenie z internetem i czy wersja $ADMINAXIS_VERSION istnieje (github.com/$REPO/releases)"
		done
		# Obraz bazy danych jest w wydaniach od v0.5.0.
		if grep -q " ${PG_ASSET}\$" "$tmp/SHA256SUMS"; then
			curl -fsSL --retry 3 "$base/$PG_ASSET" -o "$tmp/$PG_ASSET" ||
				die "nie mogę pobrać $base/$PG_ASSET – sprawdź połączenie z internetem"
		fi
		# Obraz modułu SMS jest w wydaniach od v0.21.0.
		if grep -q " ${SMS_ASSET}\$" "$tmp/SHA256SUMS"; then
			curl -fsSL --retry 3 "$base/$SMS_ASSET" -o "$tmp/$SMS_ASSET" ||
				die "nie mogę pobrać $base/$SMS_ASSET – sprawdź połączenie z internetem"
		fi
		# Obraz step-ca jest w wydaniach od v0.23.0.
		if grep -q " ${CA_ASSET}\$" "$tmp/SHA256SUMS"; then
			curl -fsSL --retry 3 "$base/$CA_ASSET" -o "$tmp/$CA_ASSET" ||
				die "nie mogę pobrać $base/$CA_ASSET – sprawdź połączenie z internetem"
		fi
	fi
	names=("$ASSET" "$LDAP_ASSET")
	[[ -f "$tmp/$PG_ASSET" ]] && names+=("$PG_ASSET")
	[[ -f "$tmp/$SMS_ASSET" ]] && names+=("$SMS_ASSET")
	[[ -f "$tmp/$CA_ASSET" ]] && names+=("$CA_ASSET")
	for name in "${names[@]}"; do
		(cd "$tmp" && grep " ${name}\$" SHA256SUMS | sha256sum -c --quiet -) ||
			die "suma kontrolna SHA-256 pliku $name się nie zgadza – plik uszkodzony albo podmieniony"
	done
	mv "$tmp/$ASSET" "$tmp/adminaxis"
	ok "pobrano AdminAxis i obrazy usług, sumy kontrolne SHA-256 zgodne"
fi
chmod 0755 "$tmp/adminaxis"
"$tmp/adminaxis" version >/dev/null || die "pobrana binarka nie uruchamia się na tym systemie"
# Wersje od v0.5.0 mają bazę danych (polecenie "db") i potrzebują jej obrazu.
WITH_DB=0
if "$tmp/adminaxis" db --help >/dev/null 2>&1; then
	WITH_DB=1
	[[ -f "$tmp/$PG_ASSET" ]] ||
		die "brak obrazu PostgreSQL – z --binary/--binary-url podaj też --postgres-image PLIK"
fi
# Wersje od v0.21.0 mają moduł SMS (polecenie "sms deploy") i potrzebują jego obrazu.
WITH_SMS=0
if "$tmp/adminaxis" sms deploy --help >/dev/null 2>&1; then
	WITH_SMS=1
	[[ -f "$tmp/$SMS_ASSET" ]] ||
		die "brak obrazu modułu SMS – z --binary/--binary-url podaj też --sms-image PLIK"
fi
# Wersje od v0.23.0 mają urząd certyfikacji (polecenie "ca deploy") i potrzebują obrazu step-ca.
WITH_CA=0
if "$tmp/adminaxis" ca deploy --help >/dev/null 2>&1; then
	WITH_CA=1
	[[ -f "$tmp/$CA_ASSET" ]] ||
		die "brak obrazu step-ca – z --binary/--binary-url podaj też --step-ca-image PLIK"
fi
was_running=0
systemctl is-active --quiet adminaxis 2>/dev/null && was_running=1
# Program uruchamiają tylko root i konta z grupy adminaxis (patrz add_wrapper).
groupadd -r -f "$OPERATOR_GROUP"
PREV_VERSION=""
[[ -x "$INSTALL_BIN" ]] && PREV_VERSION="$("$INSTALL_BIN" version 2>/dev/null || true)"
install -m 0750 -o root -g "$OPERATOR_GROUP" "$tmp/adminaxis" "$INSTALL_BIN"
NEW_VERSION="$("$INSTALL_BIN" version 2>/dev/null || echo "?")"
ok "zainstalowano $INSTALL_BIN ($NEW_VERSION)"
# adminaxis, k3s i kubectl są w /usr/local/bin, którego na Rocky/RHEL nie widzi
# sudo (secure_path) ani PATH roota. Dowiązania w /usr/bin rozwiązują oba
# problemy: "sudo k3s kubectl …" i "adminaxis …" działają od razu.
add_wrapper
for b in k3s kubectl; do add_link "$b"; done
rm -f /etc/profile.d/adminaxis.sh # obejście z wcześniejszych wersji instalatora
ok "AdminAxis uruchamiają tylko konta z grupy $OPERATOR_GROUP; k3s i kubectl dostępne także przez sudo"

# Grupa adminaxis: tylko jej członkowie (i root) uruchamiają AdminAxis na tym
# serwerze. Naprawy (OpenLDAP, baza, hasło konta 0) członek grupy uruchamia po
# zalogowaniu kontem 0 – program wywołuje je przez tę regułę, a kopia działająca
# jako root sprawdza w Control Plane, że sesja to konto 0. Argumenty w regule muszą się zgadzać dokładnie,
# więc nic innego (np. ldap deploy z innym obrazem) nie przejdzie. Członkostwo
# to w praktyce root na tym serwerze – tylko dla zaufanych administratorów.
if command -v visudo >/dev/null 2>&1 && [[ -d /etc/sudoers.d ]]; then
	sudoers_tmp="$(mktemp)"
	cat >"$sudoers_tmp" <<SUDOERS
# AdminAxis: narzędzia serwisowe dla grupy $OPERATOR_GROUP (zakłada install.sh)
Cmnd_Alias ADMINAXIS_OPS = \\
	$INSTALL_BIN ldap repair --as-operator, \\
	$INSTALL_BIN ldap reset-admin-password --as-operator, \\
	$INSTALL_BIN db repair --as-operator
%$OPERATOR_GROUP ALL=(root) NOPASSWD: ADMINAXIS_OPS
SUDOERS
	if visudo -cqf "$sudoers_tmp"; then
		install -m 0440 "$sudoers_tmp" "$SUDOERS_FILE"
		ok "grupa $OPERATOR_GROUP: naprawy po zalogowaniu kontem 0, bez wpisywania sudo"
	else
		warn "reguła sudo dla grupy $OPERATOR_GROUP jest niepoprawna – pominięto (narzędzia działają przez sudo)"
	fi
	rm -f "$sudoers_tmp"
else
	warn "brak sudo – grupa $OPERATOR_GROUP nie daje dostępu do narzędzi serwisowych"
fi
if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != root ]] && id "$SUDO_USER" >/dev/null 2>&1; then
	if ! id -nG "$SUDO_USER" | tr ' ' '\n' | grep -qx "$OPERATOR_GROUP"; then
		usermod -aG "$OPERATOR_GROUP" "$SUDO_USER"
		ok "dodano $SUDO_USER do grupy $OPERATOR_GROUP – działa po ponownym zalogowaniu (inne konta: sudo usermod -aG $OPERATOR_GROUP LOGIN)"
	fi
fi

# --- 5. usługa systemd --------------------------------------------------------------

step "Konfigurowanie usługi adminaxis"
# 755: zwykły użytkownik widzi, jakie pliki są w katalogu; same pliki z
# hasłami (adminaxis.env, ldap.json, directory.json) mają prawa 600.
install -d -m 0755 "$CONF_DIR"
# Katalog danych i certyfikat są do odczytu dla wszystkich (klucz – tylko root),
# żeby "adminaxis login" działał bez sudo.
install -d -m 0755 "$DATA_DIR"
[[ ! -d "$DATA_DIR/tls" ]] || chmod 0755 "$DATA_DIR/tls"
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
# Hasło początkowe konta 0 (login: admin) – używane tylko przy tworzeniu konta
# w OpenLDAP. Zmiana hasła: sudo adminaxis ldap reset-admin-password
ADMINAXIS_ADMIN_PASSWORD=${pw}
ADMINAXIS_ADDR=:${PORT}
EOF
	umask 022
	sync # na dysk od razu – nagły zanik prądu nie zostawi pustego pliku
	PW_NEW=1
	ok "zapisano konfigurację w $ENV_FILE (dostęp tylko dla root)"
fi
# Komentarz z wersji, w których konta były trzymane w pamięci.
sed -i 's/^# Hasło konta 0 (login: admin). Po zmianie: systemctl restart adminaxis$/# Hasło początkowe konta 0 (login: admin) – używane tylko przy tworzeniu konta\n# w OpenLDAP. Zmiana hasła: sudo adminaxis ldap reset-admin-password/' "$ENV_FILE"

step "Wewnętrzny katalog użytkowników (OpenLDAP w k3s)"
# Hasło trafia do OpenLDAP tylko, gdy konto 0 jeszcze nie istnieje.
init_pw="$(sed -n 's/^ADMINAXIS_ADMIN_PASSWORD=//p' "$ENV_FILE" | awk 'NR==1')"
# deploy: tworzy OpenLDAP, aktualizuje go po zmianie wersji, a gdy działa – nic
# nie zmienia. Gdy istnieje, ale nie działa, instalator próbuje go naprawić.
if ! ADMINAXIS_ADMIN_PASSWORD="$init_pw" "$INSTALL_BIN" ldap deploy --image-archive "$tmp/$LDAP_ASSET" 2>&1 | sed 's/^/    /'; then
	[[ -e "${CONF_DIR}/ldap.json" ]] ||
		die "wdrożenie OpenLDAP nie powiodło się – szczegóły wyżej; po usunięciu przyczyny uruchom instalator ponownie"
	warn "OpenLDAP istnieje, ale nie działa – próbuję go naprawić (konta i hasła zostają)"
	ADMINAXIS_ADMIN_PASSWORD="$init_pw" "$INSTALL_BIN" ldap repair --image-archive "$tmp/$LDAP_ASSET" 2>&1 | sed 's/^/    /' ||
		die "naprawa OpenLDAP nie powiodła się – szczegóły wyżej (diagnoza: sudo adminaxis ldap status, sudo adminaxis ldap logs)"
fi
unset init_pw
ok "OpenLDAP działa w k3s (przestrzeń nazw adminaxis-system)"

if [[ $WITH_DB -eq 1 ]]; then
	step "Baza danych (PostgreSQL w k3s)"
	# Jak przy OpenLDAP: tworzy, aktualizuje po zmianie wersji, działającej nie
	# rusza, a istniejącą, która nie działa, instalator próbuje naprawić.
	if ! "$INSTALL_BIN" db deploy --image-archive "$tmp/$PG_ASSET" 2>&1 | sed 's/^/    /'; then
		[[ -e "${CONF_DIR}/db.json" ]] ||
			die "wdrożenie bazy danych nie powiodło się – szczegóły wyżej; po usunięciu przyczyny uruchom instalator ponownie"
		warn "baza danych istnieje, ale nie działa – próbuję ją naprawić (dane zostają)"
		"$INSTALL_BIN" db repair --image-archive "$tmp/$PG_ASSET" 2>&1 | sed 's/^/    /' ||
			die "naprawa bazy danych nie powiodła się – szczegóły wyżej (diagnoza: sudo adminaxis db status, sudo adminaxis db logs)"
	fi
	ok "baza danych działa w k3s (przestrzeń nazw adminaxis-system)"
fi

if [[ $WITH_SMS -eq 1 ]]; then
	step "Moduł SMS (kontener w k3s)"
	# Kontener, w którym moduł SMS uruchamia skrypt (bez danych). Moduł jest
	# dodatkiem: jego błąd nie przerywa instalacji.
	if "$INSTALL_BIN" sms deploy --image-archive "$tmp/$SMS_ASSET" 2>&1 | sed 's/^/    /'; then
		ok "kontener modułu SMS działa – moduł inicjalizuje konto 0 w panelu (SMS) albo: adminaxis sms setup"
	else
		warn "kontener modułu SMS nie wystartował – AdminAxis działa bez SMS-ów; ponów: sudo adminaxis sms deploy --image-archive PLIK"
	fi
fi

if [[ $WITH_CA -eq 1 ]]; then
	step "Urząd certyfikacji (step-ca w k3s)"
	# Importuje obraz; aktywny urząd aktualizuje, nieaktywnego nie tworzy
	# (inicjalizuje go konto 0). Błąd nie przerywa instalacji: panel działa
	# wtedy z dotychczasowym certyfikatem.
	if "$INSTALL_BIN" ca deploy --image-archive "$tmp/$CA_ASSET" 2>&1 | sed 's/^/    /'; then
		ok "obraz step-ca gotowy"
	else
		warn "step-ca nie wystartował – ponów: sudo adminaxis ca deploy --image-archive PLIK (diagnoza: sudo k3s kubectl -n adminaxis-system logs statefulset/step-ca)"
	fi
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
sync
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
# Starsze wersje adminaxis zakładały katalog certyfikatu tylko dla roota.
chmod 0755 "$DATA_DIR/tls"
chmod 0644 "$CERT_FILE"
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
if [[ -n "$PREV_VERSION" && "$PREV_VERSION" != "$NEW_VERSION" ]]; then
	printf '  Wersja:        %s%s%s (poprzednio %s)\n' "$C_B" "$NEW_VERSION" "$C_0" "$PREV_VERSION"
else
	printf '  Wersja:        %s%s%s\n' "$C_B" "$NEW_VERSION" "$C_0"
fi
printf '  Panel webowy:  https://%s:%s/\n' "$IP" "$PORT"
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

  Pierwsze kroki na tym serwerze (konto z grupy $OPERATOR_GROUP, bez sudo;
  świeżo dopisane konto – po ponownym zalogowaniu na serwer):
    adminaxis                otwiera konsolę: login admin, hasło jak wyżej
    wybór źródła kont: w panelu (Użytkownicy → Źródło kont) albo w konsoli
                             directory-services setup internal | ad

  Przydatne polecenia:
    sudo systemctl status adminaxis       stan usługi
    sudo journalctl -u adminaxis -f       logi Control Plane
  Narzędzia serwisowe – w konsoli po zalogowaniu kontem 0 (bez sudo);
  awaryjnie, gdy AdminAxis nie działa, z sudo:
    adminaxis ldap status                 stan katalogu użytkowników (OpenLDAP)
    adminaxis ldap repair                 naprawa OpenLDAP (dane zostają)
    adminaxis ldap reset-admin-password   nowe hasło konta 0
    adminaxis db status                   stan bazy danych (PostgreSQL)
    adminaxis db repair                   naprawa bazy danych (dane zostają)
    sudo k3s kubectl get pods -A          stan klastra k3s

  Panel webowy (adres wyżej): login admin; przeglądarka ostrzeże o certyfikacie –
  porównaj odcisk SHA-256 z powyższym.
  Log instalacji: $LOG_FILE
EOF
