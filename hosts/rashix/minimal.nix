# Minimal NixOS used for a fast first install straight from Fedora.
# After first boot: sudo nixos-rebuild switch --flake ~/Projects/rashix#rashix
{ pkgs, ... }:
{
  imports = [
    ./hardware.nix
    ./base.nix
    ./bootloader.nix
    ./filesystems.nix
  ];

  networking.networkmanager.enable = true;
  console.keyMap = "us";

  environment.systemPackages = with pkgs; [ vim nano git curl rsync ];
}
