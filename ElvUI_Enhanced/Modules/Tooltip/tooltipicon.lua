local E, L, V, P, G = unpack(ElvUI); --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local TI = E:NewModule("Enhanced_TooltipIcon", "AceHook-3.0");
local TT = E:GetModule("Tooltip");

--Cache global variables
--Lua functions
local _G = _G
local tonumber, unpack = tonumber, unpack
local match = string.match
--WoW API / Variables
local CreateFrame = CreateFrame
local GetItemInfoByName = GetItemInfoByName
local GetItemQualityColor = GetItemQualityColor

local function IsTooltipIconEnabled()
	local setting = E.db.enhanced.tooltip.tooltipIcon
	if type(setting) == "table" then
		return setting.enable
	end
	return setting
end

function TI:HideIcon()
	if self.icon then
		self.icon.texture:SetTexture("")
		self.icon:Hide()
	end
end

function TI:SetIcon(_, tt)
	self.icon.texture:SetTexture("")
	self.icon:Hide()

	-- Unit tooltips are refreshed frequently. Treating the unit name as an item
	-- name makes the 1.12 compatibility API scan every item ID on each refresh.
	if tt.GetUnit then
		local _, unit = tt:GetUnit()
		if unit then return end
	end

	local tooltip = tt:GetName()
	if not tooltip then return end

	local rightLine = _G[tooltip.."TextRight1"]
	local leftLine = _G[tooltip.."TextLeft1"]
	if not rightLine or not leftLine then return end

	if not rightLine:IsShown() then
		local itemName = leftLine:GetText()
		if itemName then
			local _, _, quality, _, _, _, _, _, texture = GetItemInfoByName(itemName)
			if texture then
				if E.db.enhanced.tooltip.itemQualityBorderColor then
					if quality then
						self.icon:SetBackdropBorderColor(GetItemQualityColor(quality))
					end
				else
					self.icon:SetBackdropBorderColor(unpack(E.media.bordercolor))
				end

				self.icon.texture:SetTexture(texture)
				self.icon:Show()
			end
		end
	end
end

function TI:ToggleState()
	if IsTooltipIconEnabled() then
		if not self.icon then
			self.icon = CreateFrame("Frame", "Enhanced_TooltipIcon", GameTooltip)
			E:Point(self.icon, "TOPRIGHT", GameTooltip, "TOPLEFT", -3, 0)
			E:SetTemplate(self.icon, "Default")
			E:Size(self.icon, 22)
			self.icon:Hide()

			self.icon.texture = self.icon:CreateTexture(nil, "ARTWORK")
			self.icon.texture:SetTexture("")
			E:SetInside(self.icon.texture)
			self.icon.texture:SetTexCoord(unpack(E.TexCoords))
		end

		if not self:IsHooked(TT, "SetBagItem") then
			self:SecureHook(TT, "SetAction", "SetIcon")
			self:SecureHook(TT, "SetAuctionItem", "SetIcon")
			self:SecureHook(TT, "SetAuctionSellItem", "SetIcon")
			self:SecureHook(TT, "SetBagItem", "SetIcon")
			self:SecureHook(TT, "SetCraftItem", "SetIcon")
			self:SecureHook(TT, "SetCraftSpell", "SetIcon")
			self:SecureHook(TT, "SetHyperlink", "SetIcon")
			self:SecureHook(TT, "SetInboxItem", "SetIcon")
			self:SecureHook(TT, "SetInventoryItem", "SetIcon")
			self:SecureHook(TT, "SetLootItem", "SetIcon")
			self:SecureHook(TT, "SetLootRollItem", "SetIcon")
			self:SecureHook(TT, "SetMerchantItem","SetIcon")
			self:SecureHook(TT, "SetQuestLogItem", "SetIcon")
			self:SecureHook(TT, "SetSendMailItem", "SetIcon")
			self:SecureHook(TT, "SetTradePlayerItem", "SetIcon")
			self:SecureHook(TT, "SetTradeSkillItem", "SetIcon")
			self:SecureHook(TT, "SetTradeTargetItem", "SetIcon")
			self:SecureHook(TT, "SetUnit", "HideIcon")
		end
	else
		if self.icon then self.icon:Hide() end
		self:UnhookAll()
	end
end

function TI:Initialize()
	if not IsTooltipIconEnabled() then return end

	self:ToggleState()
end

local function InitializeCallback()
	TI:Initialize()
end

E:RegisterModule(TI:GetName(), InitializeCallback)
