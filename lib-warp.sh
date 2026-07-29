#!/usr/bin/env bash
set -euo pipefail

PROJECT_NAME="cloudflare-warp-linux-scripts"
TRACE_URL="https://www.cloudflare.com/cdn-cgi/trace"

die() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

info() {
  printf '[%s] %s\n' "$PROJECT_NAME" "$*"
}

have() {
  command -v "$1" >/dev/null 2>&1
}

need_cmd() {
  have "$1" || die "Khong tim thay lenh '$1'. Hay chay ./install.sh truoc."
}

sudo_cmd() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  else
    sudo "$@"
  fi
}

detect_os_id() {
  if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    printf '%s\n' "${ID:-unknown}"
  else
    printf 'unknown\n'
  fi
}

detect_os_codename() {
  if have lsb_release; then
    lsb_release -cs
    return
  fi

  if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    printf '%s\n' "${VERSION_CODENAME:-}"
  fi
}

warp_cli() {
  need_cmd warp-cli
  warp-cli --accept-tos "$@"
}

ensure_warp_service() {
  if have systemctl; then
    sudo_cmd systemctl enable --now warp-svc
  fi
}

restart_warp_service() {
  if have systemctl; then
    sudo_cmd systemctl restart warp-svc
  fi
}

warp_registration_exists() {
  warp_cli registration show >/dev/null 2>&1
}

register_warp_if_needed() {
  if warp_registration_exists; then
    info "Da co registration WARP, bo qua buoc dang ky."
    return
  fi

  info "Dang ky WARP consumer account moi."
  warp_cli registration new
}

set_warp_mode() {
  if warp_cli mode warp >/dev/null 2>&1; then
    return
  fi
  if warp_cli set-mode warp >/dev/null 2>&1; then
    return
  fi
  info "Khong set duoc mode bang CLI hien tai; tiep tuc voi cau hinh mac dinh."
}

prefer_wireguard_protocol() {
  if warp_cli tunnel protocol set WireGuard >/dev/null 2>&1; then
    info "Da chon tunnel protocol WireGuard."
    return
  fi
  info "Khong set duoc WireGuard protocol; WARP se dung protocol mac dinh cua Cloudflare."
}

connect_warp() {
  if warp_cli connect >/dev/null 2>&1; then
    return
  fi
  restart_warp_service
  warp_cli connect
}

disconnect_warp() {
  if warp_cli disconnect >/dev/null 2>&1; then
    return
  fi
  if warp_cli disable-warp >/dev/null 2>&1; then
    return
  fi
  die "Khong tat duoc WARP bang warp-cli."
}

trace_value() {
  local key="$1"
  need_cmd curl
  curl -fsSL --max-time 8 "$TRACE_URL" | awk -F= -v k="$key" '$1 == k { print $2; exit }'
}

is_warp_on() {
  [ "$(trace_value warp 2>/dev/null || true)" = "on" ]
}

wait_for_warp_on() {
  local attempts="${1:-20}"
  local delay="${2:-1}"
  local i

  for i in $(seq 1 "$attempts"); do
    if is_warp_on; then
      return 0
    fi
    sleep "$delay"
  done
  return 1
}

print_status() {
  need_cmd warp-cli
  printf '\n== warp-cli status ==\n'
  warp_cli status || true

  if have curl; then
    printf '\n== Cloudflare trace ==\n'
    curl -fsSL --max-time 8 "$TRACE_URL" | awk -F= '
      $1 == "ip" || $1 == "loc" || $1 == "colo" || $1 == "warp" || $1 == "gateway" {
        print
      }
    ' || true
  fi
}
