# rashix — migration checklist

Tick items as they land in the repo. Target file noted in parentheses.

## 0. Prep (current Fedora box)

- [x] Install Nix on Fedora (daemon) via Determinate Nix installer (SELinux-enforcing compatible; Determinate Nix 3.26.0 / Nix 2.36.1)
- [x] `nix flake check` passes (evaluated NixOS configuration; `--accept-flake-config` activates our caches)
- [x] `nixos-rebuild build --flake .#rashix` equivalent passes: `nix build .#nixosConfigurations.rashix.config.system.build.toplevel` → 1.3 GiB closure, built from cache
- [x] Free space on Fedora drive (89% used) or commit to installing on the empty drive → decided: empty Micron 477 G (see PREP.md)
- [x] Decide disk layout for the 477 G Micron: ESP 2 G + swap 16 G + btrfs (@, @home, @nix) (see PREP.md)
- [x] Confirm Steam library location: 241 G in `~/.local/share/Steam` (Crucial), `/mstorage/SteamLibrary` is empty → keep Steam on Crucial, mount Fedora home in NixOS (see PREP.md)
- [x] Decide NTFS `/mnt/games` and `/mnt/windows` → drop, no matching disks (see PREP.md)
- [x] Home migration plan: copy 168 G non-Steam home to NixOS `@home`; keep Steam on Fedora home subvol mounted in NixOS (see PREP.md)

- [x] Micron NixOS disk prepared on Fedora (`scripts/prepare-disk.sh`): ESP 2 G `rashix-esp`, swap 16 G `rashix-swap`, btrfs 458.9 G `rashix-root` with `@`/`@home`/`@nix`; Fedora `/mstorage` fstab line removed

## 1. Host basics — `hosts/rashix/default.nix`, `hardware.nix`

- [ ] Generate `hardware.nix` on target with `--no-filesystems` so label-based `fileSystems` stay: see `docs/install-today.md` step 3
- [x] Bootloader: GRUB in EFI mode on the NixOS ESP (`boot.loader.grub.enable`, `efiSupport`, `device = "nodev"`, `efi.canTouchEfiVariables`), `configurationLimit = 20`, `useOSProber = true` for Fedora; entries editable with `e` at boot
- [x] `fileSystems` set for root/home/nix/boot/swap using planned labels; real `hardware.nix` still generated on target (`--no-filesystems`)
- [x] `nix.settings.experimental-features = [ "nix-command" "flakes" ]`
- [x] `nix.settings.trusted-users = [ "root" "rashocean" ]`
- [x] GC + store optimise: `nix.gc.automatic = true`, `nix.settings.auto-optimise-store = true`
- [x] Locale `en_US.UTF-8`, timezone `Asia/Kolkata`, keyboard layout `us`
- [x] User `rashocean`: wheel, networkmanager, video, audio, input, uinput, docker (+ password set on install day)
- [x] `system.stateVersion = "26.11"` (matches current nixpkgs release)
- [x] Secure Boot confirmed disabled
- [x] Swap: `zramSwap.enable = true` + 16 G swap partition placeholder (see PREP.md)
- [x] `hardware.cpu.intel.updateMicrocode = true`, `hardware.enableRedistributableFirmware = true`
- [x] `services.fwupd.enable = true`

## 2. Hardware / laptop — `modules/hardware/`

- [x] Intel Wi-Fi driver + firmware
- [x] `networking.networkmanager.enable = true`
- [x] `hardware.bluetooth.enable = true` (+ `powerOnBoot = true`)
- [x] Audio: `services.pipewire` + alsa + pulse, `security.rtkit.enable = true`
- [x] `hardware.graphics.enable = true` (Mesa, Vulkan, VA-API, 32-bit for Steam/Wine)
- [x] NVIDIA: `services.xserver.videoDrivers = [ "nvidia" ]`, `hardware.nvidia.modesetting.enable = true`
- [x] NVIDIA: chosen `hardware.nvidia.open = true` (620 supports RTX 4060)
- [x] Hybrid graphics: `hardware.nvidia.prime.offload` enabled with bus IDs PCI:0:2:0 / PCI:1:0:0 (+ `nvidia-offload`) — [ ] optionally MUX dGPU-only in BIOS later
- [ ] Wayland env: try defaults first under offload; add `GBM_BACKEND`/`__GLX_VENDOR_LIBRARY_NAME`/`NVD_BACKEND=direct` only if Niri on NVIDIA needs them
- [x] `services.power-profiles-daemon.enable = true` + `services.upower.enable = true` (+ thermald, fwupd, fstrim)
- [x] ASUS TUF extras: `services.asusd`, `services.supergfxd`, `programs.rog-control-center` enabled
- [x] OBS virtual camera: `v4l2loopback` via `boot.extraModulePackages` + `boot.kernelModules` + modprobe options
- [ ] `programs.light` not needed; brightness + lid handled by Niri/Noctalia (`brightnessctl` if needed)
- [x] Orcus mouse udev rule in `modules/hardware/` (`30fa:1440`, uaccess)
- [ ] Suspend / resume test on TUF (needs real hardware)

