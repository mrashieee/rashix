--!nonstrict
-- rashix/privacy — focused-window screenshot/screen-share block indicator.
-- Reads the per-app state written by `rashix-privacy` and tracks Niri's focused
-- window. Click the widget (or press Mod+Shift+P) to toggle the focused app.

local STATE_PATH = "/home/rashocean/.local/state/rashix/privacy-apps.json"

local blocked: { [string]: boolean } = {}
local windows: { [any]: any } = {}
local focusedId: any = nil
local focusedApp: string? = nil
local ticks: number = 0

local function render()
	if focusedApp == nil or focusedApp == "" then
		barWidget.setVisible(false)
		return
	end
	local isBlocked = blocked[string.lower(focusedApp)] == true
	local color = isBlocked and "error" or "secondary"
	barWidget.setVisible(true)
	barWidget.setGlyph(isBlocked and "shield-lock" or "eye")
	barWidget.setText(isBlocked and "Blocked" or "Visible")
	barWidget.setColor(color)
	barWidget.setGlyphColor(color)
	barWidget.setTooltip({
		{ "App", focusedApp },
		{ "Screenshot / share", isBlocked and "Hidden (red border)" or "Visible" },
		{ "Toggle", "Click or Mod+Shift+P" },
	})
end

local function loadState()
	noctalia.readFileAsync(STATE_PATH, function(contents, err)
		if err ~= nil or contents == nil then
			return
		end
		local ok, data = pcall(noctalia.json.decode, contents)
		if not ok or type(data) ~= "table" then
			return
		end
		local nextBlocked: { [string]: boolean } = {}
		for _, app in ipairs(data.blocked or {}) do
			if type(app) == "string" then
				nextBlocked[string.lower(app)] = true
			end
		end
		blocked = nextBlocked
		render()
	end)
end

local function updateFocus()
	focusedApp = nil
	if focusedId ~= nil and windows[focusedId] ~= nil then
		focusedApp = windows[focusedId].app_id
	end
	render()
end

local function snapshot()
	noctalia.runAsync("niri msg --json windows", function(res)
		if res.exitCode ~= 0 then
			return
		end
		local ok, data = pcall(noctalia.json.decode, res.stdout or "")
		if not ok or type(data) ~= "table" then
			return
		end
		windows = {}
		focusedId = nil
		for _, win in ipairs(data) do
			local id = win.id
			if id ~= nil then
				windows[id] = win
				if win.is_focused == true then
					focusedId = id
				end
			end
		end
		updateFocus()
	end, 2000)
end

loadState()
snapshot()
noctalia.setUpdateInterval(1000)

function update()
	ticks = (ticks + 1) % 5
	loadState()
	if ticks == 0 then
		snapshot()
	end
end

noctalia.runStream("niri msg --json event-stream", function(line: string)
	local ok, ev = pcall(noctalia.json.decode, line)
	if not ok or type(ev) ~= "table" then
		return
	end
	if ev.WindowsChanged ~= nil then
		windows = {}
		focusedId = nil
		for _, win in ipairs(ev.WindowsChanged.windows or {}) do
			if win.id ~= nil then
				windows[win.id] = win
				if win.is_focused == true then
					focusedId = win.id
				end
			end
		end
		updateFocus()
	elseif ev.WindowFocusChanged ~= nil then
		focusedId = ev.WindowFocusChanged.id
		updateFocus()
	elseif ev.WindowClosed ~= nil then
		local closed = ev.WindowClosed.id
		if closed ~= nil then
			windows[closed] = nil
			if focusedId == closed then
				focusedId = nil
				updateFocus()
			end
		end
	end
end)

function onClick()
	if focusedApp == nil or focusedApp == "" then
		return
	end
	noctalia.runAsync("rashix-privacy toggle", function()
		loadState()
	end)
end
