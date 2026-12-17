#!/usr/bin/env bash
# AdminAxis – tworzy kontener LXC na Proxmox VE i instaluje w nim AdminAxis.
#
# Uruchamiany jako root NA HOŚCIE PROXMOX (konsola węzła w GUI Proxmoxa
# albo SSH na serwer Proxmox), nie wewnątrz kontenera:
#
#   curl -fsSL https://raw.githubusercontent.com/BioNature/adminaxis/main/scripts/proxmox-create-lxc.sh -o proxmox-create-lxc.sh
#   bash proxmox-create-lxc.sh
#
# Co robi:
#   1. ładuje na hoście moduły jądra potrzebne k3s (overlay, br_netfilter),
#   2. pobiera szablon Rocky Linux 9 (jeśli go nie ma),
#   3. tworzy UPRZYWILEJOWANY kontener z ustawieniami wymaganymi przez k3s,
#   4. uruchamia go i czeka na sieć,
#   5. uruchamia w nim scripts/install.sh (k3s + AdminAxis).
#
# Opcje: proxmox-create-lxc.sh --help

set -Eeuo pipefail

REPO="BioNature/adminaxis"
INSTALL_URL="https://raw.githubusercontent.com/${REPO}/main/scripts/install.sh"

CTID=""
HOSTNAME_CT="adminaxis"
STORAGE="local-lvm"
TEMPLATE_STORAGE="local"
BRIDGE="vmbr0"
IP="dhcp"
GW=""
VLAN=""
CORES=2
MEMORY=4096
DISK=32
OS="rocky"
SSH_KEY=""
RUN_INSTALL=1
ASSUME_YES=0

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
trap 'die "polecenie w linii $LINENO zakończyło się błędem"' ERR

usage() {
	cat <<EOF
AdminAxis – kontener LXC na Proxmox VE

Użycie: proxmox-create-lxc.sh [opcje]

  --ctid N               numer kontenera (domyślnie: pierwszy wolny)
  --hostname NAZWA       nazwa kontenera (domyślnie: $HOSTNAME_CT)
  --storage NAZWA        magazyn na dysk kontenera (domyślnie: $STORAGE)
  --template-storage N   magazyn na szablony (domyślnie: $TEMPLATE_STORAGE)
  --bridge NAZWA         mostek sieciowy (domyślnie: $BRIDGE)
  --vlan N               tag VLAN (domyślnie: brak)
  --ip ADRES/MASKA       stały adres, np. ADRES-SERWERA/24 (domyślnie: dhcp)
  --gw ADRES             brama dla stałego adresu
  --cores N              rdzenie CPU (domyślnie: $CORES)
  --memory MB            RAM w MB (domyślnie: $MEMORY)
  --disk GB              rozmiar dysku w GB (domyślnie: $DISK)
  --os rocky|debian      system w kontenerze (domyślnie: $OS → Rocky Linux 9)
  --ssh-key PLIK         klucz publiczny SSH dla root w kontenerze
  --no-install           tylko utwórz kontener, bez instalacji AdminAxis
  -y, --yes              nie pytaj o potwierdzenie

Zmienne środowiskowe (przekazywane do instalatora w kontenerze):
  GITHUB_TOKEN               gdy repozytorium jest prywatne
  ADMINAXIS_ADMIN_PASSWORD   własne hasło konta 0
EOF
}

while [[ $# -gt 0 ]]; do
	case "$1" in
		--ctid) CTID="${2:?}"; shift 2 ;;
		--hostname) HOSTNAME_CT="${2:?}"; shift 2 ;;
		--storage) STORAGE="${2:?}"; shift 2 ;;
		--template-storage) TEMPLATE_STORAGE="${2:?}"; shift 2 ;;
		--bridge) BRIDGE="${2:?}"; shift 2 ;;
		--vlan) VLAN="${2:?}"; shift 2 ;;
		--ip) IP="${2:?}"; shift 2 ;;
		--gw) GW="${2:?}"; shift 2 ;;
		--cores) CORES="${2:?}"; shift 2 ;;
		--memory) MEMORY="${2:?}"; shift 2 ;;
		--disk) DISK="${2:?}"; shift 2 ;;
		--os) OS="${2:?}"; shift 2 ;;
		--ssh-key) SSH_KEY="${2:?}"; shift 2 ;;
		--no-install) RUN_INSTALL=0; shift ;;
		-y | --yes) ASSUME_YES=1; shift ;;
		-h | --help) usage; exit 0 ;;
		*) usage >&2; die "nieznana opcja: $1" ;;
	esac
