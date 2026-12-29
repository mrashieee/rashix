# Desktop stack for rashix: Niri compositor, Noctalia greeter login,
# portals, fonts, themes, file manager, OBS and default applications.
{ ... }:
{
  imports = [
    ./niri.nix
    ./login.nix
    ./portals.nix
    ./fonts.nix
    ./themes.nix
    ./file-manager.nix
    ./obs-studio.nix
    ./default-apps.nix
  ];
}
