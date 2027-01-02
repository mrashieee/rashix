{ pkgs, lib, ... }:
{
  # Apply the cursor theme/size to GTK apps and XWayland (niri sets it for the compositor).
  home.pointerCursor = {
    enable = true;
    name = "WhiteSur-cursors";
    package = pkgs.whitesur-cursors;
    size = 16;
    gtk.enable = true;
  };

  # GTK apps (Nautilus, Noctalia, etc.) follow Noctalia's palette via its gtk3/gtk4 templates;
  # base GTK theme + monochrome Papirus folders here.
  gtk = {
    enable = true;
    theme = { name = "adw-gtk3-dark"; package = pkgs.adw-gtk3; };
    iconTheme = { name = "Papirus-Dark"; package = pkgs.papirus-icon-theme; };
    colorScheme = "dark";
    # gtk4.theme stays null (default) so Noctalia's gtk4 template owns gtk-4.0 CSS.
  };

  # Copy Papirus-Dark into the user's icon dir (writable) and switch folders to grey (monochrome).
  home.activation.papirusMonoFolders = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    themeDir="$HOME/.local/share/icons/Papirus-Dark"
    if [ ! -d "$themeDir" ] || [ ! -d "$HOME/.local/share/icons/Papirus" ]; then
      mkdir -p "$HOME/.local/share/icons"
      cp -r "${pkgs.papirus-icon-theme}/share/icons/Papirus" "$HOME/.local/share/icons/Papirus"
      cp -r "${pkgs.papirus-icon-theme}/share/icons/Papirus-Dark" "$themeDir"
      chmod -R u+w "$HOME/.local/share/icons/Papirus" "$themeDir"
    fi
    if [ ! -e "$themeDir/.rashix-mono" ]; then
      ${pkgs.papirus-folders}/bin/papirus-folders -t Papirus-Dark -C grey -o || true
      rm -f "$themeDir/icon-theme.cache"
      touch "$themeDir/.rashix-mono"
    fi
  '';
}
