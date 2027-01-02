# Install day (NixOS on the Micron 477 G, Fedora stays on the Crucial)

> **Preferred route now is the minimal-from-Fedora install: `docs/install-minimal.md`.**
> This live-ISO guide remains as a fallback/rescue route.

## Status right now (2026-12-28)

| Item | State |
|---|---|
| Fedora drive (Crucial `CT500P3PSSD8`, 466 G) | intact — fallback OS + 241 G Steam library |
| Micron 477 G (`nvme-Micron_2400_MTFDKBA512QFM_2320411D8D50`) | **prepared**: `rashix-esp` 2 G vfat, `rashix-swap` 16 G swap, `rashix-root` 458.9 G btrfs with `@`, `@home`, `@nix` |
| USB flash (7.8 G) | NixOS minimal 26.11 ISO written, `EFIBOOT` partition present |
| Config repo | on Fedora at `~/Projects/rashix`; put on USB with `scripts/usb-add-repo.sh` (below) |
| Secure Boot | off (no signing needed) |
| Full closure | prebuilt and verified on Fedora (20.2 GiB, CachyOS kernel 7.4.0 + NVIDIA) |

Device names (`nvme0`/`nvme1`) swap between boots — always use the `by-id` path:
```
/dev/disk/by-id/nvme-Micron_2400_MTFDKBA512QFM_2320411D8D50
```
Fedora drive: `/dev/disk/by-id/nvme-CT500P3PSSD8_25044DBF9503` — do not touch.

## 0. Before rebooting (on Fedora)

Put the config on the USB's existing `EFIBOOT` partition (no repartitioning):
```bash
sudo bash ~/Projects/rashix/scripts/usb-add-repo.sh
```
It creates `/rashix.tar.gz` on the USB. Then reboot and pick the USB from the firmware boot
menu (ASUS TUF: `Esc` / `F8` → UEFI: Generic Flash Disk).

## 1. Live ISO: connect network

NixOS minimal ISO boots to a root shell. Connect Wi-Fi/Ethernet:
```bash
nmtui          # or: iwctl
ping -c1 nixos.org
```
(Needed to download the closure — caches used: nixos, niri, noctalia, nyx.)

## 2. Mount the already-prepared Micron (no formatting needed)

```bash
DISK=/dev/disk/by-id/nvme-Micron_2400_MTFDKBA512QFM_2320411D8D50
mount -o subvol=@,compress=zstd,noatime "${DISK}-part3" /mnt
mkdir -p /mnt/home /mnt/nix /mnt/boot
mount -o subvol=@home,compress=zstd,noatime "${DISK}-part3" /mnt/home
mount -o subvol=@nix,compress=zstd,noatime  "${DISK}-part3" /mnt/nix
mount "${DISK}-part1" /mnt/boot
swapon "${DISK}-part2"
```
Check: `lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINTS` should show `rashix-esp` on `/mnt/boot`,
`rashix-root` subvols on `/mnt` `/mnt/home` `/mnt/nix`, `rashix-swap` as swap.

## 3. Get the config + real hardware.nix

```bash
mkdir -p /mnt/usb
mount /dev/disk/by-label/EFIBOOT /mnt/usb
tar xzf /mnt/usb/rashix.tar.gz -C /tmp
cd /tmp/rashix
nixos-generate-config --root /mnt --show-hardware-config --no-filesystems > hosts/rashix/hardware.nix
```
(`--no-filesystems` keeps our label-based `fileSystems` in `hosts/rashix/default.nix`.)
Quick check: `head -20 hosts/rashix/hardware.nix` should mention nvme/btrfs.

## 4. Install

```bash
nixos-install --flake /tmp/rashix#rashix
```
- Installs GRUB (EFI) on the Micron 2 G ESP as `rashix-esp`, adds UEFI entry; Fedora's ESP untouched.
- At the end it asks for a **root** password. Then set the user password:
```bash
nixos-enter --root /mnt -c 'passwd rashocean'
```

## 5. Copy home from Fedora before first reboot (fastest; still in live ISO)

```bash
mkdir -p /mnt/fedora-home
mount -o subvol=home,ro,compress=zstd \
  /dev/disk/by-uuid/1f45b495-e316-4970-b4a7-bf37e8fd7f80 /mnt/fedora-home

# rsync may not be on the live ISO:
nix-shell -p rsync --run '
rsync -aHA --info=progress2 \
  --exclude=".local/share/Steam" \
  --exclude=".cache" \
  --exclude=".local/share/flatpak" \
  --exclude=".local/share/Trash" \
  --exclude="Android" \
  --exclude="Downloads" \
  /mnt/fedora-home/rashocean/ /mnt/home/rashocean/
'
```
Copies ~160 G (Work, Documents, Games, `.config`, `.local/share` minus Steam/flatpak, etc.).
Steam's 241 G stays on the Crucial drive.

## 6. First boot

1. **GRUB menu** → pick `NixOS` (Fedora is listed too via os-prober; `e` edits entries).
2. Log in at **Noctalia Greeter** as `rashocean` with the password from step 4 → session `Niri`.
3. Smoke checks:
   ```bash
   nvidia-smi
   niri msg outputs
   ping -c1 nixos.org
   ```
   Check audio, Bluetooth, Wi-Fi, touchpad, brightness keys.
4. Mount Fedora home and hook Steam's old library:
   ```bash
   sudo mkdir -p /mnt/fedora-home
   sudo mount -o subvol=home /dev/disk/by-uuid/1f45b495-e316-4970-b4a7-bf37e8fd7f80 /mnt/fedora-home
   ```
   Steam → Settings → Storage → Add Drive →
   `/mnt/fedora-home/rashocean/.local/share/Steam/steamapps`.
   (Make the mount permanent later with `fileSystems."/mnt/fedora-home"` in the config.)

## 7. Post-install jobs

```bash
chmod +x ~/Projects/rashix/scripts/*.sh
~/Projects/rashix/scripts/install-flatpaks.sh
systemctl --user list-timers --all      # news-desk, career-refresh, project-research
systemctl --user status superwhisper     # dictation daemon
```
- Superwhisper binary/configs come with the home copy; runs through nix-ld; self-update timer is
  deliberately not migrated.
- OpenCode is the nixpkgs `opencode` package (2.5.0), not the AppImage.
- Monthly: run `~/Projects/rashix/scripts/monthly-update.sh` (flake update + switch + flatpak update).

## 8. If something goes wrong

- **Fedora is intact** on the Crucial drive: pick it in GRUB or firmware boot menu.
- GRUB → "NixOS generations" for an older generation; or `sudo nixos-rebuild switch --rollback`.
- If `nixos-install` errors, copy the error text (or photo) — config is still on Fedora at
  `~/Projects/rashix` and on the USB as `/rashix.tar.gz`.
- No data was removed from Fedora; after a stable week decide what to delete.
