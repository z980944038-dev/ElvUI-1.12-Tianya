-- Persistent Lua error history and export helpers for Vanilla 1.12.

local getn = table.getn
local tinsert = table.insert
local tremove = table.remove
local tconcat = table.concat
local format = string.format

local MAX_ERRORS = 200
if type(DebugToolsErrorHistory) ~= "table" then
	DebugToolsErrorHistory = {}
end
if type(DebugToolsErrorState) ~= "table" then
	DebugToolsErrorState = {}
end

DebugToolsErrorState.version = 2
DebugToolsErrorState.sessionStarted = date("%Y-%m-%d %H:%M:%S")
DebugToolsErrorState.sessionEvents = 0
DebugToolsErrorState.lastUpdated = DebugToolsErrorState.lastUpdated or ""

local function PrimaryMessage(message)
	message = tostring(message or "")
	local newline = string.find(message, "\n", 1, true)
	return newline and string.sub(message, 1, newline - 1) or message
end

local function ErrorKey(message)
	return PrimaryMessage(message)
end

local function MergeExistingHistory()
	local merged = {}
	local normalized = {}

	for i = 1, getn(DebugToolsErrorHistory) do
		local entry = DebugToolsErrorHistory[i]
		if type(entry) == "table" then
			local key = ErrorKey(entry.message)
			local current = merged[key]
			if current then
				current.count = (current.count or 1) + (entry.count or 1)
				if tostring(entry.first or "") < tostring(current.first or "") then
					current.first = entry.first
				end
				if tostring(entry.last or "") > tostring(current.last or "") then
					current.last = entry.last
					current.message = entry.message
					current.stack = entry.stack
				end
			else
				entry.key = key
				merged[key] = entry
				tinsert(normalized, entry)
			end
		end
	end

	DebugToolsErrorHistory = normalized
end

MergeExistingHistory()

local function StoreError(message, stack)
	message = tostring(message or "")
	stack = tostring(stack or "")
	local now = date("%Y-%m-%d %H:%M:%S")

	DebugToolsErrorState.totalEvents = (DebugToolsErrorState.totalEvents or 0) + 1
	DebugToolsErrorState.sessionEvents = (DebugToolsErrorState.sessionEvents or 0) + 1
	DebugToolsErrorState.lastUpdated = now
	DebugToolsErrorState.lastMessage = message

	local key = ErrorKey(message)
	local entry
	for i = 1, getn(DebugToolsErrorHistory) do
		if DebugToolsErrorHistory[i].key == key then
			entry = DebugToolsErrorHistory[i]
			break
		end
	end

	if entry then
		entry.count = (entry.count or 1) + 1
		entry.last = now
		return
	end

	entry = {
		key = key,
		message = message,
		stack = stack,
		count = 1,
		first = now,
		last = now,
	}
	tinsert(DebugToolsErrorHistory, entry)
	while getn(DebugToolsErrorHistory) > MAX_ERRORS do
		tremove(DebugToolsErrorHistory, 1)
	end
end

local recordingError
local function RecordError(message, stack)
	if recordingError then return end
	recordingError = true
	pcall(StoreError, message, stack)
	recordingError = nil
end

function DebugTools_GetErrorExport()
	local output = {}
	tinsert(output, "DebugTools Lua Error Export")
	tinsert(output, "Generated: " .. date("%Y-%m-%d %H:%M:%S"))
	tinsert(output, "Unique errors: " .. getn(DebugToolsErrorHistory))
	tinsert(output, "Session started: " .. tostring(DebugToolsErrorState.sessionStarted or "?"))
	tinsert(output, "Session events: " .. tostring(DebugToolsErrorState.sessionEvents or 0))
	tinsert(output, "Total events: " .. tostring(DebugToolsErrorState.totalEvents or 0))
	tinsert(output, "")

	for i = 1, getn(DebugToolsErrorHistory) do
		local entry = DebugToolsErrorHistory[i]
		tinsert(output, format("===== Error %d | count=%d | first=%s | last=%s =====", i, entry.count or 1, entry.first or "?", entry.last or "?"))
		tinsert(output, entry.message or "")
		tinsert(output, entry.stack or "")
		tinsert(output, "")
	end

	if getn(DebugToolsErrorHistory) == 0 then
		tinsert(output, "No recorded Lua errors.")
	end

	return tconcat(output, "\n")
end

function DebugTools_ShowErrorExport()
	if not ScriptErrorsFrame then return end
	ScriptErrorsFrame:Show()
	if ScriptErrorsFrameScrollFrameText then
		local text = DebugTools_GetErrorExport()
		ScriptErrorsFrameScrollFrameText:SetText(text)
		ScriptErrorsFrameScrollFrameText:SetFocus()
		ScriptErrorsFrameScrollFrameText:HighlightText(0, 0)
	end
end

