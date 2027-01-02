# Applies the Adwaita-for-Steam skin (tkashkin/Adwaita-for-Steam) to the
# native NixOS Steam install. Steam updates overwrite steamui/index.html, so
# this runs on Home Manager activation and from a systemd path unit.
{ lib, fetchFromGitHub, writeShellApplication, coreutils, gnugrep, util-linux, python3 }:

let
  src = fetchFromGitHub {
    owner = "tkashkin";
    repo = "Adwaita-for-Steam";
    rev = "8af0dd93048dca6609e7a05ff9cd8083531be9c4";
    hash = "sha256-6d6LGoA2DACvMQAmN3T5Qy/fFCsKq7jGv90trTLgiQw=";
  };
in
writeShellApplication {
  name = "steam-adwaita-theme";
  runtimeInputs = [ coreutils gnugrep util-linux python3 ];
  text = ''
    set -euo pipefail

    steam_root="''${STEAM_ROOT:-$HOME/.local/share/Steam}"
    steamui="$steam_root/steamui"
    index="$steamui/index.html"
    [ -f "$index" ] || exit 0

    state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/steam-adwaita"
    marker="$state_dir/applied"
    lock="$state_dir/.lock"
    install -d -m 700 "$state_dir"

    exec 9>"$lock"
    flock -w 60 9

    # Keep in sync with the installer arguments below.
    desired="5.0-adwaita-dark-theme-gnome-no-rounded-menus"

    if grep -q '/adwaita/css/shared.css' "$index" 2>/dev/null \
      && [ -f "$steamui/adwaita/config.css" ] \
      && [ -f "$steamui/adwaita/css/shared.css" ] \
      && [ -f "$marker" ] \
      && [ "$(cat "$marker" 2>/dev/null || true)" = "$desired" ]; then
      exit 0
    fi

    echo "steam-adwaita-theme: applying Adwaita-for-Steam to $steam_root"
    # The Nix store copy is read-only; install.py copies it and then writes
    # config.css into the destination, so work from a writable temp copy.
    tmp_dir="$(mktemp -d "$state_dir/src.XXXXXX")"
    trap 'rm -rf "$tmp_dir"' EXIT
    cp -a "${src}/." "$tmp_dir/"
    chmod -R u+w "$tmp_dir"
    cd "$tmp_dir"
    PYTHONDONTWRITEBYTECODE=1 python3 install.py \
      --target "$steam_root" \
      --color-theme adwaita \
      --color-scheme dark \
      --accent-color theme \
      --extra general/no-rounded-menus \
      --font adwaita \
      --windowcontrols-theme adwaita \
      --windowcontrols-layout gnome

    grep -q '/adwaita/css/shared.css' "$index" \
      || { echo "steam-adwaita-theme: index.html patch missing after install" >&2; exit 1; }

    printf '%s\n' "$desired" > "$marker"
  '';
  meta = {
    description = "Apply the Adwaita-for-Steam skin to Steam";
    homepage = "https://github.com/tkashkin/Adwaita-for-Steam";
    license = lib.licenses.mit;
    mainProgram = "steam-adwaita-theme";
    platforms = lib.platforms.linux;
  };
}
