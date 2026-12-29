# ZapZap incoming duplicate image renumberer ((1), (2), ...).
{ ... }:
{
  systemd.user.services.zapzap-image-rename = {
    Unit = {
      Description = "ZapZap incoming duplicate image renumberer ((1), (2), ...)";
      After = "default.target";
    };
    Service = {
      Type = "simple";
      ExecStart = "%h/.local/bin/zapzap-image-rename.py";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "default.target" ];
  };
}
