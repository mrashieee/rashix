# User-facing desktop applications.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Desktop / daily apps
    kitty
    librewolf
    chromium
    whitesur-cursors
    handy
    wtype
    fastfetch
    spicetify-cli
    libreoffice
    qbittorrent
    kdePackages.okular
    kdePackages.kdenlive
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
