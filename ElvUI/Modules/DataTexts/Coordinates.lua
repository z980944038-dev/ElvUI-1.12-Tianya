local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule("DataTexts")

local format = string.format
local GetPlayerMapPosition = GetPlayerMapPosition
local SetMapToCurrentZone = SetMapToCurrentZone

local displayString = "|cffffffff%.1f, %.1f|r"
local elapsedSinceUpdate = 0
local lastPanel

local function RefreshMapContext()
	if WorldMapFrame and WorldMapFrame:IsShown() then return end
	SetMapToCurrentZone()
end

local function OnEvent(self)
	lastPanel = self
	RefreshMapContext()
end

local function OnUpdate(self, elapsed)
	elapsedSinceUpdate = elapsedSinceUpdate + (elapsed or 0)
	if elapsedSinceUpdate < 0.2 then return end
	elapsedSinceUpdate = 0

	local x, y = GetPlayerMapPosition("player")
	x, y = tonumber(x) or 0, tonumber(y) or 0
	self.text:SetText(format(displayString, x * 100, y * 100))
end

local function OnClick()
	if ToggleWorldMap then
		ToggleWorldMap()
	elseif WorldMapFrame then
		ToggleFrame(WorldMapFrame)
	end
end

local function ValueColorUpdate(hex)
	displayString = hex .. "%.1f, %.1f|r"
	if lastPanel then OnUpdate(lastPanel, 1) end
end
E.valueColorUpdateFuncs[ValueColorUpdate] = true

DT:RegisterDatatext("Coordinates", {"PLAYER_ENTERING_WORLD", "ZONE_CHANGED", "ZONE_CHANGED_NEW_AREA", "MINIMAP_ZONE_CHANGED"}, OnEvent, OnUpdate, OnClick, nil, nil, "坐标")
