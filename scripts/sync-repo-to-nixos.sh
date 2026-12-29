#!/usr/bin/env bash
# Copy the current Fedora copy of ~/Projects/rashix into the NixOS home on the Micron
# (before rebooting / running nixos-rebuild).
set -euo pipefail
if [ "$(id -u)" -ne 0 ]; then echo "Run with sudo: sudo bash $0"; exit 1; fi
DISK=/dev/disk/by-id/nvme-Micron_2400_MTFDKBA512QFM_2320411D8D50
MNT=/mnt/rashix-home
mkdir -p "$MNT"
mountpoint -q "$MNT" || mount -o subvol=@home,compress=zstd,noatime "${DISK}-part3" "$MNT"
mkdir -p "$MNT/rashocean/Projects/rashix"
rsync -a --delete /home/rashocean/Projects/rashix/ "$MNT/rashocean/Projects/rashix/"
chown -R 1000:1000 "$MNT/rashocean/Projects/rashix" 2>/dev/null || true
sync
umount "$MNT"
rmdir "$MNT" 2>/dev/null || true
echo "Synced repo to NixOS home."
