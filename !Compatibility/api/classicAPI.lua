-- ClassicAPI is optional. Keep all detection in one place so ElvUI modules can
-- enable enhanced 1.12 features without scattering DLL/version checks.
local apiVersion = type(CLASSIC_API_VERSION) == "number" and CLASSIC_API_VERSION or 0

local capabilities = {
	unitGUID = type(UnitGUID) == "function",
	focus = type(FocusUnit) == "function" and type(ClearFocus) == "function",
	nameplates = type(C_NamePlate) == "table" and type(C_NamePlate.GetNamePlateForUnit) == "function",
	items = type(C_Item) == "table" and type(C_Item.GetItemInfo) == "function",
	auras = type(C_UnitAuras) == "table" and type(C_UnitAuras.GetAuraDataByIndex) == "function",
	timers = type(C_Timer) == "table" and type(C_Timer.After) == "function",
}

local hasCapabilities = capabilities.unitGUID or capabilities.focus or capabilities.nameplates
	or capabilities.items or capabilities.auras or capabilities.timers

local descriptor = {
	installed = apiVersion > 0,
	available = apiVersion > 0 or hasCapabilities,
	version = apiVersion,
	capabilities = capabilities,
}

-- Present ClassicAPI's table-style aura data through the positional UnitAura
-- contract used by the WotLK ElvUI codebase. The older compatibility shim only
-- returned texture/count and placed them in the wrong result positions.
if capabilities.auras then
	function UnitAura(unit, index, filter)
		local aura = C_UnitAuras.GetAuraDataByIndex(unit, index, filter)
		if not aura then return end

		return aura.name,
			aura.rank or "",
			aura.icon,
			aura.applications or 0,
			aura.dispelName,
			aura.duration or 0,
			aura.expirationTime or 0,
			aura.sourceUnit,
			aura.isStealable,
			aura.shouldConsolidate,
			aura.spellId
	end
end

function descriptor:Has(capability)
	return self.capabilities[capability] == true
end

ElvUIClassicAPI = descriptor
