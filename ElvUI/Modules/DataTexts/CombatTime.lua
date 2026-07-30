local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule("DataTexts")

local floor = math.floor
local format = string.format
local UnitAffectingCombat = UnitAffectingCombat

local timer = 0
local displayString = "战斗: |cffffffff%02d:%02d|r"
local lastPanel

local function UpdateText(self)
	local minutes = floor(timer / 60)
	local seconds = floor(timer - (minutes * 60))
	self.text:SetText(format(displayString, minutes, seconds))
end

local function OnUpdate(self, elapsed)
	timer = timer + (elapsed or 0)
	UpdateText(self)
end

local function OnEvent(self, event)
	lastPanel = self

	if event == "PLAYER_REGEN_DISABLED" then
		timer = 0
		self:SetScript("OnUpdate", OnUpdate)
	elseif event == "PLAYER_REGEN_ENABLED" then
		self:SetScript("OnUpdate", nil)
	elseif event == "ELVUI_FORCE_RUN" then
		timer = 0
		if UnitAffectingCombat("player") then
			self:SetScript("OnUpdate", OnUpdate)
		end
	end

	UpdateText(self)
end

local function OnClick(self)
	timer = 0
	UpdateText(self)
end

local function ValueColorUpdate(hex)
	displayString = "战斗: " .. hex .. "%02d:%02d|r"
	if lastPanel then OnEvent(lastPanel, "ELVUI_COLOR_UPDATE") end
end
E.valueColorUpdateFuncs[ValueColorUpdate] = true

DT:RegisterDatatext("Combat Time", {"PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED"}, OnEvent, nil, OnClick, nil, nil, "战斗时间")
