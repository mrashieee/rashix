# Dynamic Niri hotkey viewer: parses the active config.kdl live and shows it
# with fzf in a floating kitty window. Watches the config and reloads on change.
{ pkgs }:
pkgs.writeShellApplication {
  name = "niri-hotkeys";
  runtimeInputs = [
    pkgs.python3
    pkgs.fzf
    pkgs.kitty
    pkgs.curl
    pkgs.coreutils
  ];
  text = ''
    set -euo pipefail

    parser="${../niri-hotkeys.py}"
    config="''${NIRI_CONFIG:-''${XDG_CONFIG_HOME:-$HOME/.config}/niri/config.kdl}"

    if [[ "''${1:-}" == "--list" ]]; then
      exec python3 "$parser" --config "$config"
    fi

    if [[ "''${1:-}" != "--inside" ]]; then
      exec kitty --class niri-hotkeys --title "Niri Hotkeys" "$0" --inside
    fi

    export NIRI_CONFIG="$config"
    reload_cmd="python3 $parser --ansi"
    socket="''${XDG_RUNTIME_DIR:-/tmp}/niri-hotkeys.$$.sock"
    watcher=""

    cleanup() {
      if [[ -n "$watcher" ]]; then
        kill "$watcher" 2>/dev/null || true
      fi
      rm -f "$socket"
    }
    trap cleanup EXIT

    # Watch the active config (symlink target + file metadata) and tell fzf to
    # reload the list whenever it changes. Fzf opens the HTTP socket via --listen.
    (
      last_sig=""
      while true; do
        sig="$(stat -L -c '%d:%i:%Y:%s' "$config" 2>/dev/null || true)"
        if [[ -n "$sig" && "$sig" != "$last_sig" && -S "$socket" ]]; then
          last_sig="$sig"
          curl -s --max-time 2 --unix-socket "$socket" http \
            -d "reload(''${reload_cmd})" >/dev/null 2>&1 || true
        fi
        sleep 0.5
      done
    ) &
    watcher=$!

    python3 "$parser" --ansi | fzf \
      --ansi \
      --height=100% \
      --layout=reverse \
      --no-sort \
      --track \
      --id-nth=1 \
      --border=rounded \
      --border-label=" Niri Hotkeys " \
      --prompt="  Search > " \
      --header="Type to filter  ·  ↑↓ scroll  ·  PgUp/PgDn  ·  Ctrl-R refresh  ·  Esc close" \
      --pointer="▶" \
      --marker="" \
      --info=inline \
      --scrollbar="│" \
      --color="bg:#0a0a0a,bg+:#1b1b1b,fg:#ecebe8,fg+:#faf9f7,hl:#d9a373,hl+:#d9a373,info:#b5b2ac,prompt:#d9a373,pointer:#ff7a70,marker:#d9a373,spinner:#d9a373,header:#8e8a84,border:#3a3937,label:#d9a373,scrollbar:#3a3937" \
      --listen="$socket" \
      --bind "ctrl-r:reload(''${reload_cmd})" \
      >/dev/null || true
  '';
}
