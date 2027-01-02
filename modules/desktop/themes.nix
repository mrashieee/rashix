# GTK theme, icon themes and GSettings schemas used by desktop apps.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    adw-gtk3
    adwaita-icon-theme
    papirus-icon-theme
    papirus-folders
    gsettings-desktop-schemas
  ];
}
