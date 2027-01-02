# Adwaita-for-Steam skin for the native Steam client.
# Steam updates rewrite steamui/index.html, so re-apply on activation and when
# Steam changes its UI index (path unit).
{ pkgs, lib, ... }:
let
  steamAdwaita = pkgs.callPackage ../pkgs/adwaita-for-steam.nix { };
in
{
  home.packages = [ steamAdwaita ];

  home.activation.steamAdwaita = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    "${steamAdwaita}/bin/steam-adwaita-theme" || true
  '';

  systemd.user.services.steam-adwaita = {
    Unit = {
      Description = "Apply Adwaita-for-Steam skin to Steam";
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${steamAdwaita}/bin/steam-adwaita-theme";
    };
    Install.WantedBy = [ "default.target" ];
  };

  systemd.user.paths.steam-adwaita = {
    Unit = {
      Description = "Re-apply Adwaita-for-Steam when Steam updates its UI";
    };
    Path = {
      PathChanged = "%h/.local/share/Steam/steamui/index.html";
      Unit = "steam-adwaita.service";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
