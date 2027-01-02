# Login screen (Noctalia Greeter via greetd) and logind power-key policy.
{ pkgs, ... }:
{
  services.displayManager.noctalia-greeter = {
    enable = true;
    # Allow rashocean to sync the desktop appearance to the greeter without a
    # polkit password prompt (constrained appearance-only action).
    passwordlessSyncUsers = [ "rashocean" ];
    # Match desktop cursor theme on the login screen.
    cursorTheme = {
      name = "WhiteSur-cursors";
      package = pkgs.whitesur-cursors;
    };
    settings = {
      # Keep the login screen clean: no Noctalia branding logo.
      appearance.hide_logo = true;
      keyboard.layout = "us";
      # Fix greeter UI sizing: 1:1 at the panel's native mode (1920x1080@144).
      output = {
        scale = 1.0;
        width = 1920;
        height = 1080;
        refresh_rate = 144;
      };
    };
  };

  # Power key opens Noctalia's session panel from niri's XF86PowerOff bind;
  # ignore it in logind so it doesn't suspend/act in parallel.
  services.logind.settings.Login.HandlePowerKey = "ignore";
}
