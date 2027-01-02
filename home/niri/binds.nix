# Niri keybinds. Edit this file to change shortcuts.
{ actions, bind, noctalia, handyBin, kittyBin, nautilusBin
, chatCtl, privacyCtl, overlayCtl, studioCtl, widgetSlotCtl, obsSceneCtl
, chatWorkspace, obsWorkspace, hotkeysCmd, screenshotWindowCmd }:
{
  # Launcher / control center / settings / switcher (Noctalia IPC)
  "Mod+Space" = bind "Open launcher" (noctalia "panel-toggle launcher");
  "Mod+S" = bind "Toggle control center" (noctalia "panel-toggle control-center");
  "Mod+Shift+Comma" = bind "Open Noctalia settings" (noctalia "settings-toggle");
  "Alt+Tab" = bind "Window switcher (current workspace)" (noctalia "window-switcher hold current");
  "Alt+Shift+Tab" = bind "Window switcher reverse (current workspace)" (noctalia "window-switcher hold reverse current");
  "Mod+Tab" = bind "Window switcher (current workspace)" (noctalia "window-switcher hold current");
  "Alt+Space" = {
    action = actions.spawn-sh "${handyBin} --toggle-transcription";
    hotkey-overlay.title = "Toggle Handy dictation";
    repeat = false;
  };
  "Mod+Shift+Period" = bind "Emoji picker" (noctalia "panel-toggle launcher /emo");

  # Screenshots and annotation
  "Print" = bind "Screenshot region + annotate" (noctalia "screenshot-region --annotate");
  "Mod+Print" = bind "Screenshot fullscreen" (noctalia "screenshot-fullscreen");
  # Noctalia's screenshot-window is unsupported on niri ("window capture is not
  # available on this compositor"), so use niri's built-in capture and copy the
  # saved file to the clipboard with a notification.
  "Mod+Shift+Print" = bind "Screenshot focused window" (actions.spawn-sh screenshotWindowCmd);
  "Mod+Shift+S" = bind "Annotate frozen screen" (noctalia "screenshot-annotate");
  "Mod+Shift+A" = bind "Draw/annotate live screen" (noctalia "annotate");

  # Private workspaces: Mod+grave toggles chat; Mod+Shift+O toggles obs.
  # Mod+Shift+D / Mod+Shift+W choose a chat app; Mod+Shift+grave moves the
  # focused window onto the chat workspace.
  "Mod+grave" = bind "Toggle chat workspace" (actions.spawn-sh "${chatCtl}/bin/rashix-chat toggle");
  "Mod+Shift+O" = bind "Toggle OBS workspace" (actions.spawn-sh "${chatCtl}/bin/rashix-chat toggle-obs");
  "Mod+Shift+D" = bind "Focus/launch Discord" (actions.spawn-sh "${chatCtl}/bin/rashix-chat discord");
  "Mod+Shift+W" = bind "Focus/launch WhatsApp" (actions.spawn-sh "${chatCtl}/bin/rashix-chat whatsapp");
  "Mod+Shift+grave" = bind "Move window to chat workspace" { move-window-to-workspace = chatWorkspace; };
  # Toggle hiding the focused app from screenshots & screencasts (red border
  # on blocked windows; Noctalia bar widget shows Blocked / Visible).
  "Mod+Shift+P" = bind "Toggle screenshot/screen-share block for focused app" (actions.spawn-sh "${privacyCtl}/bin/rashix-privacy toggle");

  # OBS global scene/source hotkeys (Wayland workaround via OBS WebSocket).
  "KP_End" = bind "OBS: Scene Screen" (actions.spawn-sh "${obsSceneCtl} Screen");
  "KP_Down" = bind "OBS: Scene Screen 2" (actions.spawn-sh "${obsSceneCtl} 'Screen 2'");
  "KP_Next" = bind "OBS: Scene Camera" (actions.spawn-sh "${obsSceneCtl} Camera");
  "KP_Begin" = bind "OBS: Scene Intermission" (actions.spawn-sh "${obsSceneCtl} Intermission");
  "KP_Insert" = bind "OBS: Toggle webcam source" (actions.spawn-sh "${obsSceneCtl} toggle num0");
  "KP_Delete" = bind "OBS: Toggle screen source" (actions.spawn-sh "${obsSceneCtl} toggle numdot");

  # Searchable, scrollable hotkey viewer (updates live when the config changes)
  "Mod+Shift+Slash" = bind "Show hotkeys" (actions.spawn-sh hotkeysCmd);

  # Power button opens Noctalia's session menu (lock, log out, suspend,
  # reboot, shut down); handle in niri instead of niri/logind sleeping.
  "XF86PowerOff" = bind "Session menu" (noctalia "panel-toggle session");

  # Apps / session
  "Mod+Return" = bind "Open terminal" (actions.spawn kittyBin);
  "Mod+F" = bind "Open file manager" (actions.spawn nautilusBin);
  "Mod+Q".action = actions.close-window;
  "Mod+Shift+E" = bind "Session menu" (noctalia "panel-toggle session");
  "Mod+Ctrl+Shift+E".action = actions.quit;
  "Mod+O".action = actions.toggle-overview;
  "Mod+M".action = actions.maximize-window-to-edges;
  "Mod+Shift+F".action = actions.fullscreen-window;
  "Mod+Ctrl+Space" = bind "Toggle top bar" (noctalia "bar-toggle main");
  "Mod+Shift+I" = bind "Toggle caffeine (idle inhibit)" (noctalia "caffeine-toggle");
  "Mod+E" = bind "Toggle all live overlays edit mode" (actions.spawn-sh "${overlayCtl} toggle-edit-all");
  "Mod+Alt+E" = bind "Hide/show all live overlays" (actions.spawn-sh "${overlayCtl} toggle-visibility-all");
  "Mod+Alt+Shift+1" = bind "Reset live widget slot 1" (actions.spawn-sh "${widgetSlotCtl} 1 reset");
  "Mod+Alt+Shift+2" = bind "Reset live widget slot 2" (actions.spawn-sh "${widgetSlotCtl} 2 reset");
  "Mod+Alt+Shift+3" = bind "Reset live widget slot 3" (actions.spawn-sh "${widgetSlotCtl} 3 reset");
  "Mod+Alt+Shift+T" = bind "Toggle live widget slot 1 timer" (actions.spawn-sh "${widgetSlotCtl} 1 toggle");
  "Mod+Alt+L" = bind "Open Live Chat Studio" (actions.spawn "${studioCtl}");
  "Mod+Alt+V" = bind "Toggle clipboard history" (noctalia "panel-toggle clipboard");

  # Column / window focus
  "Mod+Left".action = actions.focus-column-left;
  "Mod+Right".action = actions.focus-column-right;
  "Mod+Down".action = actions.focus-window-down;
  "Mod+Up".action = actions.focus-window-up;
  "Mod+H".action = actions.focus-column-left;
  "Mod+L".action = actions.focus-column-right;
  "Mod+J".action = actions.focus-window-down;
  "Mod+K".action = actions.focus-window-up;

  # Move columns / windows
  "Mod+Ctrl+Left".action = actions.move-column-left;
  "Mod+Ctrl+Right".action = actions.move-column-right;
  "Mod+Ctrl+Up".action = actions.move-window-up;
  "Mod+Ctrl+Down".action = actions.move-window-down;
  "Mod+Ctrl+H".action = actions.move-column-left;
  "Mod+Ctrl+L".action = actions.move-column-right;
  "Mod+Ctrl+J".action = actions.move-window-down;
  "Mod+Ctrl+K".action = actions.move-window-up;

  # Visible workspaces 1-5: map ordinals to the real Niri indices while
  # skipping the hidden private workspaces (chat, obs).
  "Mod+1" = bind "Focus workspace 1" (actions.spawn-sh "${chatCtl}/bin/rashix-chat focus-visible 1");
  "Mod+2" = bind "Focus workspace 2" (actions.spawn-sh "${chatCtl}/bin/rashix-chat focus-visible 2");
  "Mod+3" = bind "Focus workspace 3" (actions.spawn-sh "${chatCtl}/bin/rashix-chat focus-visible 3");
  "Mod+4" = bind "Focus workspace 4" (actions.spawn-sh "${chatCtl}/bin/rashix-chat focus-visible 4");
  "Mod+5" = bind "Focus workspace 5" (actions.spawn-sh "${chatCtl}/bin/rashix-chat focus-visible 5");
  "Mod+Shift+1" = bind "Move column to workspace 1" (actions.spawn-sh "${chatCtl}/bin/rashix-chat move-visible 1");
  "Mod+Shift+2" = bind "Move column to workspace 2" (actions.spawn-sh "${chatCtl}/bin/rashix-chat move-visible 2");
  "Mod+Shift+3" = bind "Move column to workspace 3" (actions.spawn-sh "${chatCtl}/bin/rashix-chat move-visible 3");
  "Mod+Shift+4" = bind "Move column to workspace 4" (actions.spawn-sh "${chatCtl}/bin/rashix-chat move-visible 4");
  "Mod+Shift+5" = bind "Move column to workspace 5" (actions.spawn-sh "${chatCtl}/bin/rashix-chat move-visible 5");
  "Mod+WheelScrollDown".action = actions.focus-workspace-down;
  "Mod+WheelScrollUp".action = actions.focus-workspace-up;
  # Workspace focus (keyboard) + move window / column to workspace down/up
  "Mod+Page_Down".action = actions.focus-workspace-down;
  "Mod+Page_Up".action = actions.focus-workspace-up;
  "Mod+U".action = actions.focus-workspace-down;
  "Mod+I".action = actions.focus-workspace-up;

  "Mod+Ctrl+Page_Down".action = actions.move-window-to-workspace-down;
  "Mod+Ctrl+Page_Up".action = actions.move-window-to-workspace-up;
  "Mod+Ctrl+U".action = actions.move-column-to-workspace-down;
  "Mod+Ctrl+I".action = actions.move-column-to-workspace-up;
  "Mod+Ctrl+O" = bind "Move window to OBS workspace" { move-window-to-workspace = obsWorkspace; };
  "Mod+Ctrl+Shift+Page_Down".action = actions.move-column-to-workspace-down;
  "Mod+Ctrl+Shift+Page_Up".action = actions.move-column-to-workspace-up;

  # Consume (stack window into column) / expel (pull it out into its own column)
  "Mod+BracketLeft".action = actions.consume-or-expel-window-left;
  "Mod+BracketRight".action = actions.consume-or-expel-window-right;
  "Mod+Comma".action = actions.consume-window-into-column;
  "Mod+Period".action = actions.expel-window-from-column;

  # Monitors
  "Mod+Shift+Left".action = actions.focus-monitor-left;
  "Mod+Shift+Right".action = actions.focus-monitor-right;
  "Mod+Shift+Up".action = actions.focus-monitor-up;
  "Mod+Shift+Down".action = actions.focus-monitor-down;
  "Mod+Ctrl+Shift+Left".action = actions.move-column-to-monitor-left;
  "Mod+Ctrl+Shift+Right".action = actions.move-column-to-monitor-right;
  "Mod+Ctrl+Shift+Up".action = actions.move-column-to-monitor-up;
  "Mod+Ctrl+Shift+Down".action = actions.move-column-to-monitor-down;

  # Column sizing / floating
  "Mod+R".action = actions.switch-preset-column-width;
  "Mod+Shift+R".action = actions.switch-preset-window-height;
  "Mod+Minus".action = actions.set-column-width "-10%";
  "Mod+Equal".action = actions.set-column-width "+10%";
  "Mod+Shift+Minus".action = actions.set-window-height "-10%";
  "Mod+Shift+Equal".action = actions.set-window-height "+10%";
  "Mod+Ctrl+R".action = actions.reset-window-height;
  "Mod+V".action = actions.toggle-window-floating;
  "Mod+Shift+V".action = actions.switch-focus-between-floating-and-tiling;
  "Mod+C".action = actions.center-column;
  "Mod+X".action = actions.swap-window-right;

  # Audio / brightness via Noctalia (allow when locked)
  "XF86AudioRaiseVolume" = bind "Volume up" (noctalia "volume-up");
  "XF86AudioLowerVolume" = bind "Volume down" (noctalia "volume-down");
  "XF86AudioMute" = bind "Mute audio" (noctalia "volume-mute");
  "XF86AudioMicMute" = bind "Toggle microphone mute" (noctalia "mic-mute");
  "XF86MonBrightnessUp" = bind "Brightness up" (noctalia "brightness-up");
  "XF86MonBrightnessDown" = bind "Brightness down" (noctalia "brightness-down");
}
