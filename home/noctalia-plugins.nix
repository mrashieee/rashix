# Install the local Noctalia plugins. Noctalia discovers
# ~/.local/share/noctalia/plugins/ as its implicit read-only "local" source.
{ ... }:
{
  xdg.dataFile = {
    "noctalia/plugins/workspaces/plugin.toml".source = ./noctalia-plugins/workspaces/plugin.toml;
    "noctalia/plugins/workspaces/widget.luau".source = ./noctalia-plugins/workspaces/widget.luau;
    "noctalia/plugins/workspaces/translations/en.json".source = ./noctalia-plugins/workspaces/translations/en.json;
    "noctalia/plugins/privacy/plugin.toml".source = ./noctalia-plugins/privacy/plugin.toml;
    "noctalia/plugins/privacy/widget.luau".source = ./noctalia-plugins/privacy/widget.luau;
    # Upstream community plugin (MIT): raycursive/niri-displays 0.6.1
    # https://github.com/noctalia-dev/community-plugins/tree/main/niri-displays
    "noctalia/plugins/niri-displays/plugin.toml".source = ./noctalia-plugins/niri-displays/plugin.toml;
    "noctalia/plugins/niri-displays/bar.luau".source = ./noctalia-plugins/niri-displays/bar.luau;
    "noctalia/plugins/niri-displays/panel.luau".source = ./noctalia-plugins/niri-displays/panel.luau;
    "noctalia/plugins/niri-displays/service.luau".source = ./noctalia-plugins/niri-displays/service.luau;
    "noctalia/plugins/niri-displays/shortcut.luau".source = ./noctalia-plugins/niri-displays/shortcut.luau;
    "noctalia/plugins/niri-displays/translations/en.json".source = ./noctalia-plugins/niri-displays/translations/en.json;
    # Upstream community plugin (MIT): goldesquemoon/screen-mirror 1.1.2
    # https://github.com/noctalia-dev/community-plugins/tree/main/screen-mirror
    "noctalia/plugins/screen-mirror/plugin.toml".source = ./noctalia-plugins/screen-mirror/plugin.toml;
    "noctalia/plugins/screen-mirror/service.luau".source = ./noctalia-plugins/screen-mirror/service.luau;
    "noctalia/plugins/screen-mirror/shortcut.luau".source = ./noctalia-plugins/screen-mirror/shortcut.luau;
    "noctalia/plugins/screen-mirror/widget.luau".source = ./noctalia-plugins/screen-mirror/widget.luau;
    "noctalia/plugins/screen-mirror/translations/en.json".source = ./noctalia-plugins/screen-mirror/translations/en.json;
    "noctalia/plugins/screen-mirror/engine/niri_mirror.py".source = ./noctalia-plugins/screen-mirror/engine/niri_mirror.py;
  };
}
