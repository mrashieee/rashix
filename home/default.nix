# Home Manager user configuration for rashocean.
{ ... }:
{
  imports = [
    ./niri
    ./noctalia.nix
    ./automation
    ./flatpak.nix
    ./nautilus.nix
    ./apps.nix
    ./creative.nix
    ./wayland-dev.nix
    ./dotfiles.nix
    ./desktop-entries.nix
    ./theme.nix
    ./handy.nix
    ./steam-adwaita.nix
  ];

  home.username = "rashocean";
  home.homeDirectory = "/home/rashocean";
  home.stateVersion = "26.11";

  xdg.enable = true;

  # Keep user scripts in ~/.local/bin on PATH (glow, cloudflared, orcus-control, etc.)
  home.sessionPath = [ "$HOME/.local/bin" ];

  programs.home-manager.enable = true;
}
