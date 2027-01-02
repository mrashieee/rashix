# Default applications: LibreWolf for web, Nautilus for folders,
# Loupe for images, VLC for video, Okular for PDFs (Emacs for text/plain).
{ ... }:
{
  xdg.mime.defaultApplications = {
    "x-scheme-handler/http" = [ "librewolf.desktop" ];
    "x-scheme-handler/https" = [ "librewolf.desktop" ];
    "text/html" = [ "librewolf.desktop" ];
    "inode/directory" = [ "org.gnome.Nautilus.desktop" ];

    # Documents: Okular (KDE document viewer; dark via desktop-entry override).
    "application/pdf" = [ "org.kde.okular.desktop" ];
    "application/x-gzpdf" = [ "org.kde.okular.desktop" ];
    "application/x-bzpdf" = [ "org.kde.okular.desktop" ];

    # Images: GNOME Loupe (GTK4, follows Noctalia's GTK theme); qimgv is the fast Qt alternative.
    "image/png" = [ "org.gnome.Loupe.desktop" ];
    "image/jpeg" = [ "org.gnome.Loupe.desktop" ];
    "image/gif" = [ "org.gnome.Loupe.desktop" ];
    "image/webp" = [ "org.gnome.Loupe.desktop" ];
    "image/avif" = [ "org.gnome.Loupe.desktop" ];
    "image/heif" = [ "org.gnome.Loupe.desktop" ];
    "image/heic" = [ "org.gnome.Loupe.desktop" ];
    "image/tiff" = [ "org.gnome.Loupe.desktop" ];
    "image/bmp" = [ "org.gnome.Loupe.desktop" ];
    "image/svg+xml" = [ "org.gnome.Loupe.desktop" ];
    "image/jxl" = [ "org.gnome.Loupe.desktop" ];
    "image/x-icon" = [ "org.gnome.Loupe.desktop" ];

    # Video: VLC is the default (widest format/subtitle support); MPC-QT and
    # Celluloid (GTK4 mpv frontend) are installed as alternatives.
    "video/mp4" = [ "vlc.desktop" ];
    "video/x-matroska" = [ "vlc.desktop" ];
    "video/webm" = [ "vlc.desktop" ];
    "video/quicktime" = [ "vlc.desktop" ];
    "video/x-msvideo" = [ "vlc.desktop" ];
    "video/avi" = [ "vlc.desktop" ];
    "video/mpeg" = [ "vlc.desktop" ];
    "video/mp2t" = [ "vlc.desktop" ];
    "video/ogg" = [ "vlc.desktop" ];
    "video/3gpp" = [ "vlc.desktop" ];
    "video/x-m4v" = [ "vlc.desktop" ];
    "video/x-flv" = [ "vlc.desktop" ];
    "video/x-ms-wmv" = [ "vlc.desktop" ];
  };
}
