# Full rashix system: compose the host modules and the shared feature modules.
{ lib, ... }:
{
  imports = [
    # Host-specific pieces
    ./hardware.nix
    ./base.nix
    ./bootloader.nix
    ./kernel.nix
    ./storage.nix
    ./nix.nix

    # Shared feature modules
    ../../modules/hardware
    ../../modules/desktop
    ../../modules/gaming.nix
    ../../modules/eac.nix
    ../../modules/fhs.nix
    ../../modules/dev.nix
    ../../modules/services.nix
  ];

  # First-time nix-flatpak installs run inside Home Manager activation and can take
  # well over the default 5m timeout (they did: ~12m for the initial app set).
  systemd.services.home-manager-rashocean.serviceConfig.TimeoutStartSec = lib.mkForce "30min";
}
