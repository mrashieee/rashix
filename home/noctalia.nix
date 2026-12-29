# Noctalia shell: package patch, theme/palette, bar layout and session settings.
{ pkgs, inputs, lib, ... }:
{
  imports = [ inputs.noctalia.homeModules.default ./noctalia-plugins.nix ];

  programs.noctalia = {
    enable = true;
    # Patch Monitor tab: keyboard backlight brightness/colour controls + "Laptop Display" label.
    package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ./patches/noctalia-monitor-keyboard.patch ];
    });
    # Plugin bar widgets shell out to `niri msg`; make sure niri is on Noctalia's PATH.
    # asusctl is used by the Monitor tab's keyboard colour button.
    extraPackages = [ pkgs.niri pkgs.asusctl ];
    # Started via niri spawn-at-startup (matches the Noctalia Niri guide).
    # To switch to the systemd user service instead: systemd.enable = true and
    # remove noctalia from home/niri/default.nix spawn-at-startup.
    customPalettes.NixBlack = import ./noctalia-palette.nix;

    settings = {
      # Local Noctalia plugins: regular workspace pills with hidden named
      # workspaces, and focused-app screenshot block indicator.
      plugins.enabled = [ "rashix/workspaces" "rashix/privacy" ];

      shell = {
        settings_show_advanced = true;
        # Built-in dark, Noctalia-themed polkit dialog (replaces niri-flake's light KDE agent)
        polkit_agent = true;

        # Alt+Tab lists only windows on the current workspace (so hidden private
        # chat/OBS workspaces don't leak into the switcher).
        window_switcher.current_workspace_only = true;

        # Clipboard privacy defaults: encrypted, session-limited history with no
        # automatic paste injection (avoids re-pasting in WebEngine apps such as
        # ZapZap) and no retention after the source app closes.
        clipboard_enabled = true;
        clipboard_keep_from_closed_apps = false;
        clipboard_auto_paste = "off";
        clipboard_confirm_clear_history = true;
        clipboard_history_max_entries = 10;

        # Keep Noctalia Greeter's theme/wallpaper in sync with the desktop.
        greeter_sync.auto_sync = true;

        # Session/power menu (opened by the power key or Control Center):
        # a neat 3-column grid with all useful actions and shortcuts 1-6.
        session = {
          grid = true;
          grid_columns = 3;
          show_shortcuts = true;
          actions = [
            { action = "lock"; shortcut = "1"; }
            { action = "logout"; shortcut = "2"; variant = "primary"; }
            { action = "suspend"; shortcut = "3"; }
            { action = "lock_and_suspend"; shortcut = "4"; }
            { action = "reboot"; shortcut = "5"; }
            { action = "shutdown"; shortcut = "6"; variant = "destructive"; countdown_seconds = 3; }
          ];
        };
      };

      # Dark theme with custom Nix Black palette (warm neutral/grayscale, no blue).
      theme = {
        mode = "dark";
        source = "custom";
        custom_palette = "NixBlack";

        templates = {
          enable_builtin_templates = true;
          builtin_ids = [ "gtk3" "gtk4" "kitty" "qt" "emacs" ];

          # Custom template: palette colors -> ~/.config/niri/noctalia.kdl for Niri border/focus-ring
          user."niri-rashix" = {
            input_path = "${./niri-colors.kdl.template}";
            output_path = "~/.config/niri/noctalia.kdl";
          };

          # Custom template: palette colors -> fastfetch config
          user."fastfetch-rashix" = {
            input_path = "${./fastfetch-config.jsonc.template}";
            output_path = "~/.config/fastfetch/config.jsonc";
          };
        };
      };

      wallpaper = {
        enabled = true;
        fill_mode = "crop";
        default.path = "/home/rashocean/Pictures/Wallpapers/nix-black.jpg";
      };

      # Top bar only, no dock (chosen). "folders" = Luciole file manager button.
      bar.main = {
        position = "top";
        start = [ "launcher" "emoji" "folders" "wallpaper" "workspaces" "privacy" ];
      };

      widget.folders = {
        type = "custom_button";
        glyph = "folder";
        tooltip = "Files";
        actions.left = "exec ${pkgs.nautilus}/bin/nautilus";
      };
      # Opens Noctalia's themed emoji picker in the launcher (/emo).
      widget.emoji = {
        type = "custom_button";
        glyph = "mood-smile";
        tooltip = "Emoji picker";
        actions.left = "panel-toggle launcher /emo";
      };
      # Keep the existing "workspaces" bar slot, but render it with the local
      # plugin so the hidden private workspaces never get a pill.
      widget.workspaces = {
        type = "rashix/workspaces:workspaces";
        hidden = "chat, obs";
      };
      # Focused-app screenshot/screen-share block indicator (click to toggle).
      widget.privacy = {
        type = "rashix/privacy:privacy";
      };
      dock.enabled = false;

      # Stationary wallpaper: no separate blurred overview backdrop.
      backdrop.enabled = false;
    };
  };
}
