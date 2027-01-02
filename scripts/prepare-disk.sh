#!/usr/bin/env bash
# Prepare the empty Micron 477 G drive for NixOS (run on Fedora with sudo).
# WIPES the Micron only (identified by by-id); Fedora's Crucial drive is untouched.
# Creates: p1 2 G ESP "rashix-esp", p2 16 G swap "rashix-swap",
#          p3 btrfs "rashix-root" with subvolumes @, @home, @nix.
set -euo pipefail

DISK=/dev/disk/by-id/nvme-Micron_2400_MTFDKBA512QFM_2320411D8D50
FSTAB=/etc/fstab

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo bash $0"
  exit 1
fi

if [ ! -e "$DISK" ]; then
  echo "Target disk $DISK not found"; exit 1
fi

# Safety checks
MODEL=$(lsblk -ndo MODEL "$DISK" | xargs)
SIZE=$(lsblk -ndo SIZE "$DISK" | xargs)
echo "Target: $DISK"
echo "Model : $MODEL"
echo "Size  : $SIZE"
if ! echo "$MODEL" | grep -q 'Micron_2400'; then
  echo "Refusing: model is not the Micron 2400 (got '$MODEL')"; exit 1
fi

ROOTSRC=$(findmnt -no SOURCE /)
HOMESRC=$(findmnt -no SOURCE /home || true)
for src in "$ROOTSRC" "$HOMESRC"; do
  if [ -n "$src" ] && [ "$(lsblk -no PKNAME "$src" 2>/dev/null | head -1)" = "$(basename "$(readlink -f "$DISK")")" ]; then
    echo "Refusing: $DISK holds $src"; exit 1
  fi
done

if [ "${1:-}" != "--yes" ]; then
  echo
  echo "This will ERASE ALL DATA on $DISK (current mount: /mstorage, empty old btrfs)."
  read -r -p "Type WIPE to continue: " confirm
  [ "$confirm" = "WIPE" ] || { echo "Aborted."; exit 1; }
fi

# Steam's pressure-vessel runtime bind-mounts Steam libraries (e.g. /mstorage/SteamLibrary)
# into its own mount namespace; that keeps the disk busy even after /mstorage is unmounted.
if pgrep -u rashocean -f 'pressure-vessel|steamwebhelper|steam-runtime' >/dev/null 2>&1; then
  echo "Steam (or its pressure-vessel container) is running and holds /mstorage in its namespace."
  echo "Quit Steam completely, then rerun this script. (No changes were made by this check.)"
  exit 1
fi

# Unmount if mounted
if mountpoint -q /mstorage; then
  echo "Unmounting /mstorage..."
  umount /mstorage
fi

# Stop Fedora from trying to mount the old /mstorage UUID at boot
if grep -qE '^[^#].*[[:space:]]/mstorage[[:space:]]' "$FSTAB"; then
  cp -a "$FSTAB" "${FSTAB}.bak-rashix-$(date +%s)"
  sed -i -E 's|^([^#].*[[:space:]]/mstorage[[:space:]].*)$|# disabled by rashix prepare-disk: \1|' "$FSTAB"
  systemctl daemon-reload
  echo "Commented out /mstorage in /etc/fstab (backup saved)."
fi

# Any process with the disk still mounted in its mount namespace (e.g. leftover
# bwrap / xdg-dbus-proxy from Steam's pressure-vessel or a Flatpak app) blocks reread.
DEVNAME=$(basename "$(readlink -f "$DISK")")
HOLDERS=""
for f in /proc/[0-9]*/mountinfo; do
  if grep -q "$DEVNAME" "$f" 2>/dev/null; then
    pid=${f#/proc/}; pid=${pid%/mountinfo}
    HOLDERS="$HOLDERS $pid($(cat "/proc/$pid/comm" 2>/dev/null || echo '?'))"
  fi
done
if [ -n "$HOLDERS" ]; then
  echo "Disk $DEVNAME is still mounted in the namespace of:$HOLDERS"
  echo "Kill those processes (they are your own user's leftover sandbox helpers) and rerun:"
  echo "  kill <pid>"
  exit 1
fi

# Partition (parted mklabel replaces the old partition table; no separate wipefs needed)
echo "Partitioning $DISK..."
if ! parted -s "$DISK" mklabel gpt; then
  echo "parted mklabel failed; trying sfdisk fallback..."
  sfdisk --wipe=always --wipe-partitions=always "$DISK" <<'EOF'
label: gpt
start=2048, size=2G, type=C12A7328-F81F-11D2-BA4B-00A0C93EC93B, name="rashix-esp"
size=16G, type=0657FD6D-A4AB-43C4-84E5-0933C84B4F4F, name="rashix-swap"
type=0FC63DAF-8483-4772-8E79-3D69D8477DE4, name="rashix-root"
EOF
fi
parted -s "$DISK" print
parted -s "$DISK" mkpart rashix-esp fat32 1MiB 2049MiB
parted -s "$DISK" set 1 esp on
parted -s "$DISK" mkpart rashix-swap linux-swap 2049MiB 18433MiB
parted -s "$DISK" mkpart rashix-root btrfs 18433MiB 100%
partprobe "$DISK"
udevadm settle

P1="${DISK}-part1"
P2="${DISK}-part2"
P3="${DISK}-part3"
for p in "$P1" "$P2" "$P3"; do [ -b "$p" ] || { echo "Missing partition $p"; exit 1; }; done

# Format
echo "Formatting..."
mkfs.vfat -F 32 -n rashix-esp "$P1"
mkswap -L rashix-swap "$P2"
mkfs.btrfs -f -L rashix-root "$P3"

# Subvolumes
echo "Creating btrfs subvolumes @, @home, @nix..."
MNT=/mnt/rashix-prep
mkdir -p "$MNT"
mount -o compress=zstd,noatime "$P3" "$MNT"
btrfs subvolume create "$MNT/@" "$MNT/@home" "$MNT/@nix"
sync
umount "$MNT"
rmdir "$MNT"
rmdir /mstorage 2>/dev/null || true

echo
echo "Done. Result:"
lsblk -o NAME,SIZE,FSTYPE,LABEL,UUID "$DISK"
blkid "${DISK}-part1" "${DISK}-part2" "${DISK}-part3" || true
echo
echo "Next: on the NixOS live ISO, mount with subvols and run the install (docs/install-today.md)."
