# Daily career audit, profile refresh, and resume candidate.
{ ... }:
{
  systemd.user.services.career-refresh = {
    Unit = {
      Description = "Daily career audit, profile refresh, and resume candidate";
      Documentation = "file://%h/Work/_hub/README.md";
    };
    Service = {
      Type = "oneshot";
      ExecStartPre = "%h/Work/_hub/bin/wait-online.sh 300";
      ExecStart = "%h/Work/_hub/bin/once-a-day.sh career-refresh %h/Work/_hub/bin/daily-career.sh";
      TimeoutStartSec = "45min";
      Nice = 10;
      Environment = [ "CAREER_AUTO_PUSH=1" "CAREER_SKIP_AGENT=0" ];
    };
  };

  systemd.user.timers.career-refresh = {
    Unit.Description = "Run the daily career refresh when the laptop starts";
    Timer = {
      OnActiveSec = "2min";
      AccuracySec = "1min";
      RandomizedDelaySec = "30s";
      Unit = "career-refresh.service";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
