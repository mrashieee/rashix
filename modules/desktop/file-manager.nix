# File manager + icons/thumbnails.
# Nautilus (GNOME Files): GTK4/libadwaita, follows Noctalia's GTK colors,
# has icons + thumbnails (images built-in, videos via ffmpegthumbnailer, PDFs via evince).
{ config, pkgs, ... }:
{
  programs.dconf.enable = true;
  services.gvfs.enable = true;

  # Make sure the gvfs GIO module is in the systemd user manager environment too,
  # so Nautilus' Trash view (trash:///) works for user services/session apps.
  systemd.globalEnvironment.GIO_EXTRA_MODULES =
    config.environment.sessionVariables.GIO_EXTRA_MODULES;

  environment.systemPackages = with pkgs; [
    nautilus
    gvfs
    ffmpegthumbnailer
    evince
  ];
}