## 3. Kernel — `hosts/rashix/default.nix` (after first rebuild)

- [x] Chaotic-Nyx cache validated directly (trusted users active) — single-step kernel enable works
- [x] `boot.kernelPackages = pkgs.linuxPackages_cachyos;` (kernel 7.4.0)
- [ ] (Optional) Chaotic extras: `mesa-git`/`gamescope_git`/`proton-cachyos` — skipped for now, add only if a game needs them
- [x] Cache hit confirmed: dry-run fetched CachyOS kernel + nvidia-open 620.85.02 for 7.4.0 from nyx cache
- [x] NVIDIA modules prebuilt for CachyOS 7.4.0 from nyx cache; last closure built in 2m43s

## 4. Desktop: Niri + Noctalia — `modules/desktop/`, `home/niri/`, `home/noctalia.nix`

- [x] niri-flake: `programs.niri.enable = true` (uses `niri-unstable` from niri.cachix) + session package
- [x] Home Manager: `home/niri/` — US layout, Super mod, tap/natural-scroll/dwt off, eDP-1 1920x1080@144 scale 1, gaps 12, binds + Noctalia IPC keybinds, spawn-at-startup noctalia
- [x] XWayland: `xwayland-satellite` in home packages (niri auto-spawns it on demand since 25.08)
- [x] Noctalia: `home/noctalia.nix` — dark theme generated from wallpaper (`m3-content`), black-hole.jpg wallpaper, top bar, dock disabled, backdrop off
- [x] Noctalia launch: `spawn-at-startup = [ noctalia ]` in niri config (official Niri guide); systemd-service variant noted in home/noctalia.nix
- [x] Noctalia recommended services all enabled in `modules/hardware/`
- [x] Login manager: Noctalia Greeter (`services.displayManager.noctalia-greeter.enable = true`, greetd)
- [x] Portals: niri module adds xdg-desktop-portal-gnome; `xdg.portal.config.common/niri.default = [ gnome gtk ]`, extra gtk portal
- [x] Keyring: gnome-keyring enabled via niri-flake NixOS module
- [x] Polkit agent: provided by niri-flake (`niri-flake-polkit`, KDE agent service); Noctalia internal polkit_agent left false
- [x] Fonts: noto-fonts, noto-fonts-emoji, nerd-fonts.jetbrains-mono + enableDefaultPackages
- [ ] Cursor theme (default Adwaita for now; set later)
- [ ] Screen lock / idle / screenshots runtime check via Noctalia (no swaylock/swayidle installed)
- [x] Clipboard: `wl-clipboard` in home packages

- [x] Default apps: LibreWolf (browser), Luciole `dev.noctalia.luciole.desktop` (file manager), Emacs kept for text/plain
- [x] Quickshell deliberately NOT installed (Noctalia v5 is native); C++ toolchain + Wayland dev libs added to home packages
- [x] C++ custom-shell learning guide written: `docs/cpp-wayland-shell.md`

## 5. Gaming — `modules/gaming.nix`

