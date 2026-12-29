# User services and timers (ported from Fedora ~/.config/systemd/user units).
# All scripts stay in ~/Work; /usr/bin/python3 is replaced by ${pkgs.python3}/bin/python3.
{ ... }:
{
  imports = [
    ./career-refresh.nix
    ./news-desk.nix
    ./project-research.nix
    ./zapzap-image-rename.nix
    ./room-check-share.nix
  ];
}
