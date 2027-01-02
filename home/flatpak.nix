{ config, inputs, lib, pkgs, ... }:
let
  spicetifyFlatpakApply = import ./scripts/spicetify-flatpak-apply.nix {
    inherit pkgs;
    spicetify-cli = import ./scripts/spicetify-cli-2.47.nix { inherit pkgs; };
  };
in
{
  # Declarative user Flatpaks (nix-flatpak home-manager module).
  imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];

  home.packages = [ spicetifyFlatpakApply ];

  services.flatpak = {
    enable = true;
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
    ];
    packages = [
      "com.bambulab.BambuStudio"
      "com.spotify.Client"
      "im.riot.Riot"
      "md.obsidian.Obsidian"
      "org.localsend.localsend_app"
      "org.nickvision.tubeconverter"
      "org.vinegarhq.Sober"
      "io.mrarm.mcpelauncher"
      "org.libretro.RetroArch"
      "net.openra.OpenRA"
      "community.pathofbuilding.PathOfBuilding"
      "com.rtosta.zapzap"
    ];
    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };

    # Spotify's native Wayland CEF titlebar is an ugly blue legacy fallback.
    # Force it onto XWayland, where xwayland-satellite draws the dark
    # NixBlack-style titlebar; keep the GTK theme for Spotify's dialogs.
    overrides.settings."com.spotify.Client" = {
      Context.sockets = [ "!wayland" "x11" ];
      Environment.GTK_THEME = "adw-gtk3-dark";
    };
  };

  # Point Spicetify at the user Flatpak Spotify install (not Fedora's system path)
  # and re-apply the patch after the Flatpak activation step has finished.
  home.activation.spicetifyFlatpak = lib.hm.dag.entryAfter [ "writeBoundary" "flatpak-managed-install" ] ''
    cfg="$HOME/.config/spicetify/config-xpui.ini"
    if [ -f "$cfg" ]; then
      sed -i -E \
        's|^spotify_path[[:space:]]*=.*|spotify_path = /home/rashocean/.local/share/flatpak/app/com.spotify.Client/current/active/files/extra/share/spotify|; s|^prefs_path[[:space:]]*=.*|prefs_path = /home/rashocean/.var/app/com.spotify.Client/config/spotify/prefs|' \
        "$cfg"
    fi
    "${spicetifyFlatpakApply}/bin/spicetify-flatpak-apply" || true
  '';

  # nix-flatpak runs these on login/activation and on the weekly update timer.
  # Ignore failures here so a Spicetify problem never restarts/loops the
  # Flatpak installer; the next trigger retries once the marker is missing.
  systemd.user.services.flatpak-managed-install.Service.ExecStartPost = [
    "-${spicetifyFlatpakApply}/bin/spicetify-flatpak-apply"
  ];
  systemd.user.services.flatpak-managed-install-timer.Service.ExecStartPost = [
    "-${spicetifyFlatpakApply}/bin/spicetify-flatpak-apply"
  ];

  # Also catch `flatpak update` run by hand or by scripts/monthly-update.sh:
  # updating Spotify swaps the `active` symlink inside x86_64/stable.
  systemd.user.services.spicetify-flatpak = {
    Unit = {
      Description = "Apply Spicetify to the current Flatpak Spotify deployment";
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${spicetifyFlatpakApply}/bin/spicetify-flatpak-apply";
    };
  };

  systemd.user.paths.spicetify-flatpak = {
    Unit = {
      Description = "Re-apply Spicetify when the Spotify Flatpak deployment changes";
    };
    Path = {
      PathChanged = "%h/.local/share/flatpak/app/com.spotify.Client/x86_64/stable";
      Unit = "spicetify-flatpak.service";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
