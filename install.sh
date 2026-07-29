#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib-warp.sh
. "$SCRIPT_DIR/lib-warp.sh"

install_ubuntu() {
  info "Cai Cloudflare WARP tren Ubuntu/Debian bang repo chinh thuc."
  info "Buoc 1/5: Cap nhat package index va cai cong cu can thiet."
  sudo_cmd apt-get update
  sudo_cmd apt-get install -y curl gpg lsb-release ca-certificates

  local codename
  codename="$(detect_os_codename)"
  [ -n "$codename" ] || die "Khong xac dinh duoc Ubuntu/Debian codename."

  info "Buoc 2/5: Them Cloudflare GPG key."
  curl -fsSL https://pkg.cloudflareclient.com/pubkey.gpg \
    | sudo_cmd gpg --yes --dearmor --output /usr/share/keyrings/cloudflare-warp-archive-keyring.gpg

  info "Buoc 3/5: Them Cloudflare APT repo cho release '$codename'."
  printf 'deb [signed-by=/usr/share/keyrings/cloudflare-warp-archive-keyring.gpg] https://pkg.cloudflareclient.com/ %s main\n' "$codename" \
    | sudo_cmd tee /etc/apt/sources.list.d/cloudflare-client.list >/dev/null

  info "Buoc 4/5: Cai goi cloudflare-warp."
  sudo_cmd apt-get update
  sudo_cmd apt-get install -y cloudflare-warp
  info "Buoc 5/5: Cai goi Ubuntu/Debian hoan tat."
}

install_arch() {
  info "Cai Cloudflare WARP tren Arch Linux qua AUR."

  if have warp-cli; then
    info "Da co warp-cli, bo qua cai goi."
  elif have yay; then
    yay -S --needed --noconfirm cloudflare-warp-bin
  elif have paru; then
    paru -S --needed --noconfirm cloudflare-warp-bin
  else
    die "Arch can AUR helper yay/paru de cai cloudflare-warp-bin. Cai yay/paru roi chay lai ./install.sh."
  fi

  # Workaround an toan cho mot so ban AUR: dam bao thu vien WARP nam trong ldconfig path.
  if [ -d /usr/lib/warp/lib ]; then
    printf '/usr/lib/warp/lib\n' | sudo_cmd tee /etc/ld.so.conf.d/warp.conf >/dev/null
    sudo_cmd ldconfig
  fi
}

main() {
  local os_id
  os_id="$(detect_os_id)"

  case "$os_id" in
    ubuntu|debian|linuxmint|pop)
      install_ubuntu
      ;;
    arch|endeavouros|manjaro|cachyos|garuda)
      install_arch
      ;;
    *)
      die "He dieu hanh '$os_id' chua duoc ho tro trong script nay."
      ;;
  esac

  info "Bat service warp-svc."
  ensure_warp_service
  info "Kiem tra/dang ky WARP."
  register_warp_if_needed
  info "Dat che do WARP."
  set_warp_mode
  info "Uu tien tunnel protocol WireGuard."
  prefer_wireguard_protocol

  info "Cai dat xong. Chay ./vpn-on.sh de bat VPN WARP."
  print_status
}

main "$@"
