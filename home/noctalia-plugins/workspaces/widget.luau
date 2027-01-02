--!nonstrict
-- rashix/workspaces — Noctalia's regular workspace pills, with named workspaces
-- left out of the bar (e.g. the niri chat scratchpad workspace).
--
-- Workspace state comes from niri's IPC: one `niri msg --json workspaces`
-- snapshot at load and on a slow self-heal tick, plus `niri msg --json
-- event-stream` for live updates. Clicking a pill focuses that workspace;
-- scrolling moves to the next/previous workspace.

local RESYNC_MS: number = 60000

local hidden: { [string]: boolean } = {}
local hideEmpty: boolean = false
local showLabels: boolean = true
local maxChars: number = 1
local pillHeight: number = 16
local activePillSize: number = 2.2
local inactivePillSize: number = 1.0
local gap: number = 4
local fontSize: number = 11
local focusedColor: string = "primary"
local occupiedColor: string = "secondary"
local emptyColor: string = "secondary/0.55"
local urgentColor: string = "error"
local focusedTextColor: string = "on_primary"
local occupiedTextColor: string = "on_secondary"
local emptyTextColor: string = "on_secondary"
local urgentTextColor: string = "on_error"
local changeColorOnHover: boolean = true
local hoverColor: string = "hover"
local hoverTextColor: string = "on_hover"

local everyWorkspace: { any } = {}
local allWorkspaces: { any } = {}
local hoveredKey: string? = nil

-- ── Settings ────────────────────────────────────────────────────────────────

local function readConfig()
	hidden = {}
	local list = noctalia.getConfig("hidden") or "chat, obs"
	for name in string.gmatch(list, "[^,%s]+") do
		hidden[string.lower(name)] = true
	end

	hideEmpty = noctalia.getConfig("hide_empty") == true
	showLabels = noctalia.getConfig("show_labels") ~= false
	maxChars = math.max(0, math.min(64, tonumber(noctalia.getConfig("max_label_chars")) or 1))
	pillHeight = math.max(8, math.min(32, tonumber(noctalia.getConfig("pill_height")) or 16))
	activePillSize = math.max(0.25, math.min(8.0, tonumber(noctalia.getConfig("active_pill_size")) or 2.2))
	inactivePillSize = math.max(0.25, math.min(8.0, tonumber(noctalia.getConfig("inactive_pill_size")) or 1.0))
	gap = math.max(0, math.min(32, tonumber(noctalia.getConfig("gap")) or 4))
	fontSize = math.max(0, math.min(32, tonumber(noctalia.getConfig("font_size")) or 11))

	focusedColor = noctalia.getConfig("focused_color") or "primary"
	occupiedColor = noctalia.getConfig("occupied_color") or "secondary"
	emptyColor = noctalia.getConfig("empty_color") or "secondary/0.55"
	urgentColor = noctalia.getConfig("urgent_color") or "error"
	focusedTextColor = noctalia.getConfig("focused_text_color") or "on_primary"
	occupiedTextColor = noctalia.getConfig("occupied_text_color") or "on_secondary"
	emptyTextColor = noctalia.getConfig("empty_text_color") or "on_secondary"
	urgentTextColor = noctalia.getConfig("urgent_text_color") or "on_error"
	changeColorOnHover = noctalia.getConfig("change_color_on_hover") ~= false
	hoverColor = noctalia.getConfig("hover_color") or "hover"
	hoverTextColor = noctalia.getConfig("hover_text_color") or "on_hover"
end

-- ── Output scoping ──────────────────────────────────────────────────────────

local function outputName(): string?
	if barWidget.outputName == nil then
		return nil
	end
	local ok, name = pcall(barWidget.outputName)
	if ok and name ~= nil and name ~= "" then
		return name
	end
	return nil
end

local function visibleWorkspaces(): { any }
	local connector = outputName()
	if connector == nil then
		return everyWorkspace
	end
	local scoped = {}
	for _, ws in ipairs(everyWorkspace) do
		if ws.output == connector then
			table.insert(scoped, ws)
		end
	end
	if #scoped == 0 then
		return everyWorkspace
	end
	return scoped
end

local function isActive(ws: any): boolean
	local connector = outputName()
	if connector ~= nil then
		return ws.is_active == true
	end
	return ws.is_focused == true
end

local function isHidden(ws: any): boolean
	local name: string = ws.name or ""
	if hidden[string.lower(name)] then
		return true
	end
	if hideEmpty and ws.active_window_id == nil and not isActive(ws) and ws.is_urgent ~= true then
		return true
	end
	return false
end

-- ── Rendering ───────────────────────────────────────────────────────────────

local function labelFor(ws: any, displayIndex: number): string
	local idx = ws.idx
	if idx ~= nil then
		return tostring(displayIndex)
	end
	local name: string = ws.name or ""
	if name == "" then
		return tostring(displayIndex)
	end
	if maxChars > 0 then
		local nextOffset = utf8.offset(name, maxChars + 1)
		if nextOffset then
			return string.sub(name, 1, nextOffset - 1)
		end
	end
	return name
end

local function focusWorkspace(ws: any)
	local target = ws.idx
	if target == nil then
		return
	end
	noctalia.runAsync("niri msg action focus-workspace " .. tostring(target))
end

local function setHovered(key: string, on: boolean)
	local nextKey: string? = if on then key else nil
	if hoveredKey == nextKey then
		return
	end
	hoveredKey = nextKey
	-- render() is defined below; Luau resolves the upvalue at call time.
	render()
