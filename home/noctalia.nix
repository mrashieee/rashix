# Noctalia shell: package patch, theme/palette, bar layout and session settings.
{ pkgs, inputs, lib, ... }:
{
  imports = [ inputs.noctalia.homeModules.default ./noctalia-plugins.nix ];

  programs.noctalia = {
    enable = true;
    # Patches: Monitor tab keyboard backlight controls, and a stronger
    # primary/secondary font-size split for the stacked clock + date widget.
    package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [
        ./patches/noctalia-monitor-keyboard.patch
        ./patches/noctalia-clock-font-scale.patch
      ];
    });
    # Plugin bar widgets shell out to `niri msg`; make sure niri is on Noctalia's PATH.
    # asusctl is used by the Monitor tab's keyboard colour button.
    extraPackages = [ pkgs.niri pkgs.asusctl pkgs.wl-mirror pkgs.python3 ];
    # Started via niri spawn-at-startup (matches the Noctalia Niri guide).
    # To switch to the systemd user service instead: systemd.enable = true and
    # remove noctalia from home/niri/default.nix spawn-at-startup.
    customPalettes = {
      NixBlack = import ./noctalia-palette.nix;
      Ocean = import ./noctalia-palette-ocean.nix;
      Noir = import ./noctalia-palette-noir.nix;
      "Tokyo Night" = import ./noctalia-palette-tokyo-night.nix;
      Shore = import ./noctalia-palette-shore.nix;
      Studio = import ./noctalia-palette-studio.nix;
      Candy = import ./noctalia-palette-candy.nix;
    };

    settings = {
      # Local Noctalia plugins: regular workspace pills with hidden named
      # workspaces, focused-app screenshot block indicator, and Niri display
      # output controls (resolution, refresh, scale, rotation, position).
      plugins.enabled = [ "rashix/workspaces" "rashix/privacy" "raycursive/niri-displays" "goldesquemoon/screen-mirror" ];

      # Declarative defaults for the Niri displays plugin.
      plugin_settings."raycursive/niri-displays" = {
        refresh_interval = 30;
        scale_presets = [ ];
      };

      # Mirror the laptop display onto the connected TV/HDMI output.
      plugin_settings."goldesquemoon/screen-mirror" = {
        enabled_on_start = true;
        source_output = "eDP-1";
        scaling = "fit";
        show_osd = true;
      };

      # Control Center tiles: the Displays tile opens the niri-displays panel
      # (resolution, refresh rate, scale, rotation, position, on/off).
      control_center = {
        shortcuts = [
          { type = "wifi"; }
          { type = "bluetooth"; }
          { type = "nightlight"; }
          { type = "notification"; }
          { type = "power_profile"; }
          { type = "raycursive/niri-displays:open"; }
          { type = "goldesquemoon/screen-mirror:mirror"; }
        ];
      };

      shell = {
        # Noctalia default rounded shell corners (launcher, panels, popups, OSD).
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
          # kcolorscheme: KDE apps (Okular, Kdenlive) ignore qt6ct and read
          # the KColorScheme palette instead; generates noctalia.colors and
          # sets ColorScheme=noctalia in kdeglobals.
          builtin_ids = [ "gtk3" "gtk4" "kitty" "qt" "emacs" "kcolorscheme" ];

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
        directory = "/home/rashocean/Pictures/Wallpapers";
        default.path = "/home/rashocean/Pictures/Wallpapers/nix-black.jpg";
      };

      # Top bar only, no dock (chosen). "folders" = Luciole file manager button.
      bar.main = {
        position = "top";
        # Noctalia default floating rounded bar with shadows.
        start = [ "launcher" "emoji" "folders" "wallpaper" "workspaces" "privacy" ];
        center = [ "clock" ];
      };

      # Center clock: time with today's date (dd/mm/yy) underneath.
      widget.clock = {
        format = "{:%H:%M}\n{:%d/%m/%y}";
        tooltip_format = "{:%A, %d %B %Y}";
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