- [x] `programs.steam.enable = true` (handles FHS, 32-bit, Proton)
- [x] `programs.steam.gamescopeSession.enable = true`
- [x] `programs.gamemode.enable = true`
- [x] `mangohud` package in systemPackages (no `programs.mangohud` module in current nixpkgs)
- [x] `hardware.steam-hardware.enable = true` (controllers / Steam Controller udev)
- [ ] Re-point Steam library folders + verify games (runtime, after migration): PoE 2, Path of Exile, Warframe, Terraria, CS2, The Binding of Isaac, Brawlhalla, Dub With Friends, Sky: Children of the Light, Siralim Ultimate, AION2, ABInfinite, Aniimo
- [ ] Proton versions (10/11/Experimental) redownloaded by Steam on first launch (runtime)
- [x] Wine packages: `wineWow64Packages.staging` + `winetricks` (game test pending on hardware)
- [x] Flatpak: `services.flatpak.enable = true`; `scripts/install-flatpaks.sh` adds Flathub and installs all apps
- [x] Flatpak list script: Sober, mcpelauncher, RetroArch, OpenRA, Path of Building + daily apps (run after install)
- [x] ES-DE AppImage runs via `programs.appimage` (binfmt + appimage-run)
- [x] Equibop AppImage runs via `programs.appimage`
- [ ] Discord/Equibop rich presence, controller support check
- [ ] Check `gamemoderun` / `mangohud` launch options still work under Niri

## 6. AppImages & FHS apps — `modules/fhs.nix`

- [x] `programs.nix-ld.enable = true` (+ common Electron/GTK/GL/X11 libs)
- [x] `services.envfs.enable = true` (makes `/usr/bin/*` resolve via PATH)
- [x] `programs.appimage = { enable = true; binfmt = true; }`
- [x] Cisco Packet Tracer AppImage supported by appimage-run/binfmt (runtime test pending)
- [x] Shutter Encoder AppImage supported (runtime test pending)
- [x] OpenCode CLI via nixpkgs `opencode` in `modules/dev.nix`; OpenCode Dev desktop = copied `~/Applications/OpenCode-Dev.AppImage` + `~/.local/bin/{opencode-dev,opencode-desktop}` wrappers, run via `programs.appimage` binfmt
- [x] OpenCode Rune / Dev AppImage wrappers in ~/.local/bin still exist from home copy; native packages added (remove/rename wrappers to avoid shadowing)
- [ ] Superwhisper — nix-ld/envfs covers binary; still disable self-update timer + migrate systemd user unit
- [ ] DaVinci Resolve — only if still used: nixpkgs unfree FHS package or Flatpak; otherwise skip
- [ ] Affinity — only if still used: Wine/VM; otherwise skip
- [ ] Gear Lever — Flatpak still available; only manages AppImages (may be redundant)

## 7. Dev toolchain — `modules/dev.nix`, `home/*`

- [ ] Git + `gh`; configure identity and SSH keys/agent
- [x] Node: `nodejs_26` in dev.nix (satisfies room-check >=22.9; Node 22 via `nix shell nixpkgs#nodejs_22` if needed)
- [x] Python: `python3` latest + `uv` + `ruff`; Python 3.11 via uv/project devShell
- [x] OpenCV/MediaPipe plan: uv venv + nix-ld + GUI libs (MediaPipe not in nixpkgs; FHS wrapper fallback)
- [x] Rust: `rustc` + `cargo` in dev.nix
- [x] `programs.direnv.enable = true` (nix-direnv included)
- [x] LaTeX: `texliveMedium`
- [x] CLI: ripgrep, fd, jq, fzf, glow, pandoc, ffmpeg (markdown_py/schemdraw via uv)
- [x] Editors: emacs, vscode, kitty (existing configs kept from home)
- [ ] Project path fixes: replace `/usr/bin/python3` with `python3` in `_hub/bin/*`, `news-desk`, `.opencode/`, `opencode.json` (or rely on envfs)
- [ ] Python venvs per project still work with nixpkgs Python (`uv venv`)

## 8. Daily apps

- [ ] LibreWolf (native package; profile migration)
- [ ] Obsidian (Flatpak or nixpkgs)
- [ ] Spotify (Flatpak or nixpkgs unfree)
- [ ] ZapZap (Flatpak)
- [ ] Element (Flatpak)
- [ ] Parabolic (Flatpak)
- [ ] LocalSend (Flatpak)
- [ ] OBS Studio (Flatpak or nixpkgs; configure virtual cam + pipewire)
- [ ] Bambu Studio (Flatpak)
- [ ] qBittorrent, LibreOffice (nixpkgs)
- [ ] KDE apps standalone if wanted: Dolphin, Ark, Gwenview, Okular, Kdenlive, Krita
- [ ] KDE PIM / Akonadi / Kalendar — decide drop or replace
- [ ] VS Code config, Code extensions via nixpkgs or Home Manager
- [ ] Superwhisper config + shortcut works under Niri (no KDE KGlobalAccel!)

## 9. Automation & services — `modules/services.nix`, `home/`

