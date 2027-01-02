# Prep decisions (2026-12-27)

## Disks (device names swap between boots — use by-id / UUID)

| Role | Drive | Stable id | Size | Current state |
|---|---|---|---|---|
| Fedora (keep as fallback) | Crucial P3 CT500P3PSSD8 | `/dev/disk/by-id/nvme-CT500P3PSSD8_25044DBF9503` | 465.8 G | btrfs `fedora` UUID `1f45b495-e316-4970-b4a7-bf37e8fd7f80`; ESP `1C54-1B86`; /boot ext4 `daeb857a-72a6-4700-9bd6-ec7a48d53e3b`; 409 G used (89%) |
| NixOS target (empty) | Micron 2400 MTFDKBA512QFM | `/dev/disk/by-id/nvme-Micron_2400_MTFDKBA512QFM_2320411D8D50` | 476.9 G | single btrfs `mstorage` UUID `a6f391c9-e914-420d-bea0-c9fb4cea7759`, only 8 K of empty `SteamLibrary` skeleton → safe to wipe |

## Planned NixOS layout on the Micron (477 G)

- p1 2 G vfat ESP, mounted `/boot` (own ESP, Fedora ESP untouched; GRUB stores kernels here too — 2 G leaves room for generations)
- p2 16 G swap partition (matches current 16 G swapfile; plus zram 8 G)
- p3 rest (~459 G) btrfs, subvolumes:
  - `@` → `/`
  - `@home` → `/home`
  - `@nix` → `/nix` (keeps the store out of root snapshots)
  - mount options `compress=zstd,noatime`
- GRUB (EFI) on p1, `configurationLimit = 20`, `useOSProber = true` to add Fedora; menu entries editable at boot with `e`

## Data plan

- Non-Steam home ≈ 168 G (Work 50 G, Documents 12 G, Games 8.6 G, Android 5.5 G, flatpak 3.4 G, Downloads 3.4 G, Pictures 0.4 G, rest) → copies into `@home` on Micron with room to spare.
- Steam library = 241 G in `~/.local/share/Steam` on the Crucial drive (241 + 168 + Nix store would exceed the 477 G drive, so it stays put for now).
  Plan: mount the Fedora `home` btrfs subvol read-write in NixOS (e.g. `/mnt/fedora-home`), then use it as a Steam library folder or symlink `~/.local/share/Steam`. Revisit (delete unused games / move library) once Fedora is retired.
- `/mstorage/SteamLibrary` skeleton is empty → discard with the old `mstorage` filesystem.
- **NTFS mounts drop:** `/mnt/games` and `/mnt/windows` are empty; the referenced NTFS UUIDs do not match any attached disk. Remove from fstab and config. (`/mnt/esp` is also an empty leftover dir.)
- `~/from-cachyos`, `~/from-windows`: archive or delete later (not needed for boot).

## What remains blocked on sudo

- Install Nix daemon on Fedora (needs user password).

## First evaluation notes (2026-12-27)

- Nix installed: Determinate Nix 3.26.0 (Nix 2.36.1), daemon active, SELinux still Enforcing.
- `nix flake check` passes; `nix build .#nixosConfigurations.rashix.config.system.build.toplevel` builds (1.3 GiB closure, /nix/store 2.5 GiB, 52 GiB free). `flake.lock` pinned.
- `en_IN.UTF-8` is not in NixOS glibc-locales → host locale set to `en_US.UTF-8` (timezone remains Asia/Kolkata).
- Placeholder `boot.loader.grub` + `fileSystems`/`swapDevices` using planned labels (`rashix-root`, `rashix-esp`, `rashix-swap`) were added to `hosts/rashix/default.nix` so evaluation/boot assertions pass. Replace with real `hardware.nix` (UUIDs) at install; labels must match at mkfs time if kept.
- Use `--accept-flake-config` on Fedora to trust our flake's niri/noctalia/nyx cache settings; on NixOS put them in `nix.settings`.

## Final pre-install build (2026-12-28)

- Full system closure builds cleanly: `nix build .#nixosConfigurations.rashix.config.system.build.toplevel` → exit 0, output 19.3 GiB (`/nix/store` 30 GiB).
- Validated at build time: niri config (niri validate), Noctalia config (noctalia config validate), Home Manager environment (packages + users), NixOS toplevel (greeter, portals, systemd units, automation timers).
- Fixes found by building: allowUnfree (NVIDIA), noto-fonts-color-emoji rename, remove clang/gcc c++ collision, libEGL -> libGL, wineWow64Packages, texliveMedium.
- Ready for install-day: follow `docs/install-today.md`; copy repo to live ISO; run `nixos-generate-config --root /mnt --show-hardware-config --no-filesystems > hosts/rashix/hardware.nix`.

## Ready-to-ship check (2026-12-28, later)

- `boot.kernelPackages = pkgs.linuxPackages_cachyos;` enabled (kernel 7.4.0). CachyOS kernel + nvidia-open 620.85.02 for 7.4.0 fetched from nyx cache; full closure built in 2m43s, 20.2 GiB.
- Remaining before first boot: generate hardware.nix on target, set user password, copy home (docs/install-today.md).
- Runtime-only items still unverified on hardware: suspend/resume, Wi-Fi/BT/audio, dGPU game FPS, Noctalia greeter login, superwhisper shortcut, AppImage smoke tests.

## Disk prepared (2026-12-28)

Micron 477 G formatted by `scripts/prepare-disk.sh` (Fedora btrfs `mstorage` + fstab entry removed; backup `/etc/fstab.bak-rashix-1798444346`; Fedora drive untouched):

| Part | Size | FS | Label | UUID | PartLABEL |
|---|---|---|---|---|---|
| nvme1n1p1 | 2 G | vfat | rashix-esp | 6939-B87D | rashix-esp |
| nvme1n1p2 | 16 G | swap | rashix-swap | bf7bf2b2-eea8-40a8-95a3-8d4abcb30528 | rashix-swap |
| nvme1n1p3 | 458.9 G | btrfs | rashix-root | c0b6c8c5-2aab-47bd-a21a-13814aab8cc1 | rashix-root |

Subvolumes created: `@`, `@home`, `@nix`. Labels match `hosts/rashix/default.nix` — no config change needed.
