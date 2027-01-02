--!nonstrict
-- Control-center tile that opens the Niri displays panel.
-- Added by rashix: upstream raycursive/niri-displays has no shortcut entry.

local PANEL_ID = "raycursive/niri-displays:panel"

shortcut.setLabel("Displays")
shortcut.setIcon("device-desktop")
shortcut.setActive(false)
shortcut.setEnabled(true)

function onClick()
  noctalia.togglePanel(PANEL_ID)
end
