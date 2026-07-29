#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib-warp.sh
. "$SCRIPT_DIR/lib-warp.sh"

info "Restart warp-svc va dat lai mode WARP."
restart_warp_service
sleep 2
register_warp_if_needed
set_warp_mode
prefer_wireguard_protocol
print_status

info "Neu can bat lai VPN, chay ./vpn-on.sh."
