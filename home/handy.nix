{ pkgs, lib, ... }:
{
  # Niri owns Handy's global shortcut (Alt+Space), so disable Handy's own key grabber.
  # Handy stores settings under ~/.local/share/com.pais.handy/settings_store.json.
  home.activation.handySettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    handyDir="$HOME/.local/share/com.pais.handy"
    handyStore="$handyDir/settings_store.json"
    mkdir -p "$handyDir"
    if [ ! -e "$handyStore" ]; then
      printf '%s\n' \
        '{' \
        '  "settings": {' \
        '    "keyboard_implementation": "none",' \
        '    "shortcut_activation": "toggle",' \
        '    "autostart_enabled": false,' \
        '    "start_hidden": true,' \
        '    "onboarding_completed": true' \
        '  }' \
        '}' > "$handyStore"
    else
      tmpStore="$(mktemp "$handyDir/settings_store.json.tmp.XXXXXX")"
      if ${pkgs.jq}/bin/jq '.settings.keyboard_implementation = "none" | .settings.autostart_enabled = false | .settings.start_hidden = true | .settings.onboarding_completed = true' "$handyStore" > "$tmpStore"; then
        mv "$tmpStore" "$handyStore"
      else
        rm -f "$tmpStore"
      fi
    fi
  '';
}
