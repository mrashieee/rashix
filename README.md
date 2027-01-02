<div align="center">
  <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/nixos/nixos-original.svg" width="110" alt="NixOS logo" />
  <h1>rashix</h1>
  <p><strong>NixOS + Niri + Noctalia on an ASUS TUF F15 — a complete daily-driver rice with gaming, streaming, and Secure Boot + Easy Anti-Cheat v2.</strong></p>
  <p>
    <img src="https://readme-typing-svg.demolab.com?font=JetBrains+Mono&weight=600&size=18&pause=2500&color=38bdf8&center=true&vCenter=true&width=560&lines=NixOS+27.05+%E2%9D%84%EF%B8%8F;Niri+26.04+scrollable+Wayland;Noctalia+5.8.0+shell;RTX+4060+%2B+PRIME+offload;Fortnite+%2B+Rocket+League+%2B+Roblox" alt="rashix highlights" />
  </p>
</div>

<div align="center">
  <a href="https://nixos.org"><img src="https://img.shields.io/badge/NixOS-27.05-38bdf8?style=for-the-badge&logo=nixos&logoColor=white" alt="NixOS 27.05" /></a>
  <a href="https://github.com/YaLTeR/niri"><img src="https://img.shields.io/badge/Niri-26.04-111111?style=for-the-badge&logo=wayland&logoColor=white" alt="Niri 26.04" /></a>
  <a href="https://github.com/noctalia-dev/noctalia"><img src="https://img.shields.io/badge/Noctalia-5.8.0-8b5cf6?style=for-the-badge&logoColor=white" alt="Noctalia 5.8.0" /></a>
  <a href="https://www.nvidia.com"><img src="https://img.shields.io/badge/NVIDIA-open_620.85.02-76b900?style=for-the-badge&logo=nvidia&logoColor=white" alt="NVIDIA open 620.85.02" /></a>
  <img src="https://img.shields.io/badge/Secure_Boot-enabled-22c55e?style=for-the-badge&logoColor=white" alt="Secure Boot enabled" />
  <img src="https://img.shields.io/badge/Easy_Anti--Cheat-v2-ef4444?style=for-the-badge&logoColor=white" alt="Easy Anti-Cheat v2" />
</div>

<br>

> [!TIP]
> **Just want to play?** Fortnite (EAC boot entry), Rocket League (Heroic), and Roblox (Sober) — full ordered guide: [`docs/fortnite-eac-phone-guide.md`](docs/fortnite-eac-phone-guide.md) · EAC runbook: [`docs/eac-setup.md`](docs/eac-setup.md)

---

## Screenshots

<img src="docs/readme/fastfetch.png" width="100%" alt="fastfetch on rashix — NixOS 27.05, Niri 26.04, RTX 4060" />

**Desktop — NixBlack + binary Nix wallpaper**
<img src="docs/readme/desktop.png" width="100%" alt="Clean desktop with rounded Noctalia bar" />

<table>
<tr>
<td width="50%"><img src="docs/readme/launcher.png" width="100%" alt="Noctalia launcher with Epic Games Launcher, Sober and Path of Exile 2" /><br /><sub><b>Launcher</b> — Epic Games Launcher, Sober (Roblox), PoE2, OBS Studio</sub></td>
<td width="50%"><img src="docs/readme/control-center.png" width="100%" alt="Noctalia control center" /><br /><sub><b>Control center</b> — Noctalia v5.8.0 quick toggles, media, calendar</sub></td>
</tr>
<tr>
<td width="50%"><img src="docs/readme/workspace.png" width="100%" alt="Scrolling workspace with terminal and apps" /><br /><sub><b>Workspaces</b> — scrollable columns, private chat/OBS workspaces</sub></td>
<td width="50%"><img src="docs/readme/fastfetch.png" width="100%" alt="fastfetch system info" /><br /><sub><b>fastfetch</b> — full spec at a glance</sub></td>
</tr>
</table>

---

## Components

| Component | Choice |
|:--|:--|
| **Machine** | ASUS TUF Gaming F15 FX507ZV4 — Intel i7-12700H + NVIDIA RTX 4060 Laptop (PRIME offload) + Intel Iris Xe |
| **Display** | 15.6 inch 1920x1080 @ 144 Hz internal (+ HDMI, `niri-displays` plugin) |
| **OS** | NixOS 27.05 (Axolotl) flakes + Home Manager |
| **Kernel** | CachyOS 7.4.0 daily · CachyOS-signed 7.3.9 EAC entry (`chaotic-cx/nyx`) |
| **Bootloader** | CachyOS-signed systemd-boot + enrolled Secure Boot keys (GRUB fallback kept) |
| **Compositor** | Niri 26.04 (scrollable tiling, patched) |
| **Shell** | Noctalia 5.8.0 — rounded bar, NixBlack default, 7 palettes |
| **Greeter** | Noctalia greeter |
| **Terminal** | Kitty 0.51 |
| **Browser** | LibreWolf + Chromium |
| **File manager** | Nautilus (+ sidebar bookmarks service) |
| **Themes** | Papirus monochrome icons, Breeze Qt style, WhiteSur cursors |
| **Fonts** | JetBrains Mono / Nerd Font stack |
| **Audio** | PipeWire |
| **Containers** | Podman (rootless) + Flatpak (nix-flatpak) |
| **Fetch** | fastfetch 2.72 |

