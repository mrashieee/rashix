#!/usr/bin/env bash
# Minimal NixOS install straight from Fedora onto the prepared Micron disk,
# then copies the home folder from Fedora while still running Fedora.
# After reboot into minimal NixOS: sudo nixos-rebuild switch --flake ~/Projects/rashix#rashix
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo bash $0"
  exit 1
fi

DISK=/dev/disk/by-id/nvme-Micron_2400_MTFDKBA512QFM_2320411D8D50
REPO=/home/rashocean/Projects/rashix
MNT=/mnt
export PATH=/nix/var/nix/profiles/default/bin:$PATH

[ -b "${DISK}-part3" ] || { echo "Micron partitions not found at $DISK"; exit 1; }

echo "== mounting prepared Micron at $MNT"
mkdir -p "$MNT"
mountpoint -q "$MNT" || mount -o subvol=@,compress=zstd,noatime "${DISK}-part3" "$MNT"
mkdir -p "$MNT/home" "$MNT/nix" "$MNT/boot"
mountpoint -q "$MNT/home" || mount -o subvol=@home,compress=zstd,noatime "${DISK}-part3" "$MNT/home"
mountpoint -q "$MNT/nix"  || mount -o subvol=@nix,compress=zstd,noatime  "${DISK}-part3" "$MNT/nix"
mountpoint -q "$MNT/boot" || mount "${DISK}-part1" "$MNT/boot"

echo "== resolving nixos-install-tools"
TOOLS=$(nix build --accept-flake-config --no-link --print-out-paths nixpkgs#nixos-install-tools 2>/dev/null | tail -1)
export PATH="$TOOLS/bin:$PATH"
command -v nixos-install >/dev/null || { echo "nixos-install not found"; exit 1; }

echo "== generating hosts/rashix/hardware.nix (no fileSystems)"
nixos-generate-config --root "$MNT" --show-hardware-config --no-filesystems > "$REPO/hosts/rashix/hardware.nix"
chown 1000:1000 "$REPO/hosts/rashix/hardware.nix" 2>/dev/null || true

echo "== installing minimal NixOS (rashix-minimal)"
# Skip nixos-install's own bootloader step: on a non-NixOS host its chroot lacks
# the host nixos-enter PATH tools (mount). We install the bootloader ourselves below
# using tools from the target store.
nixos-install --root "$MNT" --flake "$REPO#rashix-minimal" \
  --option accept-flake-config true --no-bootloader --no-root-password

echo "== installing GRUB bootloader (target-store tools)"
mkdir -p "$MNT/run"
ln -sfn /nix/var/nix/profiles/system "$MNT/run/current-system"
nixos-enter --root "$MNT" -- /nix/var/nix/profiles/system/sw/bin/bash -c '
set -e
for d in /nix/store/*-util-linux-*/bin /nix/store/*-coreutils-*/bin; do
  [ -x "$d/mount" ] && export PATH="$d:$PATH" && break
done
for d in /nix/store/*-coreutils-*/bin; do
  [ -x "$d/mkdir" ] && export PATH="$d:$PATH" && break
done
export PATH="$PATH:/run/current-system/sw/bin:/run/wrappers/bin:/nix/var/nix/profiles/system/sw/bin"
hash -r
mount --rbind --mkdir / /mnt
mount --make-rslave /mnt
NIXOS_INSTALL_BOOTLOADER=1 /run/current-system/bin/switch-to-configuration boot
umount -R /mnt || true
'

echo "== set user password"
nixos-enter --root "$MNT" -c '
  set -- /nix/store/*-shadow-*/bin/passwd
  PASSWD="$1"
  [ -x "$PASSWD" ] || { echo "passwd binary not found"; exit 1; }
  exec "$PASSWD" rashocean
'

if [ "${SKIP_HOME:-0}" != "1" ]; then
  echo "== copying home /home/rashocean -> $MNT/home/rashocean (Steam/caches excluded)"
  mkdir -p "$MNT/home/rashocean"
  rsync -aHA --info=progress2 \
    --exclude='.local/share/Steam' \
    --exclude='.cache' \
    --exclude='.local/share/flatpak' \
    --exclude='.local/share/Trash' \
    --exclude='Android' \
    --exclude='Downloads' \
    /home/rashocean/ "$MNT/home/rashocean/"
fi

echo "== copying NetworkManager connections (Wi-Fi profiles) to target"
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

Done. Reboot and pick "NixOS" in the GRUB menu (Fedora stays available).

Log in at the console as rashocean, then apply the full config:
  sudo nixos-rebuild switch --flake ~/Projects/rashix#rashix --option accept-flake-config true
Then reboot into Niri/Noctalia.

If something fails between here and the full rebuild:
- Fedora is untouched; select it in GRUB.
- Re-run this script (it remounts the Micron cleanly).
EOF
