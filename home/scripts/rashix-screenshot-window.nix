# Focused-window screenshot: Niri's built-in capture saves the file directly,
# so wait for it to appear, copy it to the clipboard, and notify via Noctalia.
{ pkgs, noctaliaBin }:
pkgs.writeShellApplication {
  name = "rashix-screenshot-window";
  runtimeInputs = [
    pkgs.niri
    pkgs.wl-clipboard
    pkgs.coreutils
    pkgs.findutils
  ];
  text = ''
    set -euo pipefail

    dir="''${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
    before="$(mktemp)"
    trap 'rm -f "$before"' EXIT

    find "$dir" -maxdepth 1 -type f -printf '%f\n' 2>/dev/null | sort > "$before" || true
    niri msg action screenshot-window

    new=""
    for _ in $(seq 1 40); do
      new="$(comm -13 "$before" <(find "$dir" -maxdepth 1 -type f -printf '%f\n' 2>/dev/null | sort) | tail -n 1 || true)"
      if [[ -n "$new" ]]; then
        break
      fi
      sleep 0.05
    done

    if [[ -z "$new" ]]; then
      echo "rashix-screenshot-window: no new screenshot appeared in $dir" >&2
      exit 1
    fi

    file="$dir/$new"
    wl-copy --type image/png < "$file" || true
    "${noctaliaBin}" msg notification-show "Screenshot saved" "$new (copied to clipboard)" \
      >/dev/null 2>&1 || true
  '';
}
