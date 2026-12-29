# Shared host identity and login account (used by both the full and minimal systems).
{ ... }:
{
  networking.hostName = "rashix";
  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_US.UTF-8";

  # NVIDIA drivers and some apps (e.g. Spotify/Steam extras) are unfree.
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "rashocean" ];
  };

  # Match Fedora's uid/gid (1000:1000) so the copied home keeps ownership.
  users.groups.rashocean.gid = 1000;
  users.users.rashocean = {
    isNormalUser = true;
    uid = 1000;
    group = "rashocean";
    extraGroups = [ "wheel" "networkmanager" "video" "audio" "input" "uinput" "docker" ];
  };

  system.stateVersion = "26.11";
}
