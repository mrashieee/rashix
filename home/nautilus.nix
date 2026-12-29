{ pkgs, lib, ... }:
let
  nautilusBookmarks = import ./scripts/nautilus-bookmarks.nix { inherit pkgs; };
in
{
  home.packages = [ nautilusBookmarks ];

  # Seed/refresh the Nautilus sidebar on each activation.
  home.activation.nautilusBookmarks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${nautilusBookmarks}/bin/nautilus-bookmarks
  '';

  # Keep the drive free-space labels in the sidebar current.
  systemd.user.services.nautilus-bookmarks = {
    Unit.Description = "Refresh Nautilus sidebar bookmarks and drive free-space labels";
    Service = {
      Type = "oneshot";
      ExecStart = "${nautilusBookmarks}/bin/nautilus-bookmarks";
    };
  };

  systemd.user.timers.nautilus-bookmarks = {
    Unit.Description = "Refresh Nautilus sidebar bookmarks every 5 minutes";
    Timer = {
      OnCalendar = "*:0/5";
      AccuracySec = "30s";
      Unit = "nautilus-bookmarks.service";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
