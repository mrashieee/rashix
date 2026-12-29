#!/usr/bin/env bash
# Run on Fedora: mount the NixOS Micron read-only and print Niri/Noctalia/greeter logs+configs.
set -euo pipefail
if [ "$(id -u)" -ne 0 ]; then echo "Run with sudo: sudo bash $0"; exit 1; fi
DISK=/dev/disk/by-id/nvme-Micron_2400_MTFDKBA512QFM_2320411D8D50
MNT=/mnt/nixos-diag
mkdir -p "$MNT"
mount -o ro,subvol=@,compress=zstd,noatime "${DISK}-part3" "$MNT"
mkdir -p "$MNT/home"
mount -o ro,subvol=@home,compress=zstd,noatime "${DISK}-part3" "$MNT/home"
trap 'umount "$MNT/home" 2>/dev/null || true; umount "$MNT" 2>/dev/null || true' EXIT
echo "===== /etc/greetd/config.toml"; cat "$MNT/etc/greetd/config.toml" 2>/dev/null || true
echo "===== greeter.toml"; cat "$MNT/var/lib/noctalia-greeter/greeter.toml" 2>/dev/null | head -60
echo "===== niri config (first 60 lines)"; sed -n '1,60p' "$MNT/home/rashocean/.config/niri/config.kdl" 2>/dev/null || echo MISSING
echo "===== noctalia config (first 40 lines)"; sed -n '1,40p' "$MNT/home/rashocean/.config/noctalia/config.toml" 2>/dev/null || echo MISSING
echo "===== /var/log/journal"; ls -la "$MNT/var/log/journal" 2>/dev/null | head || echo none
if [ -d "$MNT/var/log/journal" ]; then
  echo "===== niri user journal (last boot)"; journalctl -D "$MNT/var/log/journal" -b -u niri --no-pager 2>/dev/null | tail -40
  echo "===== greetd journal"; journalctl -D "$MNT/var/log/journal" -b -u greetd --no-pager 2>/dev/null | tail -50
  echo "===== niri/noctalia/gpu journal"; journalctl -D "$MNT/var/log/journal" -b --no-pager 2>/dev/null | grep -iE 'niri|noctalia|greetd|EGL|drm|nvidia|gpu|failed' | tail -80
fi
echo "===== home niri/noctalia state dirs"; find "$MNT/home/rashocean/.local/state/noctalia" "$MNT/home/rashocean/.local/share/niri" "$MNT/home/rashocean/.cache/niri" -maxdepth 2 -type f 2>/dev/null | head -20
echo "===== systemd units in NixOS store?"; readlink "$MNT/etc/systemd/system/display-manager.service" 2>/dev/null || true
