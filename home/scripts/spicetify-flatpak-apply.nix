# Re-apply Spicetify after Flatpak replaces Spotify's Apps directory (weekly
# nix-flatpak timer, monthly-update.sh, or a manual `flatpak update`).
# Spotify's flatpak commits are immutable per update, so the patch lives in
# the current commit under ~/.local/share/flatpak and disappears on update.
{ pkgs, spicetify-cli ? pkgs.spicetify-cli }:
pkgs.writeShellApplication {
  name = "spicetify-flatpak-apply";
  runtimeInputs = with pkgs; [
    coreutils
    flatpak
    gnugrep
    gnused
    spicetify-cli
    util-linux
  ];
  text = ''
    set -euo pipefail

    cfg="$HOME/.config/spicetify/config-xpui.ini"
    prefs="$HOME/.var/app/com.spotify.Client/config/spotify/prefs"
    spotify_path="$HOME/.local/share/flatpak/app/com.spotify.Client/current/active/files/extra/share/spotify"
    apps_dir="$spotify_path/Apps"

    [ -f "$cfg" ] || exit 0
    [ -f "$prefs" ] || exit 0
    [ -d "$apps_dir" ] || exit 0

    commit="$(flatpak --user info com.spotify.Client --show-commit 2>/dev/null || true)"
    [ -n "$commit" ] || exit 0

    state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/spicetify"
    marker="$state_dir/flatpak-applied"
    lock="$state_dir/.flatpak-apply.lock"
    install -d -m 700 "$state_dir"

    exec 9>"$lock"
    flock -w 120 9

    patch_present() {
      [ -f "$apps_dir/xpui/index.html" ] &&
        grep -q 'spicetifyWrapper.js' "$apps_dir/xpui/index.html"
    }

    signature() {
      local config_hash spicetify_version
      config_hash="$(sha256sum "$cfg" | cut -d' ' -f1)"
      spicetify_version="$(spicetify --version 2>/dev/null | tr -d '\r')"
      printf '%s\n%s\n%s\n' "$commit" "$config_hash" "$spicetify_version"
    }

    current="$(signature)"
    if patch_present && [ -f "$marker" ] && [ "$(cat "$marker" 2>/dev/null || true)" = "$current" ]; then
      exit 0
    fi

    echo "spicetify-flatpak-apply: applying Spicetify to Spotify $commit"
    # -n keeps Spicetify from killing/launching Spotify itself in a systemd
    # or home-manager context (and from trying to run the non-Flatpak binary).
    if patch_present; then
      spicetify -n restore backup apply
    else
      spicetify -n backup apply
    fi

    if ! patch_present; then
      echo "spicetify-flatpak-apply: Spicetify patch missing after apply" >&2
      exit 1
    fi

    signature > "$marker"
  '';
}
