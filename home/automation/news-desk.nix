# Daily news desk digest.
{ pkgs, ... }:
{
  systemd.user.services.news-desk = {
    Unit = {
      Description = "Daily news desk digest";
      Documentation = "file://%h/Work/news-desk/README.md";
    };
    Service = {
      Type = "oneshot";
      WorkingDirectory = "%h/Work/news-desk";
      ExecStartPre = "%h/Work/_hub/bin/wait-online.sh 300";
      ExecStart = "%h/Work/_hub/bin/once-a-day.sh news-desk ${pkgs.python3}/bin/python3 %h/Work/news-desk/fetch.py";
      StandardOutput = "append:%h/.local/state/news-desk.log";
      StandardError = "append:%h/.local/state/news-desk.log";
      TimeoutStartSec = "15min";
    };
  };

  systemd.user.timers.news-desk = {
    Unit.Description = "Run the daily news desk at 09:05 or catch up after boot";
    Timer = {
      OnCalendar = "*-*-* 09:05:00";
      Persistent = true;
      AccuracySec = "1min";
      RandomizedDelaySec = "30s";
      Unit = "news-desk.service";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
