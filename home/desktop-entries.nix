{ config, pkgs, ... }:
{
  # Desktop entry for the live chat overlay project in ~/Work.
  xdg.dataFile."applications/dev.rashix.LiveChatStudio.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Live Chat Studio
    Comment=Manage live chat and event alert overlays
    Exec=${config.home.homeDirectory}/Work/live-chat-overlay/bin/live-chat-studio
    Icon=internet-chat
    Terminal=false
    Categories=Utility;Network;
    StartupNotify=true
  '';

  # VLC 3 uses Qt5, while the session sets QT_QPA_PLATFORMTHEME=qt6ct for Qt6
  # apps. Launch VLC through Qt's GTK3 platform theme so it follows Noctalia's
  # dark adw-gtk3 theme instead of falling back to a light Qt palette.
  xdg.dataFile."applications/vlc.desktop".source =
    pkgs.runCommand "vlc.desktop" { } ''
      cp ${pkgs.vlc}/share/applications/vlc.desktop "$out"
      sed -i \
        -e 's|^Exec=${pkgs.vlc}/bin/vlc|Exec=env QT_QPA_PLATFORMTHEME=gtk3 ${pkgs.vlc}/bin/vlc|' \
        "$out"
    '';
}