function DebugTools_ClearErrorHistory()
	DebugToolsErrorHistory = {}
	DebugToolsErrorState.totalEvents = 0
	DebugToolsErrorState.sessionEvents = 0
	DebugToolsErrorState.lastUpdated = date("%Y-%m-%d %H:%M:%S")
	DebugToolsErrorState.lastMessage = nil
	if DEFAULT_CHAT_FRAME then
		DEFAULT_CHAT_FRAME:AddMessage("DebugTools: error history cleared. Use /reload to save it to disk.")
	end
end

local originalOnError = ScriptErrorsFrame_OnError
function ScriptErrorsFrame_OnError(message, keepHidden)
	local stack = debugstack and debugstack(4) or ""
	RecordError(message, stack)
	if originalOnError then
		return originalOnError(message, keepHidden)
	end
end

SLASH_DEBUGTOOLERRORS1 = "/luaerrors"
SLASH_DEBUGTOOLERRORS2 = "/errorlog"
SlashCmdList["DEBUGTOOLERRORS"] = function(message)
	message = string.lower(message or "")
	if message == "clear" then
		DebugTools_ClearErrorHistory()
	else
		DebugTools_ShowErrorExport()
	end
end

local exportButton = CreateFrame("Button", "DebugToolsExportAllButton", ScriptErrorsFrame, "UIPanelButtonTemplate")
exportButton:SetWidth(90)
exportButton:SetHeight(24)
exportButton:SetText("全部错误")
exportButton:SetScript("OnClick", DebugTools_ShowErrorExport)

local clearButton = CreateFrame("Button", "DebugToolsClearHistoryButton", ScriptErrorsFrame, "UIPanelButtonTemplate")
clearButton:SetWidth(70)
clearButton:SetHeight(24)
clearButton:SetText("清空记录")
clearButton:SetScript("OnClick", DebugTools_ClearErrorHistory)

local function SetFramePoint(frame, point, relativeTo, relativePoint, x, y)
	if not frame then return end
	frame:ClearAllPoints()
	frame:SetPoint(point, relativeTo, relativePoint, x, y)
end

local function LayoutErrorFrame()
	if not ScriptErrorsFrame then return end

	ScriptErrorsFrame:SetWidth(540)
	ScriptErrorsFrame:SetHeight(330)

	if ScriptErrorsFrameScrollFrame then
		ScriptErrorsFrameScrollFrame:SetWidth(495)
		ScriptErrorsFrameScrollFrame:SetHeight(230)
	end
	if ScriptErrorsFrameScrollFrameText then
		ScriptErrorsFrameScrollFrameText:SetWidth(495)
		ScriptErrorsFrameScrollFrameText:SetHeight(230)
		if ScriptErrorsFrameScrollFrameText.SetMaxLetters then
			ScriptErrorsFrameScrollFrameText:SetMaxLetters(65535)
		end
	end

	SetFramePoint(ScriptErrorsFrameReload, "BOTTOMLEFT", ScriptErrorsFrame, "BOTTOMLEFT", 12, 12)
	SetFramePoint(ScriptErrorsFramePrevious, "BOTTOM", ScriptErrorsFrame, "BOTTOM", -50, 8)
	SetFramePoint(ScriptErrorsFrameNext, "BOTTOM", ScriptErrorsFrame, "BOTTOM", 50, 8)
	SetFramePoint(ScriptErrorsFrameCloseButton, "BOTTOMRIGHT", ScriptErrorsFrame, "BOTTOMRIGHT", -12, 12)
	SetFramePoint(ScriptErrorsFrameIndexLabel, "BOTTOM", ScriptErrorsFrame, "BOTTOM", 0, 16)

	-- ElvUI adds First/Last after !DebugTools loads. Keep those and our history
	-- actions on a separate row so none of the six controls overlap.
	SetFramePoint(ScriptErrorsFrame.firstButton, "BOTTOM", ScriptErrorsFrame, "BOTTOM", -140, 44)
	SetFramePoint(exportButton, "BOTTOM", ScriptErrorsFrame, "BOTTOM", -48, 44)
	SetFramePoint(clearButton, "BOTTOM", ScriptErrorsFrame, "BOTTOM", 48, 44)
	SetFramePoint(ScriptErrorsFrame.lastButton, "BOTTOM", ScriptErrorsFrame, "BOTTOM", 140, 44)
end

if HookScript then
	HookScript(ScriptErrorsFrame, "OnShow", LayoutErrorFrame)
end

-- Reapply after ElvUI creates and skins its First/Last buttons.
local layoutWatcher = CreateFrame("Frame")
local layoutElapsed = 0
layoutWatcher:SetScript("OnUpdate", function()
	layoutElapsed = layoutElapsed + (arg1 or 0)
	if ScriptErrorsFrame.firstButton or layoutElapsed > 2 then
		LayoutErrorFrame()
		this:SetScript("OnUpdate", nil)
		this:Hide()
	end
end)

LayoutErrorFrame()
