{ config, pkgs, ... }:
{
  # Managed app configs: kitty palette follows Noctalia's kitty template;
  # qt6ct points at Noctalia's generated Qt color scheme.
  xdg.configFile = {
    "kitty/kitty.conf".source = ./kitty.conf;
    "qt6ct/qt6ct.conf".source = ./qt6ct.conf;
    "MangoHud/MangoHud.conf".source = ./mangohud.conf;
    # Keep Noctalia's generated colors/noctalia CSS imports; square CSD corners.
    "gtk-3.0/gtk.css".source = ./gtk-3.css;
    "gtk-4.0/gtk.css".source = ./gtk-4.css;
  };

  # Auto-run fastfetch in every new interactive kitty shell.
  # The bashrc only sources .sh files so .hm-bak backups cannot run it twice.
  home.file.".bashrc".source = ./bashrc;
  home.file.".bashrc.d/kitty.sh".source = ./bashrc-kitty.sh;
}