- [x] `virtualisation.podman.enable = true` + `dockerCompat = true`, user in `docker` group
- [x] cloudflared CLI added (`modules/services.nix`); no `~/.cloudflared` config existed (room-check uses npm cloudflared) — recreate tunnel if needed
- [x] `room-check-share.service` not migrated: pointed at `/tmp/opencode/room-check-v3.3.0`; recreate from `~/Work/room-check` when needed
- [x] `zapzap-image-rename` ported to `home/automation/`
- [x] superwhisper-update timer NOT migrated
- [x] `news-desk` service+timer ported (python3 path fixed)
- [x] `career-refresh` service+timer ported
- [x] `project-research-room-check` + `project-research-airmitra` services+timers ported
- [x] `_hub` scripts kept in place; `wait-online.sh`/`once-a-day.sh` referenced by ported units
- [x] Migrated units use `${pkgs.python3}/bin/python3`; project scripts relying on `/usr/bin/python3` covered by envfs (files untouched)
- [ ] Check OpenCode permission rules for new paths (NixOS store vs home)
- [x] OpenCode via nixpkgs `opencode`; MCP servers config still to verify after home copy

## 10. Home / dotfiles — `home/`

- [x] HM user `rashocean`, home dir, stateVersion, `programs.home-manager.enable`
- [x] Packages: kitty/librewolf/luciole/xwayland-satellite/C++ toolchain in HM; dev CLI + editors in `modules/dev.nix`; fonts in `modules/desktop/`
- [x] Existing configs stay in home copy as-is (opencode, Emacs config, kitty, agents/commands); HM only owns niri/noctalia/automation
- [x] Noctalia settings declarative (`programs.noctalia.settings`); no plugins yet
- [x] Niri settings declarative (`programs.niri.settings`)
- [ ] Git identity + signing, SSH agent
- [x] `home.sessionPath` adds `~/.local/bin` (scripts carried over: glow, browse, orcus-control, zapzap-image-rename.py, superwhisper, etc.)
- [x] Wallpaper path strategy: home path string (`/home/rashocean/Pictures/Wallpapers/black-hole.jpg`)
- [x] Secrets: none in the repo/flake; home data copied outside the store

## 11. Data, validation, cutover

- [ ] Copy/migrate `~/.local/share` app data (Steam, flatpak `.var`, browsers, Noctalia)
- [ ] Migrate `~/Games`, `~/Applications`, `~/Android` (if needed), `/mstorage` contents (currently empty)
- [ ] Verify Wi-Fi, Bluetooth, audio, cam, mic, suspend, lid, brightness, external monitor
- [ ] Verify dGPU games at expected FPS; `nvidia-smi`; hybrid/offload works
- [ ] Verify OBS virtual cam, screenshots, screen share (portal), clipboard
- [ ] Verify dictation (Superwhisper), tunnel, timers, dashboard/status
- [ ] Verify Packet Tracer, Shutter Encoder, shed.py (OpenCV + MediaPipe), resume LaTeX build
- [ ] Keep Fedora entries untouched in EFI; set NixOS as default only after a clean week
- [ ] Rollback plan: previous NixOS generation + Fedora partition

## Decide / drop (leftovers found)

- [ ] Waydroid — service absent now, desktop entries are leftovers; skip unless needed
- [ ] DaVinci Resolve (46 MB leftover) — confirm if used
- [ ] Affinity (setup log only) — confirm if used
- [ ] `~/from-cachyos`, `~/from-windows` — archive or discard
- [ ] NTFS mounts `/mnt/games`, `/mnt/windows` — keep only if still needed
- [ ] KDE PIM/Akonadi — drop unless used

## Updates — monthly routine

- [x] `flake.lock` pins every input; updates only when \`scripts/monthly-update.sh\` runs (no daily auto-upgrade churn)
- [x] Binary caches in host \`nix.settings\`: nixos, niri, noctalia, nyx (plus flake nixConfig for pre-install builds)
- [x] GC monthly, keeps 30 days of generations for rollback
- [x] Flatpak updates + Steam self-updates handled outside the flake
- [ ] After first install: run \`scripts/monthly-update.sh\` once a month; expect ~download time, not long compiles
- [ ] (Expectation) NVIDIA kernel module rebuilds locally when the CachyOS kernel changes — a few minutes, run when not in a hurry
- [ ] Avoid adding uncached overlays/git-following packages without accepting a local build
