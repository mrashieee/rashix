# rashix

NixOS configuration for the ASUS TUF F15 (RTX 4060 + Iris Xe): NixOS unstable, Niri, Noctalia shell.

## Layout

```
flake.nix                    inputs + nixosConfigurations (rashix, rashix-minimal)
hosts/rashix/
  default.nix                full system: imports host + feature modules
  minimal.nix                fast first-install system
  hardware.nix               generated hardware scan (nixos-generate-config)
  base.nix                   hostname, locale, users, stateVersion, allowUnfree
  bootloader.nix             GRUB + Intel VMD/nvme initrd setup
  kernel.nix                 CachyOS kernel (Chaotic-Nyx)
  filesystems.nix            btrfs subvolumes, /boot, swap
  storage.nix                zram + Crucial SSD at /mnt/data
  nix.nix                    binary caches, store optimisation, GC

modules/
  hardware/                  firmware, audio, network/BT, graphics, power, ASUS,
                             OBS virtual camera, Orcus mouse
  desktop/                   Niri, greeter/login, portals, fonts, themes,
                             Nautilus, OBS Studio, default apps
  gaming.nix                 Steam, controllers, GameMode, wine/gamescope/mangohud
  fhs.nix                    nix-ld, envfs, AppImage support
  dev.nix                    system dev toolchain and CLI tools
  services.nix               Podman, cloudflared, Flatpak host support

home/
  default.nix                Home Manager entry: imports all modules below
  apps.nix                   user desktop applications
  wayland-dev.nix            C++/Wayland development packages
  theme.nix                  cursor, GTK theme, Papirus monochrome activation
  dotfiles.nix               kitty/qt6ct/MangoHud configs and bashrc
  desktop-entries.nix        Live Chat Studio + VLC desktop entries
  handy.nix                  Handy dictation setup (shortcut owned by Niri)
  flatpak.nix                declarative user Flatpaks + Spicetify hooks
  nautilus.nix               Nautilus sidebar bookmarks service/timer
  noctalia.nix               Noctalia shell settings
  noctalia-palette.nix       Nix Black palette data
  noctalia-plugins.nix       local workspace/privacy plugins
  niri/
    default.nix              Niri settings + generated config includes
    binds.nix                Niri keybinds
    window-rules.nix         window placement/appearance rules
  automation/                user services/timers: career-refresh, news-desk,
                             project-research, zapzap-image-rename, room-check-share
  scripts/                   helper scripts packaged as Nix derivations
                             (including niri-hotkeys: floating fzf viewer)
  noctalia-plugins/          Luau plugin sources for workspaces + privacy
  patches/                   Noctalia patch
  privacy-ctl.py             per-app screenshot/screen-share block helper
  nautilus-bookmarks.py      Nautilus sidebar refresh script
  niri-hotkeys.py            dynamic hotkey viewer parser (reads active config.kdl)
  kitty.conf, qt6ct.conf, mangohud.conf, bashrc, templates

scripts/                     install/update/maintenance scripts (monthly-update.sh, etc.)
docs/                        install notes and cpp-wayland-shell.md
CHECKLIST.md, PREP.md        historical migration notes
```

## Before the first boot

1. Nix is installed on the Fedora box via the Determinate Nix installer (SELinux-enforcing needs its policy; the official installer refuses).
2. Iterate on Fedora:
   `nix flake check --no-build --accept-flake-config`
   `nix build --accept-flake-config .#nixosConfigurations.rashix.config.system.build.toplevel`
   (`--accept-flake-config` trusts the flake's niri/noctalia/nyx cache settings on this box; on NixOS the caches move into `nix.settings`.)
3. On the target NixOS install, generate hardware config:
   `nixos-generate-config --show-hardware-config > hosts/rashix/hardware.nix`
4. Install NixOS to the empty 477 G NVMe (`/dev/nvme1n1`), leaving Fedora on nvme0 as fallback.

## Notes

- `/usr/bin/python3` in _hub / news-desk automation must become `python3` (or enable envfs) before migrating the timers.
- Noctalia and niri do NOT follow nixpkgs, so the binary caches stay valid.