end

function render()
	local vertical = barWidget.isVertical()
	local container = vertical and ui.column or ui.row
	local chips = {}
	local padH = math.floor(pillHeight * 0.3 + 0.5)
	local displayIndex = 0

	for _, ws in ipairs(allWorkspaces) do
		if not isHidden(ws) then
			displayIndex = displayIndex + 1
			local key = tostring(ws.id)
			local active = isActive(ws)
			local urgent = ws.is_urgent == true
			local occupied = ws.active_window_id ~= nil
			local hovered = hoveredKey == key and changeColorOnHover

			local fill = emptyColor
			local textColor = emptyTextColor
			if active then
				fill = focusedColor
				textColor = focusedTextColor
			elseif urgent then
				fill = urgentColor
				textColor = urgentTextColor
			elseif occupied then
				fill = occupiedColor
				textColor = occupiedTextColor
			end
			if hovered then
				fill = hoverColor
				textColor = hoverTextColor
			end

			local minWidth = math.floor(pillHeight * (active and activePillSize or inactivePillSize) + 0.5)
			local tooltip = (ws.name ~= nil and ws.name ~= "") and ws.name or nil
			local labelProps = {
				text = showLabels and labelFor(ws, displayIndex) or "",
				color = textColor,
				maxLines = 1,
			}
			if fontSize > 0 then
				labelProps.fontSize = fontSize
			end

			local pillProps = {
				key = key,
				height = pillHeight,
				minWidth = minWidth,
				align = "center",
				justify = "center",
				fill = fill,
				radius = pillHeight / 2,
				onClick = function() focusWorkspace(ws) end,
				onHover = function(state: string) setHovered(key, state == "true") end,
			}
			if tooltip ~= nil then
				pillProps.tooltip = tooltip
			end
			if showLabels then
				pillProps.paddingH = padH
			end

			table.insert(chips, container(pillProps, { ui.label(labelProps) }))
		end
	end

	barWidget.setVisible(#chips > 0)
	if #chips == 0 then
		return
	end
	barWidget.render(container({ gap = gap, align = "center", justify = "center" }, chips))
end

-- ── State ───────────────────────────────────────────────────────────────────

local function applyWorkspaces(list: { any })
	everyWorkspace = {}
	allWorkspaces = {}
	for _, ws in ipairs(list) do
		table.insert(everyWorkspace, ws)
	end
	local scopedList = visibleWorkspaces()
	for _, ws in ipairs(scopedList) do
		table.insert(allWorkspaces, ws)
	end
	table.sort(allWorkspaces, function(a, b)
		return (a.idx or 0) < (b.idx or 0)
	end)
	render()
end

local function applyActivated(id: any, focused: boolean)
	local activated: any = nil
	for _, ws in ipairs(everyWorkspace) do
		if ws.id == id then
			activated = ws
			break
		end
	end
	if activated == nil then
		return
	end
	for _, ws in ipairs(everyWorkspace) do
		if ws.output == activated.output then
			ws.is_active = ws.id == id
		end
		if focused then
			ws.is_focused = ws.id == id
		end
	end
	applyWorkspaces(everyWorkspace)
end

local function applyActiveWindow(workspaceId: any, activeWindowId: any)
	for _, ws in ipairs(everyWorkspace) do
		if ws.id == workspaceId then
			ws.active_window_id = activeWindowId
			break
		end
	end
	applyWorkspaces(everyWorkspace)
end

local function applyUrgency(id: any, urgent: boolean)
	for _, ws in ipairs(everyWorkspace) do
		if ws.id == id then
			ws.is_urgent = urgent
			break
		end
	end
	applyWorkspaces(everyWorkspace)
end

local function snapshot()
	noctalia.runAsync("niri msg --json workspaces", function(res)
		if res.exitCode ~= 0 then
			return
		end
		local data = noctalia.json.decode(res.stdout)
		if type(data) == "table" then
			applyWorkspaces(data)
		end
	end, 3000)
end

-- ── Wiring ──────────────────────────────────────────────────────────────────

readConfig()
snapshot()

noctalia.runStream("niri msg --json event-stream", function(line: string)
	local ev = noctalia.json.decode(line)
	if type(ev) ~= "table" then
		return
	end
	if ev.WorkspacesChanged ~= nil then
		applyWorkspaces(ev.WorkspacesChanged.workspaces or {})
	elseif ev.WorkspaceActivated ~= nil then
		local a = ev.WorkspaceActivated
		applyActivated(a.id, a.focused == true)
	elseif ev.WorkspaceActiveWindowChanged ~= nil then
		local a = ev.WorkspaceActiveWindowChanged
		applyActiveWindow(a.workspace_id, a.active_window_id)
	elseif ev.WorkspaceUrgencyChanged ~= nil then
		local a = ev.WorkspaceUrgencyChanged
		applyUrgency(a.id, a.urgent == true)
	end
end)

function update()
	noctalia.setUpdateInterval(RESYNC_MS)
	snapshot()
end

function onConfigChanged()
	readConfig()
	render()
end

function onScroll(axis: string, steps: number, startsGesture: boolean)
	if axis ~= "vertical" then
		return
	end
	local action: string = (steps > 0) and "focus-workspace-down" or "focus-workspace-up"
	noctalia.runAsync("niri msg action " .. action)
end
