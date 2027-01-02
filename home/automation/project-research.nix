# Daily project research runs for room-check and airmitra (two instances, no template unit).
{ ... }:
{
  systemd.user.services.project-research-room-check = {
    Unit = {
      Description = "Daily research run for room-check";
      Documentation = "file://%h/Work/_hub/README.md";
    };
    Service = {
      Type = "oneshot";
      ExecStartPre = "%h/Work/_hub/bin/wait-online.sh 300";
      ExecStart = "%h/Work/_hub/bin/once-a-day.sh research-room-check %h/Work/_hub/bin/daily-research.sh room-check";
      TimeoutStartSec = "30min";
      Nice = 10;
    };
  };

  systemd.user.services.project-research-airmitra = {
    Unit = {
      Description = "Daily research run for airmitra";
      Documentation = "file://%h/Work/_hub/README.md";
    };
    Service = {
      Type = "oneshot";
      ExecStartPre = "%h/Work/_hub/bin/wait-online.sh 300";
      ExecStart = "%h/Work/_hub/bin/once-a-day.sh research-airmitra %h/Work/_hub/bin/daily-research.sh airmitra";
      TimeoutStartSec = "30min";
      Nice = 10;
    };
  };

  systemd.user.timers.project-research-room-check = {
    Unit.Description = "Run the daily room-check researcher at 09:10 or catch up after boot";
    Timer = {
      OnCalendar = "*-*-* 09:10:00";
      Persistent = true;
      AccuracySec = "1min";
      RandomizedDelaySec = "30s";
      Unit = "project-research-room-check.service";
    };
    Install.WantedBy = [ "timers.target" ];
  };

  systemd.user.timers.project-research-airmitra = {
    Unit.Description = "Run the daily airmitra researcher at 09:15 or catch up after boot";
    Timer = {
      OnCalendar = "*-*-* 09:15:00";
      Persistent = true;
      AccuracySec = "1min";
      RandomizedDelaySec = "30s";
      Unit = "project-research-airmitra.service";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
