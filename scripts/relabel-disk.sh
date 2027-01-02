#!/usr/bin/env bash
# Rename the Micron filesystem labels + GPT partition names to the rashix names.
# Requires the Micron to be unmounted. After this you MUST rebuild/reinstall the
# minimal NixOS (its boot config embeds the label): run minimal-install-from-fedora.sh.
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo bash $0"
  exit 1
fi

DISK=/dev/disk/by-id/nvme-Micron_2400_MTFDKBA512QFM_2320411D8D50
[ -b "${DISK}-part3" ] || { echo "Micron partitions not found at $DISK"; exit 1; }

if findmnt -rn -o SOURCE | grep -q "$(basename "$DISK")"; then
  echo "Refusing: a partition of the Micron is mounted (e.g. /mnt from an install run)."
  echo "Unmount /mnt first (sudo umount -R /mnt)."
  exit 1
fi

echo "== renaming filesystem labels"
fatlabel "${DISK}-part1" rashix-esp
swaplabel -L rashix-swap "${DISK}-part2"
btrfs filesystem label "${DISK}-part3" rashix-root

echo "== renaming GPT partition names"
parted -s "$DISK" name 1 rashix-esp
parted -s "$DISK" name 2 rashix-swap
parted -s "$DISK" name 3 rashix-root

udevadm settle
echo "== result"
lsblk -o NAME,SIZE,FSTYPE,LABEL,PARTLABEL,UUID "$DISK"
blkid "${DISK}-part1" "${DISK}-part2" "${DISK}-part3"

cat <<'NOTE'

Labels changed. The currently installed minimal NixOS still boots by the OLD labels,
so before rebooting run:
  sudo bash ~/Projects/rashix/scripts/minimal-install-from-fedora.sh
Fedora stays bootable meanwhile.
NOTE
