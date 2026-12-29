#!/usr/bin/env bash
# Run on Fedora with sudo. Mounts the NixOS home, moves the old Fedora
# ~/.config/systemd/user dir aside so Home Manager can manage units, and syncs
# the latest repo into the NixOS home.
set -euo pipefail
if [ "$(id -u)" -ne 0 ]; then echo "Run with sudo: sudo bash $0"; exit 1; fi
DISK=/dev/disk/by-id/nvme-Micron_2400_MTFDKBA512QFM_2320411D8D50
MNT=/mnt/rashix-home
mkdir -p "$MNT"
mountpoint -q "$MNT" || mount -o subvol=@home,compress=zstd,noatime "${DISK}-part3" "$MNT"
trap 'umount "$MNT" 2>/dev/null || true; rmdir "$MNT" 2>/dev/null || true' EXIT

TARGET="$MNT/rashocean/.config/systemd/user"
if [ -d "$TARGET" ]; then
  BAK="$TARGET.fedora-backup-$(date +%s)"
  echo "Moving old systemd user units aside: $BAK"
  mv "$TARGET" "$BAK"
fi

mkdir -p "$MNT/rashocean/Projects/rashix"
rsync -a --delete /home/rashocean/Projects/rashix/ "$MNT/rashocean/Projects/rashix/"
chown -R 1000:1000 "$MNT/rashocean/Projects/rashix" 2>/dev/null || true
sync
echo "Done: old systemd user units backed up, repo synced."
