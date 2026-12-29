#!/usr/bin/env bash
# Put the rashix config as rashix.tar.gz on the NixOS USB's existing EFIBOOT
# partition (no repartitioning; does not touch the ISO or boot files).
set -euo pipefail

USB=/dev/disk/by-id/usb-Generic_Flash_Disk_3DBB04ED-0:0
EFI="${USB}-part2"
SRC=/home/rashocean/Projects/rashix

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo bash $0"
  exit 1
fi

[ -b "$USB" ] || { echo "USB $USB not found"; exit 1; }
[ -b "$EFI" ] || { echo "EFI partition $EFI not found"; exit 1; }

TRAN=$(lsblk -ndo TRAN "$USB" | xargs)
[ "$TRAN" = "usb" ] || { echo "Refusing: $USB is not a USB device (TRAN=$TRAN)"; exit 1; }

LBL=$(blkid -o value -s LABEL "$EFI" || true)
[ "$LBL" = "EFIBOOT" ] || { echo "Refusing: unexpected label '$LBL' on $EFI (want EFIBOOT)"; exit 1; }

MNT=/mnt/rashix-usb
mkdir -p "$MNT"
mount -o rw "$EFI" "$MNT"

AVAIL=$(df -B1 --output=avail "$MNT" | tail -1)
TMP=$(mktemp /tmp/rashix-XXXX.tar.gz)
tar czf "$TMP" -C "$(dirname "$SRC")" "$(basename "$SRC")"
NEED=$(stat -c%s "$TMP")
if [ "$AVAIL" -lt $((NEED + 65536)) ]; then
  echo "Not enough space on EFIBOOT: avail=$AVAIL need=$NEED"; umount "$MNT"; rmdir "$MNT"; rm -f "$TMP"; exit 1
fi

cp "$TMP" "$MNT/rashix.tar.gz"
sync
ls -l "$MNT/rashix.tar.gz"
df -h "$MNT"
umount "$MNT"
rmdir "$MNT"
rm -f "$TMP"

echo
echo "Done. On the NixOS live ISO:"
echo "  mount /dev/disk/by-label/EFIBOOT /mnt/usb"
echo "  tar xzf /mnt/usb/rashix.tar.gz -C /tmp"
echo "  cd /tmp/rashix"
