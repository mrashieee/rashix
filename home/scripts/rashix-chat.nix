# Workspace helper for the hidden chat/OBS workspaces and visible workspace
# navigation (used by niri keybinds, startup focus and window rules).
{ pkgs, lib, noctaliaBin, chatWorkspace, obsWorkspace, privateWorkspaces }:
pkgs.writeShellApplication {
  name = "rashix-chat";
  runtimeInputs = [ pkgs.niri pkgs.jq pkgs.flatpak pkgs.coreutils ];
  text = ''
    set -euo pipefail

    chat_ws="${chatWorkspace}"
    obs_ws="${obsWorkspace}"
    hidden_ws="${lib.concatStringsSep " " privateWorkspaces}"

    focused_workspace_name() {
      niri msg --json workspaces |
        jq -r '.[] | select(.is_focused) | .name // empty'
    }

    chat_workspace_id() {
      niri msg --json workspaces |
        jq -r --arg name "$chat_ws" '.[] | select(.name == $name) | .id' |
        head -n 1
    }

    toggle_workspace() {
      local target="$1" current
      current="$(focused_workspace_name)"
      if [[ "$current" == "$target" ]]; then
        niri msg action focus-workspace-previous
      else
        niri msg action focus-workspace "$target"
      fi
    }

    visible_workspace_idx() {
      local ordinal="$1"
      niri msg --json workspaces | jq -r --arg hidden "$hidden_ws" --argjson n "$ordinal" '
        ($hidden | split(" ") | map(ascii_downcase)) as $hidden_names
        | [ .[]
            | select(((.name // "") | ascii_downcase) as $name
                     | ($hidden_names | index($name) | not)) ]
        | sort_by(.idx) as $ws
        | ($ws | length) as $len
        | if $len == 0 then empty
          else
            (if $n <= 1 then 0 elif $n > $len then $len - 1 else $n - 1 end) as $i
            | $ws[$i].idx
          end'
    }

    focus_visible() {
      local ordinal="$1" idx
      idx="$(visible_workspace_idx "$ordinal")"
      if [[ -n "$idx" ]]; then
        niri msg action focus-workspace "$idx"
      fi
    }

    move_visible() {
      local ordinal="$1" idx
      idx="$(visible_workspace_idx "$ordinal")"
      if [[ -n "$idx" ]]; then
        niri msg action move-column-to-workspace "$idx"
      fi
    }

    launch_equibop() {
      local app="" candidate
      for candidate in "$HOME"/Applications/Equibop-*.AppImage; do
        if [[ -e "$candidate" ]]; then
          app="$candidate"
        fi
      done
      if [[ -n "$app" ]]; then
        niri msg action spawn -- "$app"
      else
        niri msg action spawn -- gio launch "$HOME/.local/share/applications/equibop-native.desktop"
      fi
      niri msg action focus-workspace "$chat_ws"
    }

    launch_whatsapp() {
      if flatpak info com.rtosta.zapzap >/dev/null 2>&1; then
        niri msg action spawn -- flatpak run com.rtosta.zapzap
        niri msg action focus-workspace "$chat_ws"
      elif command -v zapzap >/dev/null 2>&1; then
        niri msg action spawn -- zapzap
        niri msg action focus-workspace "$chat_ws"
      else
        ${noctaliaBin} msg notification-show "WhatsApp" \
          "ZapZap is not installed. Run: flatpak install --user -y flathub com.rtosta.zapzap" || true
      fi
    }

    focus_or_launch() {
      local pattern="$1"
      local launcher="$2"
      local state win_id win_ws chat_id
      state="$(niri msg --json windows | jq -r --arg re "$pattern" '
        [ .[] | select((.app_id // "") | test($re)) ] as $matches
        | if ($matches | length) == 0 then empty
          else
            (($matches | map(select(.is_focused)) | first) // $matches[0]) as $win
            | "\($win.id) \($win.workspace_id // "")"
          end')"
      if [[ -z "$state" ]]; then
        "$launcher"
        return
      fi
      read -r win_id win_ws <<<"$state"
      chat_id="$(chat_workspace_id)"
      if [[ -n "$chat_id" && "$win_ws" != "$chat_id" ]]; then
        niri msg action move-window-to-workspace --window-id "$win_id" --focus false "$chat_ws"
      fi
      niri msg action focus-window --id "$win_id"
    }

    startup_focus() {
      local i idx
      for (( i = 0; i < 50; i++ )); do
        if idx="$(visible_workspace_idx 1 2>/dev/null)" && [[ -n "$idx" ]]; then
          if niri msg action focus-workspace "$idx" >/dev/null 2>&1; then
            return 0
          fi
        fi
        sleep 0.2
      done
      return 0
    }

    case "''${1:-}" in
      toggle)
        toggle_workspace "$chat_ws"
        ;;
      toggle-obs)
        toggle_workspace "$obs_ws"
        ;;
      discord)
        focus_or_launch '^(equibop|Equibop)$' launch_equibop
        ;;
      whatsapp)
        focus_or_launch '(?i)^(com[.]rtosta[.]zapzap|zapzap|whatsapp.*)$' launch_whatsapp
        ;;
      focus-visible)
        focus_visible "''${2:-}"
        ;;
      startup-focus)
        startup_focus
        ;;
      move-visible)
        move_visible "''${2:-}"
        ;;
      *)
        echo "usage: rashix-chat {toggle|toggle-obs|discord|whatsapp|focus-visible N|move-visible N|startup-focus}" >&2
        exit 2
        ;;
    esac
  '';
}