## Features

- **Fortnite-ready Secure Boot chain** — `sbctl` db key signs normal kernels, CachyOS CA enrolled for the signed EAC kernel + systemd-boot, `lockdown=integrity`, `module.sig_enforce`, IOMMU/BPF-LSM hardened EAC boot entry ([details](docs/eac-setup.md)).
- **Three game launchers, zero friction** — Epic Games Launcher in the EAC entry (Fortnite), Heroic + GE-Proton (Rocket League), Sober Flatpak (Roblox). Steam + GE-Proton, GameMode, gamescope, MangoHud included.
- **Custom Noctalia plugins** — `workspaces`, `privacy` (per-app screenshot/screen-share blocking with red border), `niri-displays` (Extend/Duplicate/Laptop/External), `screen-mirror` (`wl-mirror` engine).
- **Private workspaces** — hidden `chat` and `obs` workspaces (`Mod+grave` / `Mod+Shift+O`) skipped by `Mod+1..5`, with OBS WebSocket scene hotkeys and `rashix-chat`/`rashix-privacy` helpers.
- **7 color palettes** — NixBlack (default), Ocean, Noir, Tokyo Night, Shore, Studio, Candy — dark/light variants, switchable in the picker.
- **Ephemeral root + btrfs** — tmpfs `/`, persistent `/home` + `/var`, `/nix` and `/mnt/data` on btrfs; Steam library (PoE2/CS2/Deadlock, ~256G) lives on `/mnt/data`.
- **Weekly GC** — `nix.gc` automatic weekly, 14-day retention + store optimisation.
- **Hotkey viewer** — `Mod+Shift+/` opens a searchable fzf viewer generated live from the active Niri config.
- **FHS compatibility** — `nix-ld` + `envfs` + AppImage support so pip wheels, AppImages, and prebuilt binaries just run.

## Gaming

| Game | How | Boot entry |
|:--|:--|:--|
| **Fortnite** | Epic Games Launcher 0.136.1 + EAC Linux v2 | `NixOS (eac)` |
| **Rocket League** | Heroic + GE-Proton | Normal (or EAC if it demands it) |
| **Roblox** | Sober (`org.vinegarhq.Sober`) Flatpak | Normal |
| **Steam library** | PoE2, CS2, Deadlock on `/mnt/data/SteamLibrary` | Normal |

Full step-by-step (firmware to launch): [`docs/fortnite-eac-phone-guide.md`](docs/fortnite-eac-phone-guide.md)

## Keybindings (highlights)

`Mod+Shift+/` hotkey viewer · `Mod+Space` launcher · `Mod+S` control center · `Mod+Return` terminal · `Mod+F` files · `Mod+Q` close · `Mod+O` overview · `Mod+grave` chat workspace · `Mod+Shift+O` OBS workspace · `Mod+Shift+P` privacy block · `Print` screenshot + annotate · `Alt+Space` Handy dictation · `Mod+1..5` visible workspaces

See [`home/niri/binds.nix`](home/niri/binds.nix) for all 56 bindings.

## Repository layout

```
flake.nix                    inputs + nixosConfigurations (rashix, rashix-minimal)
hosts/rashix/                bootloader (systemd-boot), kernel, storage, nix/GC,
                             base identity, hardware scan
modules/
  eac.nix                    Secure Boot + EAC v2 specialisation (Nyx)
  gaming.nix                 Steam/GE-Proton, Heroic, GameMode, gamescope
  desktop/                   Niri, greeter, portals, fonts, themes, OBS
  hardware/                  firmware, audio, network, graphics, power, ASUS
  fhs.nix                    nix-ld, envfs, AppImage
  dev.nix / services.nix     toolchain, Podman, cloudflared, Flatpak
home/
  niri/                      compositor config + binds + window rules
  noctalia.nix               shell settings + palettes
  noctalia-plugins/          workspaces, privacy, niri-displays, screen-mirror
  flatpak.nix                declarative Flatpaks (Sober, Spotify)
  automation/                career-refresh, news-desk, room-check-share timers
scripts/                     update, install, maintenance helpers
docs/                        EAC runbook, phone guide, install notes
```

## Install / update

```sh
git clone https://github.com/mrashieee/rashix.git
cd rashix
sudo nixos-rebuild boot --flake .#rashix --install-bootloader |& nom
```

First install on new hardware: boot `rashix-minimal`, then switch to `rashix` — see [`docs/install-minimal.md`](docs/install-minimal.md). For the Secure Boot + EAC activation order, follow [`docs/fortnite-eac-phone-guide.md`](docs/fortnite-eac-phone-guide.md) exactly (Secure Boot stays **off** until keys are enrolled and kernels signed).

## Credits

NixOS · Niri · Noctalia · Chaotic Nyx (EAC support) · every r/unixporn rice that suffered so this one didn't have to.

<div align="center">
  <sub>rashix — built generation by generation, verified boot by boot.</sub>
</div>