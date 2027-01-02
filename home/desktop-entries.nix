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
  # KDE apps (Okular, Kdenlive) override the qt6ct palette with a light
  # KColorScheme palette in this session. Launch them through the
  # xdg-desktop-portal platform theme instead, which follows the dark
  # GTK theme (adw-gtk3-dark / prefer-dark) like other Qt apps.
  xdg.dataFile."applications/org.kde.okular.desktop".source =
    pkgs.runCommand "org.kde.okular.desktop" {
      desktopFile = "${pkgs.kdePackages.okular}/share/applications/org.kde.okular.desktop";
    } ''
      cp "$desktopFile" "$out"
      sed -i \
        -e 's|^Exec=okular|Exec=env QT_QPA_PLATFORMTHEME=xdgdesktopportal okular|' \
        "$out"
    '';
  # PDFs are usually opened through Okular's pdf-specific entry, so it
  # needs the same platform-theme override as the main Okular entry.
  xdg.dataFile."applications/okularApplication_pdf.desktop".source =
    pkgs.runCommand "okularApplication_pdf.desktop" {
      desktopFile = "${pkgs.kdePackages.okular}/share/applications/okularApplication_pdf.desktop";
    } ''
      cp "$desktopFile" "$out"
      sed -i \
        -e 's|^Exec=okular|Exec=env QT_QPA_PLATFORMTHEME=xdgdesktopportal okular|' \
        "$out"
    '';
  xdg.dataFile."applications/org.kde.kdenlive.desktop".source =
    pkgs.runCommand "org.kde.kdenlive.desktop" {
      desktopFile = "${pkgs.kdePackages.kdenlive}/share/applications/org.kde.kdenlive.desktop";
    } ''
      cp "$desktopFile" "$out"
      sed -i \
        -e 's|^Exec=kdenlive|Exec=env QT_QPA_PLATFORMTHEME=xdgdesktopportal kdenlive|' \
        "$out"
    '';

  xdg.dataFile."applications/vlc.desktop".source =
    pkgs.runCommand "vlc.desktop" { } ''
      cp ${pkgs.vlc}/share/applications/vlc.desktop "$out"
      sed -i \
        -e 's|^Exec=${pkgs.vlc}/bin/vlc|Exec=env QT_QPA_PLATFORMTHEME=gtk3 ${pkgs.vlc}/bin/vlc|' \
        "$out"
    '';
}
