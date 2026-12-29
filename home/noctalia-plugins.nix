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
  };
}
