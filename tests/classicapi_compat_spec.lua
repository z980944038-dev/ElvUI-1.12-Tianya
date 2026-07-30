local source = "!Compatibility/api/classicAPI.lua"

local function clearMocks()
	CLASSIC_API_VERSION = nil
	ElvUIClassicAPI = nil
	UnitGUID = nil
	FocusUnit = nil
	ClearFocus = nil
	C_NamePlate = nil
	C_Item = nil
	C_UnitAuras = nil
	C_Timer = nil
	UnitAura = nil
end

local function loadCompat()
	local chunk, message = loadfile(source)
	assert(chunk, message)
	chunk()
	return ElvUIClassicAPI
end

local manifest = assert(io.open("!Compatibility/api/api.xml", "r"))
local manifestContents = manifest:read("*a")
manifest:close()
assert(string.find(manifestContents, '<Script file="classicAPI.lua"/>', 1, true), "compatibility manifest must load ClassicAPI detection")

clearMocks()
local fallback = loadCompat()
assert(fallback ~= nil, "compatibility descriptor must always exist")
assert(fallback.available == false, "stock 1.12 must use the fallback path")
assert(fallback.version == 0, "missing ClassicAPI must report version zero")
assert(fallback:Has("focus") == false, "missing capabilities must be false")
assert(ClassicAPICompat == nil, "compatibility state must use an ElvUI-prefixed global")

clearMocks()
UnitGUID = function() end
local shimmed = loadCompat()
assert(shimmed.available == true, "compatible shims must be usable without version metadata")
assert(shimmed.installed == false, "versionless shims must not claim that ClassicAPI is installed")
assert(shimmed:Has("unitGUID") == true, "versionless capabilities must remain available")

clearMocks()
CLASSIC_API_VERSION = 10203
UnitGUID = function() end
FocusUnit = function() end
ClearFocus = function() end
C_NamePlate = {GetNamePlateForUnit = function() end}
C_Item = {GetItemInfo = function() end}
C_UnitAuras = {GetAuraDataByIndex = function(unit, index, filter)
	assert(unit == "target" and index == 2 and filter == "HARMFUL", "UnitAura must forward its arguments")
	return {
		name = "Test Aura",
		rank = "Rank 1",
		icon = "Interface\\Icons\\Test",
		applications = 3,
		dispelName = "Magic",
		duration = 12,
		expirationTime = 42,
		sourceUnit = "player",
		isStealable = true,
		shouldConsolidate = false,
		spellId = 123,
	}
end}
C_Timer = {After = function() end}

local enhanced = loadCompat()
assert(enhanced.available == true, "ClassicAPI must be detected")
assert(enhanced.installed == true, "versioned ClassicAPI must be reported as installed")
assert(enhanced.version == 10203, "ClassicAPI version must be preserved")
assert(enhanced:Has("unitGUID") == true, "UnitGUID capability must be detected")
assert(enhanced:Has("focus") == true, "focus capability must require both functions")
assert(enhanced:Has("nameplates") == true, "nameplate capability must be detected")
assert(enhanced:Has("items") == true, "item capability must be detected")
assert(enhanced:Has("auras") == true, "aura capability must be detected")
assert(enhanced:Has("timers") == true, "timer capability must be detected")
assert(enhanced:Has("unknown") == false, "unknown capabilities must be false")

local name, rank, icon, count, dispelType, duration, expirationTime, sourceUnit, isStealable, shouldConsolidate, spellID = UnitAura("target", 2, "HARMFUL")
assert(name == "Test Aura" and rank == "Rank 1" and icon == "Interface\\Icons\\Test", "UnitAura identity fields must match WotLK ordering")
assert(count == 3 and dispelType == "Magic" and duration == 12 and expirationTime == 42, "UnitAura timing fields must match WotLK ordering")
assert(sourceUnit == "player" and isStealable == true and shouldConsolidate == false and spellID == 123, "UnitAura trailing fields must match WotLK ordering")

clearMocks()
print("classicapi compatibility tests passed")
