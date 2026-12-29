# Refresh Nautilus sidebar bookmarks (wraps home/nautilus-bookmarks.py).
{ pkgs }:
pkgs.writeShellApplication {
  name = "nautilus-bookmarks";
  runtimeInputs = [ pkgs.python3 pkgs.coreutils ];
  text = ''
    exec python3 ${../nautilus-bookmarks.py} "$@"
  '';
}
