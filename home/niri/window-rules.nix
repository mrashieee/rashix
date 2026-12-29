# Niri window rules: rounded corners, hidden workspace placement, and
# Steam toast notifications anchored bottom-right.
{ chatWorkspace, obsWorkspace }:
[
  {
    matches = [ ];
    geometry-corner-radius = {
      top-left = 12.0;
      top-right = 12.0;
      bottom-left = 12.0;
      bottom-right = 12.0;
    };
    clip-to-geometry = true;   # clips window content to the rounded shape
  }
  {
    # Discord (Equibop) always opens on the chat scratchpad workspace.
    # Its block-out-from rule is in the toggleable privacy include.
    matches = [ { app-id = "(?i)^equibop$"; } ];
    open-on-workspace = chatWorkspace;
  }
  {
    # WhatsApp (ZapZap or similar native wrappers) always opens there too.
    matches = [ { app-id = "(?i)^(com[.]rtosta[.]zapzap|zapzap|whatsapp.*)$"; } ];
    open-on-workspace = chatWorkspace;
  }
  {
    # OBS (Flatpak or native) opens on the hidden obs workspace.
    matches = [ { app-id = "(?i)^(com[.]obsproject[.]Studio|obs)$"; } ];
    open-on-workspace = obsWorkspace;
  }
  {
    # Hotkey viewer: floating centered terminal with scrollable searchable list.
    matches = [ { app-id = "^niri-hotkeys$"; } ];
    open-floating = true;
    default-column-width = { proportion = 0.66; };
    default-window-height = { proportion = 0.82; };
  }
  {
    # Steam friend/activity toast notifications are separate popup windows
    # that otherwise open centered. Anchor them bottom-right like normal
    # desktop notification overlays, without stealing focus or a border.
    matches = [
      {
        app-id = "(?i)^steam$";
        title = "^notificationtoasts_[0-9]+_desktop$";
      }
    ];
    open-floating = true;
    open-focused = false;
    default-floating-position = {
      x = 10;
      y = 10;
      relative-to = "bottom-right";
    };
    border.enable = false;
    focus-ring.enable = false;
  }
]
