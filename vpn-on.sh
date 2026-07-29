#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib-warp.sh
. "$SCRIPT_DIR/lib-warp.sh"

ensure_warp_service
register_warp_if_needed
set_warp_mode
connect_warp

if wait_for_warp_on 20 1; then
  info "VPN WARP da bat va da xac minh warp=on."
  print_status
else
  disconnect_warp || true
  print_status
  die "WARP khong len warp=on sau khi ket noi; da thu tat lai de tranh trang thai nua loi."
fi
