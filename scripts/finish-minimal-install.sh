#!/usr/bin/env bash
# Finish the minimal install after a partial run: the home copy is already there;
# this verifies it without copying SELinux xattrs, copies NetworkManager profiles,
# and unmounts the Micron.
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo bash $0"
  exit 1
fi

MNT=/mnt
mountpoint -q "$MNT/home" || { echo "Micron not mounted at $MNT; run minimal-install-from-fedora.sh first."; exit 1; }

echo "== syncing home (no xattrs; fast no-op if already copied)"
rsync -aHA --info=progress2 \
  --exclude='.local/share/Steam' \
  --exclude='.cache' \
  --exclude='.local/share/flatpak' \
  --exclude='.local/share/Trash' \
  --exclude='Android' \
  --exclude='Downloads' \
  /home/rashocean/ "$MNT/home/rashocean/"

echo "== copying NetworkManager connections (Wi-Fi profiles)"
if [ -d /etc/NetworkManager/system-connections ]; then
  mkdir -p "$MNT/etc/NetworkManager/system-connections"
  cp -a /etc/NetworkManager/system-connections/. "$MNT/etc/NetworkManager/system-connections/" 2>/dev/null || true
  chown -R 0:0 "$MNT/etc/NetworkManager/system-connections" 2>/dev/null || true
  chmod 600 "$MNT"/etc/NetworkManager/system-connections/* 2>/dev/null || true
fi

sync
echo "== unmounting target"
umount "$MNT/boot" "$MNT/nix" "$MNT/home" "$MNT" 2>/dev/null || umount -R "$MNT" || true

cat <<'EOF'

Done. Reboot and pick "NixOS" in GRUB (Fedora stays available).
Log in at the console as rashocean, then:
  sudo nixos-rebuild switch --flake ~/Projects/rashix#rashix --option accept-flake-config true
Then reboot into Niri/Noctalia.
EOF
