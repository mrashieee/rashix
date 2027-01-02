#!/usr/bin/env bash
# Copy Fedora's home (non-Steam) into the NixOS home.
# Run from a NixOS live ISO or from NixOS with Fedora mounted at /mnt/fedora-home.
set -euo pipefail

SRC="${1:-/mnt/fedora-home/rashocean}"
DST="${2:-/home/rashocean}"

if [ ! -d "$SRC" ]; then
  echo "Source $SRC not found."
  echo "Mount Fedora home first:"
  echo "  sudo mkdir -p /mnt/fedora-home"
  echo "  sudo mount -o subvol=home,compress=zstd /dev/disk/by-uuid/1f45b495-e316-4970-b4a7-bf37e8fd7f80 /mnt/fedora-home"
  exit 1
fi

echo "Copying $SRC -> $DST (excluding Steam, caches, flatpak runtimes, Android, Downloads)"
echo "Dry run first? press Ctrl-C within 5s to abort."
sleep 5

sudo rsync -aHA --info=progress2 \
  --exclude='.local/share/Steam' \
  --exclude='.cache' \
  --exclude='.local/share/flatpak' \
  --exclude='.local/share/Trash' \
  --exclude='Android' \
  --exclude='Downloads' \
  "$SRC/" "$DST/"

echo "Done. Now log in once so Home Manager activation can run."
