#!/usr/bin/env bash
set -euo pipefail

DHCP_SERVER="kea"
NODE_NAME="kea1"
CONFIG_DIR=""
USE_ISC_REPO="false"
DRY_RUN="false"
ENABLE_SERVICE="true"

usage() {
  cat <<'EOF'
Usage: scripts/install_raw.sh [options]

Options:
  --dhcp-server <kea|dnsmasq|isc-dhcp|opendhcpserver>  DHCP server provider (default: kea)
  --node-name <name>                                   Node name, e.g. kea1
  --config-dir <dir>                                   Directory containing rendered node config
  --use-isc-repo                                       Add ISC Cloudsmith repo for Kea packages where supported
  --dry-run                                            Print commands without executing
  --no-enable-service                                  Do not enable/restart service
  -h, --help                                           Show help

Examples:
  sudo scripts/install_raw.sh --dhcp-server kea --node-name kea1 --config-dir rendered/kea1 --use-isc-repo
  sudo scripts/install_raw.sh --dhcp-server dnsmasq --node-name branch1 --config-dir rendered/branch1
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dhcp-server) DHCP_SERVER="$2"; shift 2 ;;
    --node-name) NODE_NAME="$2"; shift 2 ;;
    --config-dir) CONFIG_DIR="$2"; shift 2 ;;
    --use-isc-repo) USE_ISC_REPO="true"; shift ;;
    --dry-run) DRY_RUN="true"; shift ;;
    --no-enable-service) ENABLE_SERVICE="false"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done

run() {
  if [[ "$DRY_RUN" == "true" ]]; then
    printf '[dry-run] %q ' "$@"; printf '\n'
  else
    "$@"
  fi
}

run_sh() {
  if [[ "$DRY_RUN" == "true" ]]; then
    echo "[dry-run] $*"
  else
    bash -c "$*"
  fi
}

need_root() {
  if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    echo "This installer must run as root. Use sudo." >&2
    exit 1
  fi
}

os_id="unknown"
os_like=""
os_pretty="$(uname -s)"
if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  os_id="${ID:-unknown}"
  os_like="${ID_LIKE:-}"
  os_pretty="${PRETTY_NAME:-$os_id}"
else
  os_id="$(uname -s | tr '[:upper:]' '[:lower:]')"
fi

pkg_install() {
  local packages=("$@")
  case "$os_id" in
    ubuntu|debian|linuxmint)
      run apt-get update
      run apt-get install -y "${packages[@]}"
      ;;
    rhel|rocky|almalinux|ol|oracle|fedora|centos)
      run dnf install -y "${packages[@]}"
      ;;
    opensuse*|sles)
      run zypper --non-interactive install "${packages[@]}"
      ;;
    arch|manjaro)
      run pacman -Sy --noconfirm "${packages[@]}"
      ;;
    alpine)
      run apk add --no-cache "${packages[@]}"
      ;;
    freebsd)
      run pkg install -y "${packages[@]}"
      ;;
    openbsd)
      run pkg_add "${packages[@]}"
      ;;
    netbsd)
      run pkgin -y install "${packages[@]}"
      ;;
    *)
      echo "Unsupported raw installer OS: $os_pretty" >&2
      echo "Use Docker/Kubernetes, or install packages manually and copy rendered configs." >&2
      exit 1
      ;;
  esac
}

setup_isc_repo_if_requested() {
  [[ "$USE_ISC_REPO" == "true" ]] || return 0
  case "$os_id" in
    ubuntu|debian|linuxmint)
      run apt-get update
      run apt-get install -y curl ca-certificates gnupg
      run_sh "curl -1sLf 'https://dl.cloudsmith.io/public/isc/kea-3-0/setup.deb.sh' | bash"
      ;;
    rhel|rocky|almalinux|ol|oracle|fedora|centos)
      run dnf install -y curl ca-certificates
      run_sh "curl -1sLf 'https://dl.cloudsmith.io/public/isc/kea-3-0/setup.rpm.sh' | bash"
      ;;
    alpine)
      run apk add --no-cache bash curl ca-certificates
      run_sh "curl -1sLf 'https://dl.cloudsmith.io/public/isc/kea-3-0/setup.alpine.sh' | bash"
      ;;
    *)
      echo "ISC Cloudsmith repo auto-setup is not implemented for $os_pretty; using OS packages if available." >&2
      ;;
  esac
}

