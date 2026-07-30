-- Read a flushed !DebugTools SavedVariables file outside the game.
-- Usage: lua read-debugtools-errors.lua "...\\SavedVariables\\!DebugTools.lua"

local path = arg and arg[1]
local summaryOnly = arg and arg[2] == "--summary"
if not path or path == "" then
	error("SavedVariables path is required")
end

DebugToolsErrorHistory = {}
DebugToolsErrorState = {}

local chunk, message = loadfile(path)
if not chunk then error(message) end
chunk()

local getn = table.getn
local tinsert = table.insert
local format = string.format

local function PrimaryMessage(message)
	message = tostring(message or "")
	local newline = string.find(message, "\n", 1, true)
	return newline and string.sub(message, 1, newline - 1) or message
end

local function MergeHistory(history)
	local merged = {}
	local normalized = {}
	for i = 1, getn(history) do
		local entry = history[i]
		local key = PrimaryMessage(entry.message)
		local current = merged[key]
		if current then
			current.count = (current.count or 1) + (entry.count or 1)
			if tostring(entry.first or "") < tostring(current.first or "") then current.first = entry.first end
			if tostring(entry.last or "") > tostring(current.last or "") then
				current.last = entry.last
				current.message = entry.message
				current.stack = entry.stack
			end
		else
			merged[key] = entry
			tinsert(normalized, entry)
		end
	end
	return normalized
end

DebugToolsErrorHistory = MergeHistory(DebugToolsErrorHistory)

print("DebugTools Lua Error Export")
print("Source: " .. path)
print("Last updated: " .. tostring(DebugToolsErrorState.lastUpdated or "?"))
print("Session started: " .. tostring(DebugToolsErrorState.sessionStarted or "?"))
print("Session events: " .. tostring(DebugToolsErrorState.sessionEvents or 0))
print("Total events: " .. tostring(DebugToolsErrorState.totalEvents or 0))
print("Unique errors: " .. getn(DebugToolsErrorHistory))

for i = 1, getn(DebugToolsErrorHistory) do
	local entry = DebugToolsErrorHistory[i]
	print("")
	print(format("===== Error %d | count=%d | first=%s | last=%s =====", i, entry.count or 1, entry.first or "?", entry.last or "?"))
	if summaryOnly then
		local message = entry.message or ""
		local newline = string.find(message, "\n", 1, true)
		print(newline and string.sub(message, 1, newline - 1) or message)
	else
		print(entry.message or "")
		print(entry.stack or "")
	end
end

if getn(DebugToolsErrorHistory) == 0 then
	print("")
	print("No recorded Lua errors.")
end
