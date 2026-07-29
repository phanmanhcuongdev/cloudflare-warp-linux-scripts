#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib-warp.sh
. "$SCRIPT_DIR/lib-warp.sh"

disconnect_warp
sleep 1

if is_warp_on; then
  print_status
  die "Da gui lenh tat nhung trace van bao warp=on. Hay chay ./repair.sh roi thu lai."
fi

info "VPN WARP da tat. Mang quay ve duong truyen goc."
print_status
