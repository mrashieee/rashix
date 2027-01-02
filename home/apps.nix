# User-facing desktop applications.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Desktop / daily apps
    kitty
    librewolf
    chromium
    # Native nixpkgs build of Equibop (Electron 45). Uses ~/.config/equibop,
    # preserving existing login/settings/Equicord plugins.
    equibop
    whitesur-cursors
    handy
    wtype
    fastfetch
    wl-mirror
    (import ./scripts/spicetify-cli-2.47.nix { inherit pkgs; })
    libreoffice
    qbittorrent
    kdePackages.okular
    kdePackages.kdenlive
    kdePackages.breeze   # KDE Qt style + color schemes (Okular/Kdenlive dark theme)
    krita
    blender
    godot
    loupe
    qimgv
    peazip
    vlc
    mpc-qt
    mpv
    celluloid
    mission-center   # GUI system monitor: CPU/GPU/RAM, disks, network, processes
    (import ./scripts/gamescope-run.nix { inherit pkgs; })
    qt6Packages.qt6ct
    # Patched: draw a dark NixBlack titlebar for X11 apps instead of white.
    (xwayland-satellite.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ../modules/patches/xwayland-satellite-dark-decorations.patch ];
    }))
    wl-clipboard
  ];
}
