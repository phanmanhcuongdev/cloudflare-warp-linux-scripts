# cloudflare-warp-linux-scripts

Script cai dat va dieu khien Cloudflare WARP VPN cho Ubuntu Desktop va Arch Linux.

## Cach dung nhanh

```bash
cd ~/cloudflare-warp-linux-scripts
./install.sh
./vpn-on.sh
./vpn-off.sh
./status.sh
```

## File

- `install.sh`: cai Cloudflare WARP, bat service `warp-svc`, dang ky WARP consumer account, dat mode VPN.
- `vpn-on.sh`: bat WARP, cho den khi Cloudflare trace bao `warp=on`. Neu bat that bai thi tu tat lai.
- `vpn-off.sh`: tat WARP va kiem tra lai `warp=off`.
- `status.sh`: xem trang thai `warp-cli` va IP/colo/warp qua Cloudflare trace.
- `repair.sh`: restart service, dang ky lai neu can, set lai mode WARP va WireGuard protocol.
- `lib-warp.sh`: ham dung chung.

## Ghi chu ho tro

Ubuntu/Debian dung repo chinh thuc cua Cloudflare:

- Ubuntu 22.04, 24.04, 26.04 duoc Cloudflare ho tro.
- Script tu them key `/usr/share/keyrings/cloudflare-warp-archive-keyring.gpg`.

Arch Linux dung AUR:

- Can co `yay` hoac `paru`.
- Goi mac dinh la `cloudflare-warp-bin`.
- Script co them workaround `ldconfig` cho `/usr/lib/warp/lib` neu thu muc nay ton tai.

## Kiem tra IP

```bash
curl https://www.cloudflare.com/cdn-cgi/trace
```

Can thay:

```text
warp=on
```

WARP doi IP public sang IP egress cua Cloudflare, nhung khong phai VPN chon quoc gia. Vi tri thuong la datacenter Cloudflare gan mang cua ban.