install_kea() {
  setup_isc_repo_if_requested
  case "$os_id" in
    ubuntu|debian|linuxmint|rhel|rocky|almalinux|ol|oracle|fedora|centos|alpine)
      if [[ "$USE_ISC_REPO" == "true" ]]; then
        pkg_install isc-kea-dhcp4 isc-kea-hooks isc-kea-common isc-kea-admin || \
          pkg_install isc-kea
      else
        # Distro package names vary. Try the common distro names first, then ISC names if present.
        pkg_install kea kea-dhcp4-server || pkg_install isc-kea-dhcp4 isc-kea-hooks isc-kea-common
      fi
      ;;
    opensuse*|sles|arch|manjaro|freebsd|openbsd|netbsd)
      pkg_install kea
      ;;
    darwin)
      echo "macOS raw Kea is build/testing-only. Try Docker for runtime or use Linux/FreeBSD nodes." >&2
      if command -v brew >/dev/null 2>&1; then
        run brew install kea
      else
        exit 1
      fi
      ;;
    *)
      echo "Kea raw install not supported on $os_pretty by this script." >&2
      exit 1
      ;;
  esac
}

install_dnsmasq() {
  pkg_install dnsmasq
}

install_isc_dhcp() {
  echo "Warning: ISC DHCP is legacy/EOL. Prefer Kea for new deployments." >&2
  case "$os_id" in
    ubuntu|debian|linuxmint) pkg_install isc-dhcp-server ;;
    rhel|rocky|almalinux|ol|oracle|fedora|centos) pkg_install dhcp-server ;;
    opensuse*|sles) pkg_install dhcp-server ;;
    arch|manjaro) pkg_install dhcp ;;
    freebsd|openbsd|netbsd) pkg_install isc-dhcp44-server ;;
    *) echo "ISC DHCP package name unknown for $os_pretty" >&2; exit 1 ;;
  esac
}

install_opendhcpserver() {
  echo "OpenDHCPServer raw install is platform/vendor-package specific." >&2
  echo "Use docs/providers/opendhcpserver.md and review upstream documentation before production." >&2
}

copy_config() {
  [[ -n "$CONFIG_DIR" ]] || return 0
  [[ -d "$CONFIG_DIR" ]] || { echo "Config dir not found: $CONFIG_DIR" >&2; exit 1; }
  case "$DHCP_SERVER" in
    kea)
      local src="$CONFIG_DIR/kea-dhcp4.conf"
      [[ -f "$src" ]] || { echo "Missing $src" >&2; exit 1; }
      run mkdir -p /etc/kea /var/lib/kea /var/log/kea
      if [[ -f /etc/kea/kea-dhcp4.conf ]]; then
        run cp /etc/kea/kea-dhcp4.conf "/etc/kea/kea-dhcp4.conf.bak.$(date +%Y%m%d%H%M%S)"
      fi
      run cp "$src" /etc/kea/kea-dhcp4.conf
      ;;
    dnsmasq)
      local src="$CONFIG_DIR/dnsmasq.conf"
      [[ -f "$src" ]] || { echo "Missing $src" >&2; exit 1; }
      run mkdir -p /etc/dnsmasq.d
      run cp "$src" "/etc/dnsmasq.d/leaseforge-${NODE_NAME}.conf"
      ;;
    isc-dhcp)
      local src="$CONFIG_DIR/dhcpd.conf"
      [[ -f "$src" ]] || { echo "Missing $src" >&2; exit 1; }
      run mkdir -p /etc/dhcp
      run cp "$src" /etc/dhcp/dhcpd.conf
      ;;
  esac
}

service_exists() {
  local svc="$1"
  command -v systemctl >/dev/null 2>&1 && systemctl list-unit-files "${svc}.service" >/dev/null 2>&1
}

restart_service() {
  [[ "$ENABLE_SERVICE" == "true" ]] || return 0
  case "$DHCP_SERVER" in
    kea)
      local candidates=(isc-kea-dhcp4-server kea-dhcp4-server kea-dhcp4)
      for svc in "${candidates[@]}"; do
        if service_exists "$svc"; then
          run systemctl enable "$svc"
          run systemctl restart "$svc"
          return 0
        fi
      done
      echo "Could not find a systemd Kea DHCPv4 service. Start kea-dhcp4 manually with /etc/kea/kea-dhcp4.conf." >&2
      ;;
    dnsmasq)
      if service_exists dnsmasq; then run systemctl enable dnsmasq; run systemctl restart dnsmasq; fi
      ;;
    isc-dhcp)
      for svc in isc-dhcp-server dhcpd dhcpd4; do
        if service_exists "$svc"; then run systemctl enable "$svc"; run systemctl restart "$svc"; return 0; fi
      done
      ;;
  esac
}

main() {
  need_root
  echo "LeaseForge raw installer"
  echo "OS: $os_pretty"
  echo "Provider: $DHCP_SERVER  Node: $NODE_NAME"
  case "$DHCP_SERVER" in
    kea) install_kea ;;
    dnsmasq) install_dnsmasq ;;
    isc-dhcp) install_isc_dhcp ;;
    opendhcpserver) install_opendhcpserver ;;
    *) echo "Unsupported provider: $DHCP_SERVER" >&2; exit 2 ;;
  esac
  copy_config
  restart_service
  echo "Done. Validate service logs before enabling DHCP relay/IP-helper to this node."
}

main "$@"
