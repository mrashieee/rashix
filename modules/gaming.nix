# Gaming support: Steam + Proton, controllers, GameMode and CLI helpers.
{ pkgs, ... }:
{
  # --- Steam + Proton (handles FHS, 32-bit, Vulkan/Proton runtime itself) ---
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
  };

  # Controller udev rules (Steam Controller, DualSense, Xbox, etc.)
  hardware.steam-hardware.enable = true;

  # --- GameMode ---
  programs.gamemode.enable = true;

  # --- Gaming CLI tools ---
  # mangohud/gamescope packaged directly (no programs.mangohud module in current nixpkgs)
  environment.systemPackages = with pkgs; [
    gamescope
    gamemode
    mangohud
    wineWow64Packages.staging
    winetricks
  ];

  # Notes:
  # - Steam library can live on /mnt/data (see hosts/rashix/storage.nix).
  # - Proton 10/11/Experimental are re-downloaded by Steam on first launch.
  # - Wine games in ~/Games (NFS MW, Stardew, Dead Cells, Apotris) run with the
  #   wineWow64Packages.staging `wine` binary.
}