done

# --- 1. sprawdzenie hosta ---------------------------------------------------------

step "Sprawdzanie hosta Proxmox"
[[ $EUID -eq 0 ]] || die "uruchom jako root na hoście Proxmox"
# shellcheck disable=SC2015 # die always exits
command -v pct >/dev/null && command -v pveam >/dev/null ||
	die "nie znalazłem poleceń pct/pveam – ten skrypt uruchamia się na hoście Proxmox VE, nie w kontenerze"
ok "$(pveversion | awk 'NR == 1')"

[[ -n "$CTID" ]] || CTID="$(pvesh get /cluster/nextid)"
[[ "$CTID" =~ ^[0-9]+$ ]] || die "nieprawidłowy numer kontenera: $CTID"
if pct status "$CTID" >/dev/null 2>&1 || qm status "$CTID" >/dev/null 2>&1; then
	die "numer $CTID jest już zajęty (podaj inny: --ctid)"
fi
pvesm status --storage "$STORAGE" >/dev/null 2>&1 || die "nie ma magazynu \"$STORAGE\" (sprawdź: pvesm status, opcja --storage)"
pvesm status --storage "$TEMPLATE_STORAGE" >/dev/null 2>&1 || die "nie ma magazynu \"$TEMPLATE_STORAGE\" (opcja --template-storage)"
ip link show "$BRIDGE" >/dev/null 2>&1 || die "nie ma mostka sieciowego \"$BRIDGE\" (opcja --bridge)"
if [[ "$IP" != dhcp ]]; then
	[[ "$IP" == */* ]] || die "--ip musi zawierać maskę, np. ADRES-SERWERA/24"
	[[ -n "$GW" ]] || die "przy stałym adresie podaj bramę: --gw"
fi
if [[ -n "$SSH_KEY" && ! -f "$SSH_KEY" ]]; then die "nie ma pliku klucza: $SSH_KEY"; fi
case "$OS" in
	rocky) TPL_PATTERN='rockylinux-9-default' ;;
	debian) TPL_PATTERN='debian-12-standard' ;;
	*) die "--os: obsługiwane wartości to rocky i debian" ;;
esac
ok "magazyn: $STORAGE, sieć: $BRIDGE${VLAN:+ (VLAN $VLAN)}, adres: $IP"

cat <<EOF

    Zostanie utworzony kontener:
      numer:      $CTID
      nazwa:      $HOSTNAME_CT
      system:     $OS
      zasoby:     $CORES CPU, $MEMORY MB RAM, $DISK GB dysku
      typ:        UPRZYWILEJOWANY (wymagany przez k3s)
      instalacja: $([[ $RUN_INSTALL -eq 1 ]] && echo "tak – k3s + AdminAxis" || echo "nie (--no-install)")

    Na hoście zostaną włączone moduły jądra overlay i br_netfilter.
EOF
if [[ $ASSUME_YES -ne 1 ]]; then
	read -r -p "    Kontynuować? [t/N] " answer </dev/tty
	[[ "$answer" =~ ^[tTyY]$ ]] || die "przerwano"
fi

# --- 2. moduły jądra ---------------------------------------------------------------

step "Moduły jądra na hoście"
# Kontener korzysta z jądra hosta, więc moduły muszą być załadowane tutaj.
printf 'overlay\nbr_netfilter\n' >/etc/modules-load.d/adminaxis-k3s.conf
modprobe overlay
modprobe br_netfilter
ok "overlay i br_netfilter załadowane (także po restarcie: /etc/modules-load.d/adminaxis-k3s.conf)"

# --- 3. szablon ------------------------------------------------------------------------

step "Szablon systemu"
TEMPLATE="$(pveam list "$TEMPLATE_STORAGE" | awk -v p="$TPL_PATTERN" '$1 ~ p { print $1 }' | sort -V | tail -n 1)" || true
if [[ -z "$TEMPLATE" ]]; then
	info "pobieram listę szablonów …"
	pveam update >/dev/null
	name="$(pveam available --section system | awk -v p="$TPL_PATTERN" '$2 ~ p { print $2 }' | sort -V | tail -n 1)" || true
	[[ -n "$name" ]] || die "nie znalazłem szablonu $TPL_PATTERN na liście Proxmoxa (pveam available)"
	info "pobieram $name …"
	pveam download "$TEMPLATE_STORAGE" "$name" >/dev/null
	TEMPLATE="${TEMPLATE_STORAGE}:vztmpl/${name}"
fi
ok "szablon: $TEMPLATE"

# --- 4. kontener ----------------------------------------------------------------------

step "Tworzenie kontenera $CTID"
NET="name=eth0,bridge=${BRIDGE},ip=${IP}"
[[ -z "$GW" ]] || NET+=",gw=${GW}"
[[ -z "$VLAN" ]] || NET+=",tag=${VLAN}"
# shellcheck disable=SC2054 # commas belong to Proxmox option values
CREATE_ARGS=(
	--hostname "$HOSTNAME_CT"
	--cores "$CORES" --memory "$MEMORY" --swap 0
	--rootfs "${STORAGE}:${DISK}"
	--net0 "$NET"
	--unprivileged 0
	--features nesting=1,keyctl=1
	--onboot 1
	--description "AdminAxis (k3s + Control Plane)"
)
[[ -z "$SSH_KEY" ]] || CREATE_ARGS+=(--ssh-public-keys "$SSH_KEY")
pct create "$CTID" "$TEMPLATE" "${CREATE_ARGS[@]}" >/dev/null

# Ustawienia, których k3s potrzebuje w LXC: dostęp do cgroup i urządzeń,
# zapisywalne /proc i /sys, /dev/kmsg dla kubeleta, brak profilu AppArmor.
cat >>"/etc/pve/lxc/${CTID}.conf" <<'EOF'
lxc.apparmor.profile: unconfined
lxc.cgroup2.devices.allow: a
lxc.cap.drop:
lxc.mount.auto: proc:rw sys:rw
lxc.mount.entry: /dev/kmsg dev/kmsg none defaults,bind,create=file
EOF
ok "kontener $CTID utworzony (konfiguracja: /etc/pve/lxc/${CTID}.conf)"

step "Uruchamianie kontenera"
pct start "$CTID"
info "czekam na sieć w kontenerze …"
net_ok=0
for _ in $(seq 1 60); do
	if pct exec "$CTID" -- sh -c 'ip -4 route show default | grep -q . && getent hosts github.com >/dev/null' 2>/dev/null; then
		net_ok=1
		break
	fi
	sleep 2
done
[[ $net_ok -eq 1 ]] || die "kontener nie ma dostępu do internetu (sprawdź DHCP/bramę/DNS: pct enter $CTID)"
CT_IP="$(pct exec "$CTID" -- sh -c "ip -4 -o addr show eth0 | awk '{ print \$4 }' | cut -d/ -f1")"
ok "kontener działa, adres: $CT_IP"

# Szablon Rocky nie ma curl ani tar w każdej wersji – instalator potrzebuje curl.
if ! pct exec "$CTID" -- sh -c 'command -v curl >/dev/null'; then
	info "instaluję curl w kontenerze …"
	pct exec "$CTID" -- sh -c 'if command -v dnf >/dev/null; then dnf -y -q install curl; else apt-get update -qq && apt-get install -y -qq curl ca-certificates; fi' >/dev/null
fi

# --- 5. instalacja ----------------------------------------------------------------------

if [[ $RUN_INSTALL -ne 1 ]]; then
	cat <<EOF

${C_G}${C_B}Kontener $CTID gotowy.${C_0} Instalacja AdminAxis w środku:
    pct enter $CTID
    curl -fsSL $INSTALL_URL | bash
EOF
	exit 0
fi

step "Instalowanie AdminAxis w kontenerze"
ENV_ARGS=()
[[ -z "${GITHUB_TOKEN:-}" ]] || ENV_ARGS+=("GITHUB_TOKEN=${GITHUB_TOKEN}")
[[ -z "${ADMINAXIS_ADMIN_PASSWORD:-}" ]] || ENV_ARGS+=("ADMINAXIS_ADMIN_PASSWORD=${ADMINAXIS_ADMIN_PASSWORD}")
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
	fetch=(curl -fsSL -H "Authorization: Bearer ${GITHUB_TOKEN}" "$INSTALL_URL")
else
	fetch=(curl -fsSL "$INSTALL_URL")
fi
"${fetch[@]}" | pct exec "$CTID" -- env "${ENV_ARGS[@]}" bash -s

cat <<EOF

${C_G}${C_B}Gotowe.${C_0} Kontener: $CTID ($HOSTNAME_CT), adres: $CT_IP
    Wejście do kontenera:  pct enter $CTID
    Ponowne wyświetlenie hasła konta 0:
        pct exec $CTID -- grep PASSWORD /etc/adminaxis/adminaxis.env
EOF
