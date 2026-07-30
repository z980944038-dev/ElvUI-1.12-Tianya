local E, L, V, P, G = unpack(ElvUI); --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local S = E:GetModule("Skins");

-- AtlasQuest v4.1.3

local function LoadSkin()
	if not E.private.addOnSkins.AtlasQuest then return end
	if not AtlasQuestFrame then return end

	local buttons = {
		"STORYbutton",
		"OPTIONbutton",
		"CLOSEbutton3",
		"AQOptionCloseButton",
	}

	local checkBoxes = {
		"AQACB", "AQHCB", "AQFinishedQuest", "AQAutoshowOption",
		"AQLEFTOption", "AQRIGHTOption", "AQColourOption",
		"AQCheckQuestlogButton", "AQAutoQueryOption",
		"AQNoQuerySpamOption", "AQCompareTooltipOption",
	}

	local closeButtons = {
		"CLOSEbutton",
		"CLOSEbutton2",
	}

	for _, name in ipairs(buttons) do
		local button = _G[name]
		if button then S:HandleButton(button) end
	end
	for _, name in ipairs(checkBoxes) do
		local checkBox = _G[name]
		if checkBox then S:HandleCheckBox(checkBox) end
	end
	for _, name in ipairs(closeButtons) do
		local closeButton = _G[name]
		if closeButton then S:HandleCloseButton(closeButton) end
	end

	E:StripTextures(AtlasQuestFrame)
	E:SetTemplate(AtlasQuestFrame, "Transparent")
	AtlasQuestFrame:ClearAllPoints()
	E:Point(AtlasQuestFrame, "BOTTOMRIGHT", AtlasFrame, "BOTTOMLEFT", 1, 0)

	if AQ_HordeTexture then AQ_HordeTexture:SetTexture("Interface\\TargetingFrame\\UI-PVP-HORDE") end
	if AQ_AllianceTexture then AQ_AllianceTexture:SetTexture("Interface\\TargetingFrame\\UI-PVP-ALLIANCE") end

	if AtlasMap then
		E:Size(AtlasQuestInsideFrame, AtlasMap:GetWidth(), AtlasMap:GetHeight())
	end

	if AtlasQuestOptionFrame then
		E:StripTextures(AtlasQuestOptionFrame)
		E:SetTemplate(AtlasQuestOptionFrame, "Transparent")
	end

	if CLOSEbutton then
		CLOSEbutton:ClearAllPoints()
		E:Point(CLOSEbutton, "TOPLEFT", AtlasQuestFrame, "TOPLEFT", 4, -4)
		E:Size(CLOSEbutton, 32)
	end

	if CLOSEbutton2 then E:Size(CLOSEbutton2, 32) end

	if AtlasQuestTooltip then
		E:StripTextures(AtlasQuestTooltip)
		E:CreateBackdrop(AtlasQuestTooltip, "Transparent")
	end

	for i = 1, 6 do
		local icon = _G["AtlasQuestItemframe"..i.."_Icon"]
		if icon then icon:SetTexCoord(unpack(E.TexCoords)) end
	end

	AQ_AtlasOrAlphamap = function()
		if AtlasFrame and AtlasFrame:IsVisible() then
			AtlasORAlphaMap = "Atlas"
			AtlasQuestFrame:SetParent(AtlasFrame)

			if AQ_ShownSide == "Right" then
				AtlasQuestFrame:ClearAllPoints()
				E:Point(AtlasQuestFrame, "BOTTOMLEFT", AtlasFrame, "BOTTOMRIGHT", -1, 0)
			else
				AtlasQuestFrame:ClearAllPoints()
				E:Point(AtlasQuestFrame, "BOTTOMRIGHT", AtlasFrame, "BOTTOMLEFT", 1, 0)
			end

			AtlasQuestInsideFrame:SetParent(AtlasFrame)
			AtlasQuestInsideFrame:ClearAllPoints()
			E:Point(AtlasQuestInsideFrame, "TOPLEFT", "AtlasFrame", 18, -84)
		elseif AlphaMapFrame and AlphaMapFrame:IsVisible() then
			AtlasORAlphaMap = "AlphaMap"
			AtlasQuestFrame:SetParent(AlphaMapFrame)

			if AQ_ShownSide == "Right" then
				AtlasQuestFrame:ClearAllPoints()
				E:Point(AtlasQuestFrame, "TOP", "AlphaMapFrame", 400, -107)
			else
				AtlasQuestFrame:ClearAllPoints()
				E:Point(AtlasQuestFrame, "TOPLEFT", "AlphaMapFrame", -195, -107)
			end

			AtlasQuestInsideFrame:SetParent(AlphaMapFrame)
			AtlasQuestInsideFrame:ClearAllPoints()
			E:Point(AtlasQuestInsideFrame, "TOPLEFT", "AlphaMapFrame", 1, -108)
		end
	end
end

S:AddCallbackForAddon("AtlasQuest", "AtlasQuest", LoadSkin)
