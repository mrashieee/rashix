# Compositor: Niri from nixpkgs, with the overview privacy blockout patch.
{ pkgs, ... }:
{
  programs.niri.enable = true;

  # Use nixpkgs' niri (26.04) built against this system's glibc/Mesa.
  # niri-flake's niri-unstable binary is linked against an older nixpkgs (glibc 2.42 +
  # its own Mesa), which breaks Mesa loading on this glibc 2.44 system (Niri fails
  # to add the primary GPU => no outputs/black screen).
  # Patched so block-out-from also blocks private windows in the overview.
  programs.niri.package = pkgs.niri.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ../patches/niri-overview-blockout.patch ];
  });

  # niri-flake's module is still imported for config.lib.niri.actions, but its
  # polkit agent is KDE's Breeze QML dialog (light theme on Wayland).
  # Noctalia's own polkit agent follows its dark wallpaper palette instead.
  systemd.user.services.niri-flake-polkit.enable = false;
}
