# Room Check dev server with public tunnel (from ~/Work/room-check).
# NOTE: intentionally not migrated in the old Fedora setup because it pointed at
# /tmp/opencode/room-check-v3.3.0 (ephemeral). Recreate from ~/Work/room-check.
{ pkgs, ... }:
{
  systemd.user.services.room-check-share = {
    Unit = {
      Description = "Room Check dev server with public tunnel";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };
    Service = {
      Type = "simple";
      WorkingDirectory = "%h/Work/room-check";
      Environment = [
        "PORT=3000"
        "PATH=${pkgs.nodejs_26}/bin:${pkgs.cloudflared}/bin:${pkgs.openssh}/bin:/run/current-system/sw/bin"
      ];
      ExecStart = "${pkgs.nodejs_26}/bin/node --env-file-if-exists=.env scripts/share.mjs";
      Restart = "always";
      RestartSec = 4;
      KillMode = "mixed";
      TimeoutStopSec = 10;
    };
    # On-demand only: do not auto-start at login.
  };
}
