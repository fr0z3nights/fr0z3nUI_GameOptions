local _, ns = ...

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount

-- NOTE (FGO): Do NOT reference legacy standalone addons (e.g., HearthZone / global fHZ).
-- This addon’s logic should use the current FGO-integrated modules and SavedVariables (AutoGame_*).

-- Macro helpers (non-UI). Split out of Hearth module.

local PREFIX = "|cff00ccff[FGO]|r "
local function Print(msg)
    print(PREFIX .. tostring(msg or ""))
end

-- Forward declaration: Food/Drink state is initialized later, but debug helpers
-- and early functions need a stable local upvalue.
local FoodDrink

local function InCombat()
    return InCombatLockdown and InCombatLockdown() or false
end

local function GetHearthDB()
    if ns and ns.Hearth and type(ns.Hearth.EnsureInit) == "function" then
        return ns.Hearth.EnsureInit()
    end

    -- Fallback (should not normally happen): mimic Hearth module storage.
    _G.AutoGame_UI = _G.AutoGame_UI or {}
    local root = _G.AutoGame_UI
    root.hearth = root.hearth or {}
    root.hearth.window = root.hearth.window or { tab = "hearth", macroPerChar = false }
    return root.hearth, ""
end

local function GetFoodDrinkDebugEnabled()
    local db = GetHearthDB()
    db.window = db.window or {}
    return db.window.foodDrinkDebug and true or false
end

local function SetFoodDrinkDebugEnabled(on)
    local db = GetHearthDB()
    db.window = db.window or {}
    db.window.foodDrinkDebug = on and true or false
    return db.window.foodDrinkDebug and true or false
end

-- "Place" mute: silences the action bar pickup/putdown SFX. Account-wide and enabled by default.
local PLACE_MUTE_SOUND_IDS = { 567524, 567489 }

local function ApplyPlaceMuteSounds(on)
    for _, id in ipairs(PLACE_MUTE_SOUND_IDS) do
        if on and type(MuteSoundFile) == "function" then
            pcall(MuteSoundFile, id)
        elseif (not on) and type(UnmuteSoundFile) == "function" then
            pcall(UnmuteSoundFile, id)
        end
    end
end

local function GetPlaceMuteDB()
    _G.AutoGame_Acc = _G.AutoGame_Acc or {}
    _G.AutoGame_Acc.macro = _G.AutoGame_Acc.macro or {}
    return _G.AutoGame_Acc.macro
end

local function GetPlaceMuteEnabled()
    local db = GetPlaceMuteDB()
    if db.placeMute == nil then
        db.placeMute = true
    end
    return db.placeMute and true or false
end

local function SetPlaceMuteEnabled(on)
    local db = GetPlaceMuteDB()
    db.placeMute = on and true or false
    ApplyPlaceMuteSounds(db.placeMute)
    return db.placeMute
end

local function FormatItemShort(itemID)
    local id = tonumber(itemID) or 0
    if id <= 0 then
        return "none"
    end
    local link = (type(GetItemInfo) == "function") and select(2, GetItemInfo(id)) or nil
    return link or ("item:" .. tostring(id))
end

local function FoodDrinkDbg(msg)
    if not GetFoodDrinkDebugEnabled() then
        return
    end
    local now = (type(GetTime) == "function") and (GetTime() or 0) or 0
    local lastT = tonumber(FoodDrink.dbgLastAt) or 0
    local lastM = FoodDrink.dbgLastMsg
    msg = tostring(msg or "")
    if msg ~= "" and msg == lastM and (now - lastT) < 1.25 then
        return
    end
    FoodDrink.dbgLastAt = now
    FoodDrink.dbgLastMsg = msg
    Print("FoodDbg: " .. msg)
end

local function GetMacroPerCharSetting()
    local db = GetHearthDB()
    local w = (db and db.window) or {}
    return w.macroPerChar and true or false
end

local function SetMacroPerCharSetting(perChar)
    local db = GetHearthDB()
    db.window = db.window or {}
    db.window.macroPerChar = perChar and true or false
end

local MAX_MACRO_CHARS = 255

local BUILTIN_SHOWTOOLTIP_NAME = "#showtooltip (25)"
-- 25 chars including the newline when injected: '#showtooltip item:0000000' (24) + '\n' (1)
-- The 'item:0000000' token is intended to be replaced by the first /use'd item in the macro.
local BUILTIN_SHOWTOOLTIP_TEXT = "#showtooltip item:0000000"
local BUILTIN_SAFARI_NAME = "Safari Hat"
local BUILTIN_SAFARI_TEXT = "/cancelaura Safari Hat"

local function EnsureOptionalEntryAt(opt, name, text, index)
    if type(opt) ~= "table" then
        return
    end

    opt.entries = opt.entries or {}
    local entries = opt.entries

    local foundIndex
    for i = 1, #entries do
        local e = entries[i]
        if type(e) == "table" and e.name == name then
            foundIndex = i
            break
        end
    end

    if foundIndex then
        entries[foundIndex].text = text
        if type(index) == "number" and index >= 1 and index <= #entries and foundIndex ~= index then
            local e = table.remove(entries, foundIndex)
            table.insert(entries, index, e)
        end
        return
    end

    local newEntry = { name = name, text = text }
    if type(index) == "number" and index >= 1 and index <= (#entries + 1) then
        table.insert(entries, index, newEntry)
    else
        entries[#entries + 1] = newEntry
    end
end

local function GetMacroOptionalDB()
    local db = GetHearthDB()
    db.window = db.window or {}
    db.window.optionalMacro = db.window.optionalMacro or {}
    local opt = db.window.optionalMacro

    local DEFAULT_ICON = 134400 -- INV_Misc_QuestionMark

    -- Migration from older schema.
    if opt.entries == nil then
        opt.entries = {}
    end
    if opt.selected == nil then
        opt.selected = {}
    end

    if opt.icon == nil then
        opt.icon = DEFAULT_ICON
    end

    if opt.enabled ~= nil or opt.cancelSafariHat ~= nil or opt.custom ~= nil then
        local hadEnabled = opt.enabled and true or false
        if opt.cancelSafariHat then
            opt.entries[#opt.entries + 1] = { name = BUILTIN_SAFARI_NAME, text = BUILTIN_SAFARI_TEXT }
            if hadEnabled then opt.selected[BUILTIN_SAFARI_NAME] = true end
        end
        if type(opt.custom) == "string" and opt.custom ~= "" then
            opt.entries[#opt.entries + 1] = { name = "Custom", text = opt.custom }
            if hadEnabled then opt.selected["Custom"] = true end
        end
        opt.enabled = nil
        opt.cancelSafariHat = nil
        opt.custom = nil
    end

    -- Ensure built-ins exist and appear first.
    EnsureOptionalEntryAt(opt, BUILTIN_SHOWTOOLTIP_NAME, BUILTIN_SHOWTOOLTIP_TEXT, 1)
    EnsureOptionalEntryAt(opt, BUILTIN_SAFARI_NAME, BUILTIN_SAFARI_TEXT, 2)

    return opt
end

local function NormalizeMacroIcon(icon)
    if type(icon) == "number" and icon > 0 then
        return icon
    end
    if type(icon) == "string" and icon ~= "" then
        return icon
    end

    local opt = GetMacroOptionalDB()
    local fallback = (opt and opt.icon) or 134400
    if type(fallback) == "number" and fallback > 0 then
        return fallback
    end
    if type(fallback) == "string" and fallback ~= "" then
        return fallback
    end
    return 134400
end

local function GetDefaultMacroIcon()
    local opt = GetMacroOptionalDB()
    return NormalizeMacroIcon(opt and opt.icon)
end

local function SetDefaultMacroIcon(icon)
    local opt = GetMacroOptionalDB()
    opt.icon = NormalizeMacroIcon(icon)
    return opt.icon
end

local function SplitLines(s)
    local out = {}
    if type(s) ~= "string" or s == "" then
        return out
    end
    s = s:gsub("\r\n", "\n"):gsub("\r", "\n")
    for line in s:gmatch("[^\n]+") do
        local trimmed = tostring(line):gsub("^%s+", ""):gsub("%s+$", "")
        if trimmed ~= "" then
            out[#out + 1] = trimmed
        end
    end
    return out
end

local function NormalizeName(name)
    name = tostring(name or "")
    name = name:gsub("^%s+", ""):gsub("%s+$", "")
    return name
end

local function AddOrUpdateOptionalEntry(name, text)
    local opt = GetMacroOptionalDB()
    name = NormalizeName(name)
    if name == "" then
        return false, "Missing name"
    end
    text = tostring(text or "")

    local entries = opt.entries or {}
    for i = 1, #entries do
        local e = entries[i]
        if type(e) == "table" and e.name == name then
            e.text = text
            return true
        end
    end

    entries[#entries + 1] = { name = name, text = text }
    opt.entries = entries
    return true
end

local function ToggleOptionalEntry(name)
    local opt = GetMacroOptionalDB()
    name = NormalizeName(name)
    if name == "" then
        return
    end
    opt.selected = opt.selected or {}
    opt.selected[name] = not (opt.selected[name] and true or false)
end

local function IsOptionalEntrySelected(name)
    local opt = GetMacroOptionalDB()
    name = NormalizeName(name)
    return (opt.selected and opt.selected[name]) and true or false
end

local function GetOptionalEntries()
    local opt = GetMacroOptionalDB()
    return opt.entries or {}
end

local function GetOptionalEntryText(name)
    local opt = GetMacroOptionalDB()
    name = NormalizeName(name)
    if name == "" then
        return ""
    end

    local entries = opt.entries or {}
    for i = 1, #entries do
        local e = entries[i]
        if type(e) == "table" and e.name == name then
            return tostring(e.text or "")
        end
    end
    return ""
end

local function DeleteOptionalEntry(name)
    local opt = GetMacroOptionalDB()
    name = NormalizeName(name)
    if name == "" then
        return false, "Missing name"
    end
    if name == BUILTIN_SHOWTOOLTIP_NAME or name == BUILTIN_SAFARI_NAME then
        return false, "Cannot delete built-in"
    end

    local entries = opt.entries or {}
    for i = 1, #entries do
        local e = entries[i]
        if type(e) == "table" and e.name == name then
            table.remove(entries, i)
            opt.entries = entries
            if opt.selected then
                opt.selected[name] = nil
            end
            return true
        end
    end
    return false, "Not found"
end

local function ClearOptionalSelections()
    local opt = GetMacroOptionalDB()
    opt.selected = {}
end

local function GetOptionalMacroLines()
    local opt = GetMacroOptionalDB()
    local lines = {}

    local entries = opt.entries or {}
    local selected = opt.selected or {}
    for i = 1, #entries do
        local e = entries[i]
        local name = type(e) == "table" and e.name or nil
        local text = type(e) == "table" and e.text or nil
        if name and selected[name] then
            local entryLines = SplitLines(text)
            for j = 1, #entryLines do
                lines[#lines + 1] = entryLines[j]
            end
        end
    end

    return lines
end

local function FindFirstUseItemID(body)
    if type(body) ~= "string" then
        return nil
    end
    body = body:gsub("\r\n", "\n"):gsub("\r", "\n")
    local id = body:match("/use[^\n]*item:(%d+)")
    return tonumber(id)
end

local function ReplaceShowtooltipItemPlaceholder(body)
    if type(body) ~= "string" or body == "" then
        return body
    end

    -- Only act on a showtooltip line that uses an all-zero item placeholder.
    if not body:match("^#showtooltip%s+item:0+") then
        return body
    end

    local firstUseID = FindFirstUseItemID(body)
    if not firstUseID then
        return body
    end

    local lines = {}
    body = body:gsub("\r\n", "\n"):gsub("\r", "\n")
    for line in body:gmatch("[^\n]*\n?") do
        if line == "" then break end
        local ln = line:gsub("\n$", "")
        if ln:match("^#showtooltip%s+item:0+") then
            ln = ln:gsub("item:0+", "item:" .. tostring(firstUseID), 1)
        end
        lines[#lines + 1] = ln
    end
    return table.concat(lines, "\n")
end

local function FinalizeMacroBody(body)
    -- Keep placeholder during counting; replace only when writing.
    return ReplaceShowtooltipItemPlaceholder(body)
end

local function ApplyOptionalLines(body)
    if type(body) ~= "string" or body == "" then
        return body
    end

    body = body:gsub("\r\n", "\n"):gsub("\r", "\n")

    local lines = GetOptionalMacroLines()
    if #lines == 0 then
        return body
    end

    local tooltipLine
    local otherLines = {}
    for i = 1, #lines do
        local ln = lines[i]
        if not tooltipLine and type(ln) == "string" and ln:match("^#showtooltip") then
            tooltipLine = ln
        else
            otherLines[#otherLines + 1] = ln
        end
    end

    if tooltipLine then
        local first, rest = body:match("^(#[^\n]*showtooltip[^\n]*)(\n.*)$")
        if first then
            body = tooltipLine .. (rest or "")
        else
            body = tooltipLine .. "\n" .. body
        end
    end

    if #otherLines == 0 then
        return body
    end

    local first, rest = body:match("^(#[^\n]*showtooltip[^\n]*)(\n.*)$")
    if first then
        return first .. "\n" .. table.concat(otherLines, "\n") .. (rest or "")
    end

    return table.concat(otherLines, "\n") .. "\n" .. body
end

local function MacroWithinLimit(body)
    if type(body) ~= "string" then
        return false, "Invalid macro"
    end
    if #body > MAX_MACRO_CHARS then
        return false, "Macro too long"
    end
    return true
end

local function EnsureMacro(name, body, perCharacter, icon)
    if InCombat() then
        return false, "Can't create macros in combat"
    end
    if not (GetMacroIndexByName and CreateMacro and EditMacro) then
        return false, "Macro API unavailable"
    end
    if type(body) ~= "string" or body == "" then
        return false, "Empty macro body"
    end

    body = ApplyOptionalLines(body)
    local okLen, whyLen = MacroWithinLimit(body)
    if not okLen then
        return false, whyLen or "Macro too long"
    end

    body = FinalizeMacroBody(body)
    okLen, whyLen = MacroWithinLimit(body)
    if not okLen then
        return false, whyLen or "Macro too long"
    end

    local idx = GetMacroIndexByName(name)
    if idx and idx > 0 then
        EditMacro(idx, name, nil, body)
        ClearOptionalSelections()
        return true
    end

    local iconTexture = NormalizeMacroIcon(icon)
    local created = CreateMacro(name, iconTexture, body, perCharacter and true or false)
    if created then
        ClearOptionalSelections()
        return true
    end

    return false, "CreateMacro failed (macro limit?)"
end

local function CreateOrUpdateNamedMacro(name, body, perCharacter, icon)
    if InCombat() then
        Print("Can't create macros in combat.")
        return
    end
    if type(GetMacroIndexByName) ~= "function" or type(CreateMacro) ~= "function" then
        Print("Macro API unavailable.")
        return
    end
    if type(body) ~= "string" or body == "" then
        Print("Nothing to write for macro '" .. tostring(name) .. "'.")
        return
    end

    body = ApplyOptionalLines(body)
    local okLen, whyLen = MacroWithinLimit(body)
    if not okLen then
        Print("Macro too long (" .. tostring(#body) .. "/" .. tostring(MAX_MACRO_CHARS) .. "). Remove optional lines.")
        return
    end

    body = FinalizeMacroBody(body)
    okLen, whyLen = MacroWithinLimit(body)
    if not okLen then
        Print("Macro too long (" .. tostring(#body) .. "/" .. tostring(MAX_MACRO_CHARS) .. "). Remove optional lines.")
        return
    end

    local idx = GetMacroIndexByName(name)
    if idx and idx > 0 then
        if type(EditMacro) == "function" then
            EditMacro(idx, name, NormalizeMacroIcon(icon), body)
            ClearOptionalSelections()
            Print("Updated macro '" .. tostring(name) .. "'.")
        else
            Print("Macro '" .. tostring(name) .. "' already exists.")
        end
        return
    end

    if perCharacter == nil then
        perCharacter = GetMacroPerCharSetting()
    end

    local ok = CreateMacro(name, NormalizeMacroIcon(icon), body, perCharacter and true or false)
    if ok then
        ClearOptionalSelections()
        Print("Created macro '" .. tostring(name) .. "'.")
    else
        Print("Could not create macro '" .. tostring(name) .. "' (macro slots full?).")
    end
end

local function CreateOrUpdateNamedMacro_NoOptional(name, body, perCharacter, icon)
    if InCombat() then
        return
    end
    if type(GetMacroIndexByName) ~= "function" or type(CreateMacro) ~= "function" then
        Print("Macro API unavailable.")
        return
    end
    if type(body) ~= "string" or body == "" then
        Print("Nothing to write for macro '" .. tostring(name) .. "'.")
        return
    end

    local function NormalizeBodyForCompare(s)
        if type(s) ~= "string" then
            return ""
        end
        s = s:gsub("\r", "")
        s = s:gsub("%s+$", "")
        return s
    end

    local okLen, whyLen = MacroWithinLimit(body)
    if not okLen then
        Print("Macro too long (" .. tostring(#body) .. "/" .. tostring(MAX_MACRO_CHARS) .. ").")
        return
    end

    local idx = GetMacroIndexByName(name)
    if idx and idx > 0 then
        if type(EditMacro) == "function" then
            local existingBody = nil
            if type(GetMacroInfo) == "function" then
                local ok, _, _, b = pcall(GetMacroInfo, idx)
                if ok then
                    existingBody = b
                end
            end

            if NormalizeBodyForCompare(existingBody) == NormalizeBodyForCompare(body) then
                return "unchanged"
            end

            local okEdit = pcall(EditMacro, idx, name, NormalizeMacroIcon(icon), body)
            return okEdit and "edited" or nil
        end
        return
    end

    if perCharacter == nil then
        perCharacter = GetMacroPerCharSetting()
    end

    local ok = CreateMacro(name, NormalizeMacroIcon(icon), body, perCharacter and true or false)
    if ok then
        return "created"
    else
        Print("Could not create macro '" .. tostring(name) .. "' (macro slots full?).")
    end
end

local function GetMacroBindText(macroName)
    if not (GetBindingKey and macroName) then return "" end
    local k1, k2 = GetBindingKey("MACRO " .. macroName)
    if k1 and k2 then return k1 .. ", " .. k2 end
    return k1 or k2 or ""
end

local function SetMacroBinding(macroName, key)
    if not (SetBindingMacro and SaveBindings and GetCurrentBindingSet) then
        return false, "Binding API unavailable"
    end

    if key == nil or key == "" then
        return false, "No key"
    end

    if key == "LeftButton" or key == "RightButton" or key == "MiddleButton" then
        return false, "Mouse buttons not supported here"
    end

    SetBindingMacro(key, macroName)
    SaveBindings(GetCurrentBindingSet())
    return true
end

-- Macro bodies
local function MacroBody_HS_Garrison()
    return table.concat({
        "/fgo hs garrison",
        "/use item:110560",
    }, "\n")
end

local function MacroBody_HS_Dalaran()
    return table.concat({
        "/fgo hs dalaran",
        "/use item:140192",
    }, "\n")
end

local function MacroBody_HS_Whistle()
    return table.concat({
        "/fgo hs whistle",
        "/use item:141605",
        "/use item:205255",
    }, "\n")
end

local function MacroBody_HS_Delve()
    return table.concat({
        "/fgo hs delve",
        "/use item:230850",
    }, "\n")
end

local function MacroBody_HS_Dornogal()
    return table.concat({
        "/fgo hs dornogal",
        "/use item:243056",
    }, "\n")
end

local function MacroBody_HS_Arcantina()
    return table.concat({
        "/fgo hs arcantina",
        "/use item:253629",
    }, "\n")
end

local function MacroBody_InstanceIO()
    return table.concat({
        "/run LFGTeleport(IsInLFGDungeon())",
        "/run LFGTeleport(IsInLFGDungeon())",
        "/run print(\"Attempting Dungeon Teleport\")",
    }, "\n")
end

local function MacroBody_InstanceReset()
    return "/script ResetInstances();"
end

local function MacroBody_Rez()
    return table.concat({
        "/use Ancestral Spirit",
        "/cast Redemption",
        "/cast Resurrection",
        "/cast Resuscitate",
        "/cast Return",
        "/cast Revive",
        "/cast Raise Ally",
    }, "\n")
end

local function MacroBody_RezCombat()
    return table.concat({
        "/cast Rebirth",
        "/cast Intercession",
        "/cast Raise Ally",
    }, "\n")
end

local function MacroBody_ScriptErrors()
    return "/fgo scripterrors"
end

-- ====================================
-- Food/Drink macros (DrinkBot-style, minimal)
-- ====================================

local FOOD_DRINK_SCAN_COOLDOWN_SEC = 1.0
local FOOD_DRINK_SCAN_MIN_DELAY_SEC = 0.10
local FOOD_DRINK_RETRY_MAX_ATTEMPTS = 8
local FOOD_DRINK_RETRY_INITIAL_DELAY_SEC = 0.50
local FOOD_DRINK_RETRY_MAX_DELAY_SEC = 3.00
local FOOD_DRINK_STARTUP_MAX_ATTEMPTS = 12
local FOOD_DRINK_STARTUP_INTERVAL_SEC = 1.00
local FOOD_DRINK_BAG_OPEN_COOLDOWN_SEC = 300

local FOOD_MACRO_NAME = "FGO Food"
local DRINK_MACRO_NAME = "FGO Drink"

-- Earthen cannot eat or drink; their racial Quiet Contemplation replaces both.
local EARTHEN_QUIET_CONTEMPLATION_SPELL_ID = 461063

local function IsEarthenPlayer()
    if type(UnitRace) ~= "function" then
        return false
    end
    local _, raceFile = UnitRace("player")
    return raceFile == "EarthenDwarf"
end

local function GetQuietContemplationSpellName()
    local name
    if C_Spell and C_Spell.GetSpellName then
        name = C_Spell.GetSpellName(EARTHEN_QUIET_CONTEMPLATION_SPELL_ID)
    elseif type(GetSpellInfo) == "function" then
        name = GetSpellInfo(EARTHEN_QUIET_CONTEMPLATION_SPELL_ID)
    end
    return name or "Quiet Contemplation"
end

local CLASS_CONSUMABLE = (Enum and Enum.ItemClass and Enum.ItemClass.Consumable) or 0
local SUB_FOOD = (Enum and Enum.ItemConsumableSubclass and Enum.ItemConsumableSubclass.Food) or nil
local SUB_DRINK = (Enum and Enum.ItemConsumableSubclass and Enum.ItemConsumableSubclass.Drink) or nil
local SUB_FOOD_DRINK = (Enum and Enum.ItemConsumableSubclass and Enum.ItemConsumableSubclass.FoodAndDrink) or 5
local foodDrinkSubclassIDs = { [SUB_FOOD_DRINK] = true }
do
    if Enum and Enum.ItemConsumableSubclass then
        local S = Enum.ItemConsumableSubclass
        if S.Food then foodDrinkSubclassIDs[S.Food] = true end
        if S.Drink then foodDrinkSubclassIDs[S.Drink] = true end
    end
end

local function GetHighestPlayerBagIndex()
    local highest = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4
    if REAGENTBAG_CONTAINER and REAGENTBAG_CONTAINER > highest then
        highest = REAGENTBAG_CONTAINER
    end
    return highest
end

local function GetFoodDrinkDB()
    local db = GetHearthDB()
    db.window = db.window or {}
    db.window.foodDrink = db.window.foodDrink or {}
    local fd = db.window.foodDrink
    if fd.preferConjured == nil then
        fd.preferConjured = true
    end
    return fd
end

local function GetPreferConjured()
    local fd = GetFoodDrinkDB()
    return fd.preferConjured and true or false
end

local function SetPreferConjured(on)
    local fd = GetFoodDrinkDB()
    fd.preferConjured = on and true or false
end

FoodDrink = {
    pendingBags = {},
    itemsPending = {},
    itemInfoRequestAt = {},
    tooltipCache = {},
    lastScanAt = 0,
    scanTimerArmed = false,
    scanPending = false,
    needsRewrite = false,
    percentRatesDirty = false,
    createdFood = false,
    createdDrink = false,
    lastFoodID = 0,
    lastDrinkID = 0,

    lastBagScan = { anySlots = false, anyItems = false, at = 0 },
    lastBagOpenRefreshAt = 0,
    lastPick = {},
    retryAttempts = 0,
    retryTimerArmed = false,
}

local function RequestLoadItemDataByID_Throttled(itemID)
    if not (C_Item and C_Item.RequestLoadItemDataByID) then
        return
    end

    itemID = tonumber(itemID)
    if not itemID or itemID <= 0 then
        return
    end

    FoodDrink.itemsPending[itemID] = true

    local now = GetTime()
    local last = FoodDrink.itemInfoRequestAt[itemID] or 0
    if (now - last) < 0.20 then
        return
    end
    FoodDrink.itemInfoRequestAt[itemID] = now
    pcall(C_Item.RequestLoadItemDataByID, itemID)
end

local function IsFoodDrinkActive()
    if FoodDrink.createdFood or FoodDrink.createdDrink then
        return true
    end
    if type(GetMacroIndexByName) == "function" then
        if (GetMacroIndexByName(FOOD_MACRO_NAME) or 0) > 0 then
            return true
        end
        if (GetMacroIndexByName(DRINK_MACRO_NAME) or 0) > 0 then
            return true
        end
    end
    return false
end

local function HasPendingItemData()
    return next(FoodDrink.itemsPending) ~= nil
end

local ScheduleFoodDrinkRetry

local function StrNum(s)
    if not s then return 0 end
    s = tostring(s)
    s = s:gsub("%s", "")
    s = s:gsub("[^%d,%.]", "")
    local hasComma = s:find(",", 1, true) ~= nil
    local hasDot = s:find(".", 1, true) ~= nil

    if hasComma and hasDot then
        local lastComma = s:match(".*(),")
        local lastDot = s:match(".*()%." )
        if (lastComma or 0) > (lastDot or 0) then
            s = s:gsub("%.", "")
            s = s:gsub(",", ".")
        else
            s = s:gsub(",", "")
        end
    elseif hasComma then
        local nCommas = select(2, s:gsub(",", ""))
        if nCommas == 1 then
            local pre, post = s:match("^(%d+),(%d+)$")
            if post and #post <= 2 then
                s = pre .. "." .. post
            else
                s = s:gsub(",", "")
            end
        else
            s = s:gsub(",", "")
        end
    elseif hasDot then
        local nDots = select(2, s:gsub("%.", ""))
        if nDots > 1 then
            s = s:gsub("%.", "")
        end
    end

    return tonumber(s) or 0
end

local scanTip
local function EnsureScanTip()
    if scanTip then return scanTip end
    scanTip = CreateFrame("GameTooltip", "FGOFoodDrinkScanTip", UIParent, "GameTooltipTemplate")
    scanTip:SetOwner(UIParent, "ANCHOR_NONE")
    return scanTip
end

local function GetTooltipLinesByItemID(itemID)
    local lines = {}

    local function SurfaceArgsSafe(x)
        if TooltipUtil and TooltipUtil.SurfaceArgs then
            TooltipUtil.SurfaceArgs(x)
        end
    end
    local data = C_TooltipInfo and C_TooltipInfo.GetItemByID and C_TooltipInfo.GetItemByID(itemID)
    if data and data.lines then
        SurfaceArgsSafe(data)
        for i = 1, #data.lines do
            local line = data.lines[i]
            SurfaceArgsSafe(line)
            if line.leftText and line.leftText ~= "" then
                lines[#lines + 1] = line.leftText
            end
            if line.rightText and line.rightText ~= "" then
                lines[#lines + 1] = line.rightText
            end
        end
        -- Sometimes C_TooltipInfo yields an object but with no surfaced text yet.
        -- Fall back to the GameTooltip scan path in that case.
        if #lines > 0 then
            return lines
        end
    end

    local tip = EnsureScanTip()
    tip:ClearLines()
    tip:SetItemByID(itemID)
    tip:Show()

    for i = 1, 30 do
        local fs = _G["FGOFoodDrinkScanTipTextLeft" .. i]
        if fs then
            local t = fs:GetText()
            if t and t ~= "" then
                lines[#lines + 1] = t
            end
        end
    end

    tip:Hide()
    return lines
end

local function IsFoodDrinkSubclass(subID, subclassName)
    if subID and foodDrinkSubclassIDs[subID] then
        return true
    end
    if subclassName and _G.ITEM_SUBCLASS_CONSUMABLE_FOOD_AND_DRINK and subclassName == _G.ITEM_SUBCLASS_CONSUMABLE_FOOD_AND_DRINK then
        return true
    end
    return false
end

local function GetFoodDrinkFlags(subID, subclassName)
    -- Returns: isFood, isDrink
    if subID ~= nil then
        if subID == SUB_FOOD_DRINK then
            return true, true
        end
        if SUB_FOOD and subID == SUB_FOOD then
            return true, false
        end
        if SUB_DRINK and subID == SUB_DRINK then
            return false, true
        end
    end

    if subclassName and subclassName ~= "" then
        if _G.ITEM_SUBCLASS_CONSUMABLE_FOOD_AND_DRINK and subclassName == _G.ITEM_SUBCLASS_CONSUMABLE_FOOD_AND_DRINK then
            return true, true
        end
        if _G.ITEM_SUBCLASS_CONSUMABLE_FOOD and subclassName == _G.ITEM_SUBCLASS_CONSUMABLE_FOOD then
            return true, false
        end
        if _G.ITEM_SUBCLASS_CONSUMABLE_DRINK and subclassName == _G.ITEM_SUBCLASS_CONSUMABLE_DRINK then
            return false, true
        end
    end

    -- Conservative fallback: if we only know it's in the broader "food/drink" bucket,
    -- treat it as eligible for both so we don't regress on localized clients.
    if IsFoodDrinkSubclass(subID, subclassName) then
        return true, true
    end

    return false, false
end

local function GetItemClassSubclassReq(itemID)
    local name, link, quality, iLevel, reqLevel, className, subclassName,
          maxStack, equipLoc, icon, sellPrice, classID, subclassID = GetItemInfo(itemID)

    if classID and subclassID then
        return classID, subclassID, reqLevel or 0, subclassName
    end

    local _, _, _, _, _, iclass, isub = C_Item.GetItemInfoInstant(itemID)
    if iclass and isub then
        local _, _, _, _, req, _, subName = GetItemInfo(itemID)
        return iclass, isub, req or 0, subName
    end

    return nil, nil, 0, nil
end

local function IsConjuredItem(itemID, tooltipLines)
    if C_Item and C_Item.IsConjuredItem then
        local ok, v = pcall(C_Item.IsConjuredItem, itemID)
        if ok and v ~= nil then
            return v and true or false
        end
    end

    if type(tooltipLines) == "table" then
        for i = 1, #tooltipLines do
            local t = tostring(tooltipLines[i] or "")
            if t ~= "" and t:lower():find("conjured", 1, true) then
                return true
            end
        end
    end

    return false
end

local function GetMaxPercentRate(text, maxValue)
    if not text or text == "" or not maxValue or maxValue <= 0 then
        return 0, nil
    end
    local bestRate = 0
    local bestSec = nil
    for percentText, secText in text:gmatch("(%d+)%s*%%%D+(%d+)") do
        local pct = tonumber(percentText)
        local sec = tonumber(secText)
        if pct and sec and sec > 0 then
            local rate = (maxValue * (pct / 100)) / sec
            if rate > bestRate then
                bestRate = rate
                bestSec = sec
            end
        end
    end
    return bestRate, bestSec
end

local function ParseFoodDrinkRates(itemID)
    local lines = GetTooltipLinesByItemID(itemID)
    if not lines or #lines == 0 then
        -- Treat missing tooltip text as pending item data; request a load and retry later.
        RequestLoadItemDataByID_Throttled(itemID)
        return nil
    end

    local hpMax = UnitHealthMax("player") or 0

    -- Percent-based tooltips can say "100% Mana" even on classes/specs that don't use mana.
    -- Using powerType=0 would yield mpMax=0 and cause those items to be ignored.
    -- Prefer the player's active power type max; fall back to any non-zero power max.
    local mpMax = 0
    do
        local pt = nil
        if UnitPowerType then
            local ok, p = pcall(UnitPowerType, "player")
            if ok then
                pt = p
            end
        end
        if UnitPowerMax and pt ~= nil then
            mpMax = UnitPowerMax("player", pt) or 0
        end
        if mpMax <= 0 and UnitPowerMax then
            for p = 0, 10 do
                local v = UnitPowerMax("player", p) or 0
                if v and v > mpMax then
                    mpMax = v
                end
            end
        end
    end
    local kwHealth = tostring(_G.HEALTH or "health"):lower()
    local kwMana = tostring(_G.MANA or "mana"):lower()

    local st = {
        hRate = 0,
        mRate = 0,
        isPercent = false,
        percentDuration = nil,
        lastSec = nil,
        lines = lines,
        parsedLines = #lines,
    }

    local function isSecondsToken(x)
        local n = tonumber(x)
        return n and n > 0 and n <= 120 and n or nil
    end

    local function parseLine(text)
        if not text or text == "" then return end
        local tl = tostring(text):lower()

        -- Percent-based parsing (best-effort, enUS-ish but generally robust)
        if tl:find("%%") then
            local percentHealthRate, secH = GetMaxPercentRate(tl, hpMax)
            local percentManaRate, secM = GetMaxPercentRate(tl, mpMax)

            -- Some modern tooltips are per-second percent restores, e.g.:
            -- "Restores 6% of your maximum health every second over 20 sec."
            -- Treat as a per-second rate (do NOT divide by the duration).
            do
                local pctH, durH = tl:match("(%d+)%s*%%%D+" .. kwHealth .. "%D+every%s+second%D+over%D+(%d+)")
                if pctH and durH then
                    local pct = tonumber(pctH)
                    local dur = tonumber(durH)
                    if pct and pct > 0 and dur and dur > 0 then
                        percentHealthRate = math.max(percentHealthRate, (hpMax * (pct / 100)))
                        secH = dur
                    end
                end

                local pctM, durM = tl:match("(%d+)%s*%%%D+" .. kwMana .. "%D+every%s+second%D+over%D+(%d+)")
                if pctM and durM then
                    local pct = tonumber(pctM)
                    local dur = tonumber(durM)
                    if pct and pct > 0 and dur and dur > 0 then
                        percentManaRate = math.max(percentManaRate, (mpMax * (pct / 100)))
                        secM = dur
                    end
                end
            end

            local sawH = percentHealthRate > 0 and tl:find(kwHealth, 1, true) ~= nil
            local sawM = percentManaRate > 0 and tl:find(kwMana, 1, true) ~= nil
            if sawH then
                st.hRate = math.max(st.hRate, percentHealthRate)
                st.isPercent = true
                st.percentDuration = secH or st.percentDuration
            end
            if sawM then
                st.mRate = math.max(st.mRate, percentManaRate)
                st.isPercent = true
                st.percentDuration = secM or st.percentDuration
            end
        end

        -- Track a seconds token for continuation lines.
        do
            local s = isSecondsToken(tl:match("over%s+(%d+)%s*sec"))
                or isSecondsToken(tl:match("over%s+(%d+)%s*seconds"))
                or isSecondsToken(tl:match("over%s+(%d+)%s"))
                or isSecondsToken(tl:match("(%d+)%s*sec"))
                or isSecondsToken(tl:match("(%d+)%s*seconds"))
            if s then
                st.lastSec = s
            end
        end

        -- Generic parsing using a detected duration.
        -- This intentionally does not depend on a specific "Restores" vs "restore" token.
        if st.lastSec and st.lastSec > 0 and not tl:find("%", 1, true) then
            local sec = st.lastSec

            -- "... X health and Y mana ..."
            local h, m = tl:match("(%d[%d,%.]*)%s+.-" .. kwHealth .. ".-and%s+(%d[%d,%.]*)%s+.-" .. kwMana)
            if not (h and m) then
                -- Sometimes the tooltip reverses the order.
                m, h = tl:match("(%d[%d,%.]*)%s+.-" .. kwMana .. ".-and%s+(%d[%d,%.]*)%s+.-" .. kwHealth)
            end
            if h and m then
                local hv = StrNum(h)
                local mv = StrNum(m)
                if hv > 0 then st.hRate = math.max(st.hRate, hv / sec) end
                if mv > 0 then st.mRate = math.max(st.mRate, mv / sec) end
                return
            end

            -- "... X health and mana ..." (single amount applies to both)
            local both = tl:match("(%d[%d,%.]*)%s+.-" .. kwHealth .. "%s+and%s+" .. kwMana)
            if both then
                local v = StrNum(both)
                if v > 0 then
                    st.hRate = math.max(st.hRate, v / sec)
                    st.mRate = math.max(st.mRate, v / sec)
                end
                return
            end
        end

        -- EnUS restore patterns.
        -- "Restores X health and Y mana over Z sec"
        local a1, a2, s = tl:match("restores?%s+(%d[%d,%.]*)%s+.-" .. kwHealth .. ".-and%s+(%d[%d,%.]*)%s+.-" .. kwMana .. ".-over%s+(%d+)")
        if not (a1 and a2 and s) then
            -- Some tooltips reverse order.
            a1, a2, s = tl:match("restores?%s+(%d[%d,%.]*)%s+.-" .. kwMana .. ".-and%s+(%d[%d,%.]*)%s+.-" .. kwHealth .. ".-over%s+(%d+)")
            if a1 and a2 and s then
                -- swap into health,mana order
                a1, a2 = a2, a1
            end
        end
        if a1 and a2 and s then
            local sec = isSecondsToken(s)
            if sec then
                local h = StrNum(a1)
                local m = StrNum(a2)
                if h > 0 then st.hRate = math.max(st.hRate, h / sec) end
                if m > 0 then st.mRate = math.max(st.mRate, m / sec) end
            end
            return
        end

        -- "Restores X health over Z sec" / "Restores X mana over Z sec"
        local one, s2 = tl:match("restores?%s+(%d[%d,%.]*)%s+.-" .. kwHealth .. ".-over%s+(%d+)")
        if one and s2 then
            local sec = isSecondsToken(s2)
            if sec then
                local h = StrNum(one)
                if h > 0 then st.hRate = math.max(st.hRate, h / sec) end
            end
            return
        end

        one, s2 = tl:match("restores?%s+(%d[%d,%.]*)%s+.-" .. kwMana .. ".-over%s+(%d+)")
        if one and s2 then
            local sec = isSecondsToken(s2)
            if sec then
                local m = StrNum(one)
                if m > 0 then st.mRate = math.max(st.mRate, m / sec) end
            end
            return
        end

        -- Sec-first patterns: "Over Z sec, restores X health and Y mana" (rare but happens in some strings)
        local sFirst, n1, n2 = tl:match("over%s+(%d+)%s*sec.-restores%s+(%d[%d,%.]*)%s+.-" .. kwHealth .. ".-and%s+(%d[%d,%.]*)%s+.-" .. kwMana)
        if sFirst and n1 and n2 then
            local sec = isSecondsToken(sFirst)
            if sec then
                local h = StrNum(n1)
                local m = StrNum(n2)
                if h > 0 then st.hRate = math.max(st.hRate, h / sec) end
                if m > 0 then st.mRate = math.max(st.mRate, m / sec) end
            end
            return
        end

        sFirst, n1 = tl:match("over%s+(%d+)%s*sec.-restores%s+(%d[%d,%.]*)%s+.-" .. kwHealth)
        if sFirst and n1 then
            local sec = isSecondsToken(sFirst)
            if sec then
                local h = StrNum(n1)
                if h > 0 then st.hRate = math.max(st.hRate, h / sec) end
            end
            return
        end

        sFirst, n1 = tl:match("over%s+(%d+)%s*sec.-restores%s+(%d[%d,%.]*)%s+.-" .. kwMana)
        if sFirst and n1 then
            local sec = isSecondsToken(sFirst)
            if sec then
                local m = StrNum(n1)
                if m > 0 then st.mRate = math.max(st.mRate, m / sec) end
            end
            return
        end

        -- Continuation fallback: line has a value and keyword, but no explicit seconds.
        if st.lastSec and st.lastSec > 0 then
            local v = tl:match("(%d[%d,%.]*)")
            if v and tl:find(kwHealth, 1, true) then
                local h = StrNum(v)
                if h > 0 then st.hRate = math.max(st.hRate, h / st.lastSec) end
                return
            end
            if v and tl:find(kwMana, 1, true) then
                local m = StrNum(v)
                if m > 0 then st.mRate = math.max(st.mRate, m / st.lastSec) end
                return
            end
        end
    end

    for i = 1, #lines do
        parseLine(lines[i])
    end
    if #lines > 1 then
        parseLine(table.concat(lines, " "))
    end

    -- If we got nothing useful and the tooltip is effectively empty, treat as pending item data.
    if st.hRate <= 0 and st.mRate <= 0 then
        local joined = table.concat(lines, " "):lower()
        -- At login, consumable tooltips are sometimes missing restore lines (only name/req lines).
        -- If we don't see any restore signal, request item data and retry later.
        local hasRestoreSignal = (joined:find("%", 1, true) ~= nil)
            or (joined:find("restore", 1, true) ~= nil)
            or (joined:find(kwHealth, 1, true) ~= nil)
            or (joined:find(kwMana, 1, true) ~= nil)
        local looksEmpty = (#joined <= 8) or (not hasRestoreSignal)
        if looksEmpty then
            RequestLoadItemDataByID_Throttled(itemID)
        end
    end

    return st
end

local function ClassifyFoodDrink(itemID)
    if not itemID then return nil end

    local classID, subID, req, subName = GetItemClassSubclassReq(itemID)
    if not classID then
        RequestLoadItemDataByID_Throttled(itemID)
        return nil
    end

    if classID ~= CLASS_CONSUMABLE or not IsFoodDrinkSubclass(subID, subName) then
        return nil
    end

    local isFood, isDrink = GetFoodDrinkFlags(subID, subName)

    local cached = FoodDrink.tooltipCache[itemID]
    if cached then
        if cached.isFood == nil or cached.isDrink == nil then
            cached.isFood = isFood and true or false
            cached.isDrink = isDrink and true or false
            FoodDrink.tooltipCache[itemID] = cached
        end
        if (tonumber(cached.hRate) or 0) <= 0 and (tonumber(cached.mRate) or 0) <= 0 then
            -- Recover from first-pass sparse tooltips: retry parse for cached unknown-rate entries.
            local st = ParseFoodDrinkRates(itemID)
            if st then
                cached.hRate = st.hRate or cached.hRate or 0
                cached.mRate = st.mRate or cached.mRate or 0
                cached.isPercent = st.isPercent and true or cached.isPercent
                cached.percentDuration = st.percentDuration or cached.percentDuration
                FoodDrink.tooltipCache[itemID] = cached
            end
        end
        if cached.isPercent and FoodDrink.percentRatesDirty then
            local st = ParseFoodDrinkRates(itemID)
            if st then
                cached.hRate = st.hRate or cached.hRate or 0
                cached.mRate = st.mRate or cached.mRate or 0
                cached.isPercent = st.isPercent and true or cached.isPercent
                cached.percentDuration = st.percentDuration or cached.percentDuration
                FoodDrink.tooltipCache[itemID] = cached
            end
        end
        return cached
    end

    local st = ParseFoodDrinkRates(itemID)
    if not st then return nil end

    local conjured = IsConjuredItem(itemID, st.lines)

    cached = {
        id = itemID,
        req = req or 0,
        hRate = st.hRate or 0,
        mRate = st.mRate or 0,
        isPercent = st.isPercent and true or false,
        percentDuration = st.percentDuration,
        conjured = conjured,
        isFood = isFood and true or false,
        isDrink = isDrink and true or false,
    }
    FoodDrink.tooltipCache[itemID] = cached
    return cached
end

local function PickBestFromBags(kind)
    local bestID = 0
    local bestScore = 0
    local lvl = UnitLevel("player") or 1
    local preferConjured = GetPreferConjured()

    local stats = {
        at = (type(GetTime) == "function") and (GetTime() or 0) or 0,
        kind = tostring(kind or ""),
        bagMax = GetHighestPlayerBagIndex(),
        slots = 0,
        items = 0,
        foodDrinkItems = 0,
        usableFoodDrinkItems = 0,
        pendingItemData = HasPendingItemData() and true or false,
    }

    local getNumSlots = (C_Container and C_Container.GetContainerNumSlots) or _G.GetContainerNumSlots
    local getItemInfo = (C_Container and C_Container.GetContainerItemInfo)

    for bag = 0, GetHighestPlayerBagIndex() do
        local n = getNumSlots and (getNumSlots(bag) or 0) or 0
        if n and n > 0 then
            FoodDrink.lastBagScan.anySlots = true
        end
        for slot = 1, n do
            stats.slots = stats.slots + 1
            local info = getItemInfo and getItemInfo(bag, slot) or nil
            local id = (info and info.itemID) or ((type(_G.GetContainerItemID) == "function") and _G.GetContainerItemID(bag, slot)) or nil
            if id then
                FoodDrink.lastBagScan.anyItems = true
                stats.items = stats.items + 1
                local qty = tonumber(info and info.stackCount) or 0
                if qty <= 0 and type(GetItemCount) == "function" then
                    local okCount, c = pcall(GetItemCount, id, false)
                    qty = (okCount and tonumber(c)) or 0
                end
                if qty and qty > 0 then
                    -- Track whether we even *recognize* food/drink items.
                    do
                        local classID, subID, req, subName = GetItemClassSubclassReq(id)
                        if classID == CLASS_CONSUMABLE and IsFoodDrinkSubclass(subID, subName) then
                            stats.foodDrinkItems = stats.foodDrinkItems + 1
                            if (tonumber(req) or 0) <= lvl then
                                stats.usableFoodDrinkItems = stats.usableFoodDrinkItems + 1
                            end
                        end
                    end

                    local e = ClassifyFoodDrink(id)
                    if e and (e.req or 0) <= lvl then
                        local eligible = true
                        local hRate = tonumber(e.hRate) or 0
                        local mRate = tonumber(e.mRate) or 0

                        -- Base eligibility: correct category match.
                        -- Do not require parsed rates here so pure food/drink still work when
                        -- tooltip data is late or sparse; score fallback handles ranking.
                        if kind == "food" and (not e.isFood) then
                            eligible = false
                        end
                        if kind == "drink" and (not e.isDrink) then
                            eligible = false
                        end

                        -- Guard against dual-bucket items being picked for the wrong macro.
                        -- If an item is classified as both food/drink and we have parsed a signal,
                        -- prefer matching side. If neither side parsed yet, keep it eligible as fallback.
                        if eligible and e.isFood and e.isDrink then
                            if kind == "food" then
                                if hRate <= 0 and mRate > 0 then
                                    eligible = false
                                end
                            elseif kind == "drink" then
                                if mRate <= 0 and hRate > 0 then
                                    eligible = false
                                end
                            end
                        end

                        if eligible then
                            local rate = (kind == "food") and (e.hRate or 0) or (e.mRate or 0)
                            -- Fallback: if tooltip parsing yields 0, still pick the highest-tier usable item.
                            -- Keep this score tiny so real parsed rates always win.
                            local score = tonumber(rate) or 0
                            if score <= 0 then
                                -- NOTE: Many foods/drinks have reqLevel=0; ensure a non-zero score so we can still pick.
                                score = ((tonumber(e.req) or 0) + 1) * 0.0001
                            end
                            -- Prefer pure-category items over dual food/drink items.
                            -- Give a large bonus to pure matches so a mana drink that is also flagged
                            -- as food won't outscore a real food candidate.
                            do
                                local bonus = 0
                                if kind == "food" then
                                    if e.isFood and not e.isDrink then
                                        bonus = 1e9
                                    elseif e.isFood and e.isDrink then
                                        bonus = 1e3
                                    end
                                elseif kind == "drink" then
                                    if e.isDrink and not e.isFood then
                                        bonus = 1e9
                                    elseif e.isDrink and e.isFood then
                                        bonus = 1e3
                                    end
                                end
                                score = score + bonus
                            end
                            if score > 0 then
                                if preferConjured and e.conjured then
                                    -- Absolute priority when enabled.
                                    score = score + 1e12
                                end
                                if score > bestScore or (score == bestScore and id < bestID) then
                                    bestScore = score
                                    bestID = id
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    FoodDrink.lastPick = FoodDrink.lastPick or {}
    FoodDrink.lastPick[kind] = stats

    return bestID
end

local function BuildUseItemMacroBody(itemID, includeHealthstoneCombat, includeConjureRightClick)
    itemID = tonumber(itemID) or 0
    if itemID <= 0 then
        return "#showtooltip\n"
    end

    local out = "#showtooltip item:" .. tostring(itemID) .. "\n"
    if includeHealthstoneCombat then
        -- Healthstone (item:5512): combat fallback when available.
        out = out .. "/use [combat] item:5512\n"
    end
    out = out .. "/use [btn:1] item:" .. tostring(itemID) .. "\n"

    if includeConjureRightClick then
        -- Right-click conjure fallback (guarded so non-mages don't spam errors).
        out = out .. "/cast [btn:2,known:Conjure Refreshment] Conjure Refreshment\n"
        out = out .. "/cast [btn:2,known:Conjure Water] Conjure Water\n"
        out = out .. "/cast [btn:2,known:Conjure Food] Conjure Food\n"
    end
    return out
end

local function BuildEarthenMacroBody(includeHealthstoneCombat)
    local spellName = GetQuietContemplationSpellName()
    local out = "#showtooltip " .. spellName .. "\n"
    if includeHealthstoneCombat then
        -- Healthstone (item:5512): combat fallback when available.
        out = out .. "/use [combat] item:5512\n"
    end
    out = out .. "/cast [btn:1] " .. spellName .. "\n"
    return out
end

local function UpdateFoodDrinkMacros(forceRewrite, allowCreateFood, allowCreateDrink, reason)
    if not (GetMacroIndexByName and CreateMacro and EditMacro) then
        return false, "Macro API unavailable"
    end

    if InCombat() then
        FoodDrink.needsRewrite = true
        FoodDrinkDbg("deferred (combat)" .. (reason and ("; reason=" .. tostring(reason)) or ""))
        return false, "in-combat"
    end

    -- Earthen: cast Quiet Contemplation instead of using food/drink items.
    if IsEarthenPlayer() then
        local foodIdx = (GetMacroIndexByName(FOOD_MACRO_NAME) or 0)
        local drinkIdx = (GetMacroIndexByName(DRINK_MACRO_NAME) or 0)

        local blocked = false
        local wroteFood = false
        local wroteDrink = false

        if allowCreateFood or FoodDrink.createdFood or foodIdx > 0 then
            local res = CreateOrUpdateNamedMacro_NoOptional(FOOD_MACRO_NAME, BuildEarthenMacroBody(true), GetMacroPerCharSetting(), GetDefaultMacroIcon())
            if res then
                wroteFood = (res ~= "unchanged")
            else
                blocked = true
            end
        end

        if allowCreateDrink or FoodDrink.createdDrink or drinkIdx > 0 then
            local res = CreateOrUpdateNamedMacro_NoOptional(DRINK_MACRO_NAME, BuildEarthenMacroBody(false), GetMacroPerCharSetting(), GetDefaultMacroIcon())
            if res then
                wroteDrink = (res ~= "unchanged")
            else
                blocked = true
            end
        end

        FoodDrink.needsRewrite = blocked
        if blocked then
            ScheduleFoodDrinkRetry("earthen macro blocked")
            return false, "earthen macro blocked"
        end

        FoodDrink.retryAttempts = 0
        FoodDrink.retryTimerArmed = false

        if wroteFood or wroteDrink then
            FoodDrinkDbg("updated Earthen macros (Quiet Contemplation)" .. (reason and ("; reason=" .. tostring(reason)) or ""))
        end
        return true
    end

    FoodDrink.lastBagScan.anySlots = false
    FoodDrink.lastBagScan.anyItems = false
    FoodDrink.lastBagScan.at = GetTime()

    local bestFood = tonumber(PickBestFromBags("food")) or 0
    local bestDrink = tonumber(PickBestFromBags("drink")) or 0

    FoodDrinkDbg("best food=" .. FormatItemShort(bestFood) .. ", drink=" .. FormatItemShort(bestDrink))

    -- Reset percent-derived dirty flag after a pass that re-classifies candidates.
    FoodDrink.percentRatesDirty = false

    local foodIdx = (GetMacroIndexByName(FOOD_MACRO_NAME) or 0)
    local drinkIdx = (GetMacroIndexByName(DRINK_MACRO_NAME) or 0)

    local blocked = false
    local wroteFood = false
    local wroteDrink = false

    -- Always compare against the actual macro body (CreateOrUpdateNamedMacro_NoOptional is a
    -- no-op when unchanged) rather than a cached last-written ID, which can go stale.
    if allowCreateFood or FoodDrink.createdFood or foodIdx > 0 then
        if bestFood > 0 then
            local res = CreateOrUpdateNamedMacro_NoOptional(FOOD_MACRO_NAME, BuildUseItemMacroBody(bestFood, true, true), GetMacroPerCharSetting(), GetDefaultMacroIcon())
            if res then
                FoodDrink.lastFoodID = bestFood
                wroteFood = (res ~= "unchanged")
            else
                blocked = true
            end
        elseif (tonumber(FoodDrink.lastFoodID) or 0) ~= 0 or foodIdx == 0 then
            -- Never overwrite an existing macro with the placeholder body.
            -- Defer until bags/tooltips are ready and we can pick a real item.
            blocked = true
        end
    end

    if allowCreateDrink or FoodDrink.createdDrink or drinkIdx > 0 then
        if bestDrink > 0 then
            local res = CreateOrUpdateNamedMacro_NoOptional(DRINK_MACRO_NAME, BuildUseItemMacroBody(bestDrink, false, true), GetMacroPerCharSetting(), GetDefaultMacroIcon())
            if res then
                FoodDrink.lastDrinkID = bestDrink
                wroteDrink = (res ~= "unchanged")
            else
                blocked = true
            end
        elseif (tonumber(FoodDrink.lastDrinkID) or 0) ~= 0 or drinkIdx == 0 then
            blocked = true
        end
    end

    FoodDrink.needsRewrite = blocked
    if blocked then
        if not FoodDrink.lastBagScan.anySlots then
            FoodDrinkDbg("blocked: bags not ready" .. (reason and ("; reason=" .. tostring(reason)) or ""))
            ScheduleFoodDrinkRetry("bags not ready")
            return false, "bags not ready"
        end
        if HasPendingItemData() then
            FoodDrinkDbg("blocked: item data pending" .. (reason and ("; reason=" .. tostring(reason)) or ""))
            ScheduleFoodDrinkRetry("item data pending")
            return false, "item data pending"
        end
        local foodStats = FoodDrink.lastPick.food or {}
        local drinkStats = FoodDrink.lastPick.drink or {}
        FoodDrinkDbg("blocked: no valid food/drink"
            .. "; items=" .. tostring(foodStats.items or 0)
            .. "; recognized=" .. tostring(foodStats.foodDrinkItems or 0)
            .. "; usable=" .. tostring(foodStats.usableFoodDrinkItems or 0)
            .. "; drink-recognized=" .. tostring(drinkStats.foodDrinkItems or 0)
            .. (reason and ("; reason=" .. tostring(reason)) or ""))
        ScheduleFoodDrinkRetry("no food/drink candidate")
        return false, "no food/drink candidate"
    end

    FoodDrink.retryAttempts = 0
    FoodDrink.retryTimerArmed = false

    if wroteFood or wroteDrink then
        local parts = {}
        if wroteFood then
            parts[#parts + 1] = "Food=" .. FormatItemShort(FoodDrink.lastFoodID)
        end
        if wroteDrink then
            parts[#parts + 1] = "Drink=" .. FormatItemShort(FoodDrink.lastDrinkID)
        end
        FoodDrinkDbg("updated " .. table.concat(parts, ", ") .. (reason and ("; reason=" .. tostring(reason)) or ""))
    end
    return true
end

local function RunFoodDrinkScan(forceRewrite, reason)
    FoodDrink.lastScanAt = GetTime()

    local active = (FoodDrink.createdFood or FoodDrink.createdDrink)
    if not active and type(GetMacroIndexByName) == "function" then
        active = ((GetMacroIndexByName(FOOD_MACRO_NAME) or 0) > 0) or ((GetMacroIndexByName(DRINK_MACRO_NAME) or 0) > 0)
    end

    if active then
        UpdateFoodDrinkMacros(forceRewrite, false, false, reason)
    end
end

local function RequestFoodDrinkScan(forceRewrite, reason)
    FoodDrink.scanPending = true
    local now = GetTime()
    local elapsed = now - (FoodDrink.lastScanAt or 0)

    if not FoodDrink.scanTimerArmed then
        if elapsed >= FOOD_DRINK_SCAN_COOLDOWN_SEC then
            FoodDrink.scanPending = false
            FoodDrinkDbg("scan now" .. (forceRewrite and " (force)" or "") .. (reason and ("; reason=" .. tostring(reason)) or ""))
            RunFoodDrinkScan(forceRewrite, reason)
            return
        end

        FoodDrink.scanTimerArmed = true
        local delay = math.max(FOOD_DRINK_SCAN_MIN_DELAY_SEC, FOOD_DRINK_SCAN_COOLDOWN_SEC - elapsed)
        C_Timer.After(delay, function()
            FoodDrink.scanTimerArmed = false
            if not FoodDrink.scanPending then return end
            FoodDrink.scanPending = false
            FoodDrinkDbg("scan (timer)" .. (forceRewrite and " (force)" or "") .. (reason and ("; reason=" .. tostring(reason)) or ""))
            RunFoodDrinkScan(forceRewrite, reason)
        end)
    end
end

local function StartFoodDrinkStartupChecks(reason)
    if FoodDrink.startupTimerArmed then
        return
    end

    FoodDrink.startupTimerArmed = true
    FoodDrink.startupAttempts = 0

    local function tick()
        FoodDrink.startupAttempts = (FoodDrink.startupAttempts or 0) + 1

        if IsFoodDrinkActive() then
            FoodDrink.startupTimerArmed = false
            RequestFoodDrinkScan(true, reason or "startup")
            return
        end

        if (FoodDrink.startupAttempts or 0) >= FOOD_DRINK_STARTUP_MAX_ATTEMPTS then
            FoodDrink.startupTimerArmed = false
            return
        end

        C_Timer.After(FOOD_DRINK_STARTUP_INTERVAL_SEC, tick)
    end

    C_Timer.After(FOOD_DRINK_SCAN_MIN_DELAY_SEC, tick)
end

ScheduleFoodDrinkRetry = function(_)
    if FoodDrink.retryTimerArmed then return end
    if (FoodDrink.retryAttempts or 0) >= FOOD_DRINK_RETRY_MAX_ATTEMPTS then return end
    if not IsFoodDrinkActive() then return end

    FoodDrink.retryAttempts = (FoodDrink.retryAttempts or 0) + 1
    FoodDrink.retryTimerArmed = true

    local delay = FOOD_DRINK_RETRY_INITIAL_DELAY_SEC * (FoodDrink.retryAttempts or 1)
    if delay > FOOD_DRINK_RETRY_MAX_DELAY_SEC then
        delay = FOOD_DRINK_RETRY_MAX_DELAY_SEC
    end

    C_Timer.After(delay, function()
        FoodDrink.retryTimerArmed = false
        if not IsFoodDrinkActive() then return end
        FoodDrinkDbg("retry firing (attempt " .. tostring(FoodDrink.retryAttempts or 0) .. ")")
        RequestFoodDrinkScan(true, "retry")
    end)
end

do
    -- MuteSoundFile/UnmuteSoundFile do not persist across sessions; reapply on login.
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_LOGIN")
    f:SetScript("OnEvent", function()
        ApplyPlaceMuteSounds(GetPlaceMuteEnabled())
    end)
end

do
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_LOGIN")
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:RegisterEvent("BAG_UPDATE")
    f:RegisterEvent("BAG_UPDATE_DELAYED")
    f:RegisterEvent("BAG_OPEN")
    f:RegisterEvent("UPDATE_MACROS")
    f:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    f:RegisterEvent("ITEM_DATA_LOAD_RESULT")
    f:RegisterEvent("ITEM_PUSH")
    f:RegisterEvent("MERCHANT_CLOSED")
    f:RegisterEvent("PLAYER_REGEN_ENABLED")
    f:RegisterEvent("PLAYER_LEVEL_UP")
    f:RegisterEvent("UNIT_MAXHEALTH")
    f:RegisterEvent("UNIT_MAXPOWER")

    f:SetScript("OnEvent", function(_, event, arg1, arg2)
        if event == "PLAYER_LOGIN" then
            -- Some clients load the macro list slightly after addon init; try a couple times.
            C_Timer.After(0.25, function()
                if IsFoodDrinkActive() then
                    RequestFoodDrinkScan(true, "player_login")
                end
            end)
            C_Timer.After(2.00, function()
                if IsFoodDrinkActive() then
                    RequestFoodDrinkScan(true, "player_login_followup")
                end
            end)
            StartFoodDrinkStartupChecks("player_login_startup")
            return
        end

        if event == "PLAYER_ENTERING_WORLD" then
            C_Timer.After(1.0, function()
                if IsFoodDrinkActive() then
                    RequestFoodDrinkScan(true, "enter_world")
                end
            end)

            -- One-shot follow-up scan: helps when bag/item tooltip data stabilizes a few seconds
            -- after login/zone load even though BAG_UPDATE events already fired.
            C_Timer.After(4.0, function()
                if IsFoodDrinkActive() then
                    RequestFoodDrinkScan(true, "enter_world_followup")
                end
            end)
            StartFoodDrinkStartupChecks("enter_world_startup")
            return
        end

        if event == "UPDATE_MACROS" then
            if IsFoodDrinkActive() then
                RequestFoodDrinkScan(true, "update_macros")

                -- Follow-up: catches cases where the macro list becomes available before bag/item data.
                C_Timer.After(1.0, function()
                    if IsFoodDrinkActive() then
                        RequestFoodDrinkScan(true, "update_macros_followup")
                    end
                end)
            end
            StartFoodDrinkStartupChecks("update_macros_startup")
            return
        end

        if event == "BAG_UPDATE" then
            if IsFoodDrinkActive() then
                RequestFoodDrinkScan(false, "bag_update")
            end
            return
        end

        if event == "BAG_UPDATE_DELAYED" then
            if IsFoodDrinkActive() then
                RequestFoodDrinkScan(false, "bag_update_delayed")
            end
            return
        end

        if event == "BAG_OPEN" then
            if IsFoodDrinkActive() then
                local now = (type(GetTime) == "function") and (GetTime() or 0) or 0
                local last = tonumber(FoodDrink.lastBagOpenRefreshAt) or 0
                if (now - last) >= FOOD_DRINK_BAG_OPEN_COOLDOWN_SEC then
                    FoodDrink.lastBagOpenRefreshAt = now
                    RequestFoodDrinkScan(true, "bag_open")
                else
                    FoodDrinkDbg("bag open cooldown")
                end
            end
            return
        end

        if event == "ITEM_PUSH" then
            if IsFoodDrinkActive() then
                RequestFoodDrinkScan(false, "item_push")
            end
            return
        end

        if event == "GET_ITEM_INFO_RECEIVED" then
            local itemID = arg1
            if itemID and FoodDrink.itemsPending[itemID] then
                FoodDrink.itemsPending[itemID] = nil
                FoodDrink.itemInfoRequestAt[itemID] = nil
                -- Force an update after new item info arrives.
                if IsFoodDrinkActive() then
                    RequestFoodDrinkScan(true, "item_info_received")
                end
            end
            return
        end

        if event == "ITEM_DATA_LOAD_RESULT" then
            local itemID, ok = arg1, arg2
            if ok and itemID and FoodDrink.itemsPending[itemID] then
                FoodDrink.itemsPending[itemID] = nil
                FoodDrink.itemInfoRequestAt[itemID] = nil
                if IsFoodDrinkActive() then
                    RequestFoodDrinkScan(true, "item_data_load_result")
                end
            end
            return
        end

        if event == "MERCHANT_CLOSED" then
            if IsFoodDrinkActive() then
                RequestFoodDrinkScan(false, "merchant_closed")
            end
            return
        end

        if event == "PLAYER_REGEN_ENABLED" then
            if FoodDrink.needsRewrite then
                FoodDrinkDbg("after-combat apply")
                UpdateFoodDrinkMacros(true, false, false, "after_combat")
            end
            return
        end

        if event == "PLAYER_LEVEL_UP" then
            if IsFoodDrinkActive() then
                RequestFoodDrinkScan(true, "level_up")
            end
            return
        end

        if event == "UNIT_MAXHEALTH" then
            local unit = arg1
            if unit == "player" and IsFoodDrinkActive() then
                -- Percent-based foods depend on max health.
                FoodDrink.percentRatesDirty = true
                RequestFoodDrinkScan(true, "max_health")
            end
            return
        end

        if event == "UNIT_MAXPOWER" then
            local unit, powerType = arg1, arg2
            if unit == "player" and (powerType == nil or powerType == "MANA" or powerType == 0) and IsFoodDrinkActive() then
                FoodDrink.percentRatesDirty = true
                RequestFoodDrinkScan(true, "max_power")
            end
            return
        end
    end)
end

ns.Macros = ns.Macros or {}
ns.Macros.Print = Print
ns.Macros.InCombat = InCombat
local function RegisterTeleportMacro(label, macroName, settingKey, apiPrefix, items, factionItems, loginOnly, options)
    local timer
    local pending = false
    local attempts = 0

    local function IsEnabled()
        return not _G.AutoGame_CharSettings or _G.AutoGame_CharSettings[settingKey] ~= false
    end

    local function CancelUpdate()
        if timer then timer:Cancel(); timer = nil end
        pending = false
    end

    local Update
    local function Retry(why)
        if attempts < 5 then
            timer = C_Timer.NewTimer(1, Update)
        else
            pending = false
            Print(label .. ": " .. why .. "; macro left unchanged.")
        end
    end

    Update = function()
        timer = nil
        if not IsEnabled() then pending = false; return end
        if InCombat() then return end
        attempts = attempts + 1
        local candidates = items or factionItems[UnitFactionGroup("player")]
        if not candidates then
            Retry("faction unavailable or unsupported")
            return
        end
        local getCount = (C_Item and C_Item.GetItemCount) or GetItemCount
        local getCooldown = (C_Item and C_Item.GetItemCooldown) or GetItemCooldown
        if not getCount or (not getCooldown and not (options and options.firstOwned)) then
            pending = false
            Print(label .. ": item count/cooldown API unavailable.")
            return
        end
        local bestID, bestRemaining
        local now = GetTime()
        for _, itemID in ipairs(candidates) do
            local count = getCount(itemID, false, false, false)
            if type(count) ~= "number" then
                Retry("item ownership data unavailable")
                return
            end
            if count > 0 then
                if options and options.firstOwned then
                    bestID = itemID
                    break
                end
                local start, duration, enabled = getCooldown(itemID)
                if type(start) ~= "number" or type(duration) ~= "number" or (enabled ~= 1 and enabled ~= true) then
                    Retry("cooldown data unavailable")
                    return
                end
                local remaining = math.max(0, start + duration - now)
                if not bestRemaining or remaining < bestRemaining then
                    bestID, bestRemaining = itemID, remaining
                end
            end
        end
        local body = "#showtooltip"
        if bestID then
            local item = "item:" .. tostring(bestID)
            if options and options.buildBody then
                body = options.buildBody(bestID)
            else
                body = "#showtooltip " .. item .. "\n/fgo gmtp\n/equip " .. item .. "\n/use " .. item
            end
        end
        pending = false
        local result = CreateOrUpdateNamedMacro_NoOptional(macroName, body, true, GetDefaultMacroIcon())
        if not result then
            Print(label .. ": could not create/update '" .. macroName .. "'. Check macro slots and macro API errors.")
            return
        end
        local index = GetMacroIndexByName(macroName)
        local _, _, writtenBody = GetMacroInfo(index)
        if (writtenBody or ""):gsub("%s+$", "") ~= body then
            Print(label .. ": macro verification failed; check '" .. macroName .. "' before use.")
        elseif result == "created" then
            Print("Created macro '" .. macroName .. "'.")
        end
    end

    local function RequestUpdate(delay)
        CancelUpdate()
        if not IsEnabled() then return end
        attempts = 0
        pending = true
        if delay then
            timer = C_Timer.NewTimer(delay, Update)
        else
            Update()
        end
    end

    ns.Macros[apiPrefix .. "_IsEnabled"] = IsEnabled
    ns.Macros[apiPrefix .. "_SetEnabled"] = function(on)
        _G.AutoGame_CharSettings = _G.AutoGame_CharSettings or {}
        _G.AutoGame_CharSettings[settingKey] = on and true or false
        RequestUpdate()
        Print(label .. ": " .. (IsEnabled() and "ON" or "OFF"))
    end

    local frame = CreateFrame("Frame")
    frame:RegisterEvent(loginOnly and "PLAYER_LOGIN" or "PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("PLAYER_LEAVING_WORLD")
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    frame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
            RequestUpdate(1)
        elseif event == "PLAYER_LEAVING_WORLD" then
            CancelUpdate()
        elseif pending and IsEnabled() and not timer then
            Update()
        end
    end)
end
RegisterTeleportMacro("Guild Cloak", "FGO TP Cloak", "guildCloakEnabled", "GuildCloak", nil, {
    Alliance = { 63352, 63206, 65360 },
    Horde = { 63353, 63207, 65274 },
})
RegisterTeleportMacro("Dalaran Ring", "FGO TP Dalaran", "dalaranRingEnabled", "DalaranRing", {
    40586, 44935, 40585, 44934, 45688, 45690, 45691, 45689,
    48954, 48955, 48956, 48957, 51557, 51558, 51559, 51560,
}, nil, true)
RegisterTeleportMacro("Timeless", "FGO TP Timeless", "timelessEnabled", "Timeless", {
    219222, 103678,
}, nil, true, {
    firstOwned = true,
    buildBody = function(itemID)
        local item = "item:" .. tostring(itemID)
        if itemID == 219222 then
            return "#showtooltip\n/use " .. item
        end
        return "#showtooltip\n/fgo gmtp\n/equip " .. item .. "\n/use " .. item
    end,
})
ns.Macros.GetMacroPerCharSetting = GetMacroPerCharSetting
do
    local timer
    local pending = false

    local function IsEnabled()
        return not _G.AutoGame_CharSettings or _G.AutoGame_CharSettings.xAuraEnabled ~= false
    end

    local function IsReadable(value)
        return not (type(issecretvalue) == "function" and issecretvalue(value))
    end

    local function DeferRestrictedUpdate()
        pending = true
    end

    local function UpdateAuraMacro(macroName, macroIcon, body, preserveBody)
        local existingIndex = GetMacroIndexByName(macroName) or 0
        local existingIcon, existingBody
        if existingIndex > 0 then
            local _
            _, existingIcon, existingBody = GetMacroInfo(existingIndex)
            if preserveBody then
                if existingIcon == macroIcon then return end
                body = existingBody
            end
        end

        if existingIndex > 0 and existingIcon ~= macroIcon then
            if type(EditMacro) ~= "function" or not pcall(EditMacro, existingIndex, nil, macroIcon) then
                Print("XAura: could not update icon for '" .. macroName .. "'; check macro API errors.")
                return
            end
        end

        local result = CreateOrUpdateNamedMacro_NoOptional(macroName, body, true, macroIcon)
        if not result then
            Print("XAura: could not create/update '" .. macroName .. "'. Check macro slots and macro API errors.")
            return
        end
        local index = GetMacroIndexByName(macroName)
        local _, writtenIcon, writtenBody = GetMacroInfo(index)
        if writtenIcon ~= macroIcon or (writtenBody or ""):gsub("%s+$", "") ~= body then
            Print("XAura: macro verification failed; check '" .. macroName .. "' before use.")
        elseif result == "created" then
            Print("Created macro '" .. macroName .. "'.")
        end
    end

    local function Update()
        timer = nil
        if not IsEnabled() then pending = false; return end
        if InCombat() then return end
        pending = false

        local ids = ns.MacroAuraIDs
        if type(ids) ~= "table" then
            Print("XAura: aura database unavailable; macros left unchanged.")
            return
        end
        local matchedName
        if #ids > 0 then
            if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then
                Print("XAura: aura API unavailable; macros left unchanged.")
                return
            end
            if C_Secrets and type(C_Secrets.ShouldAurasBeSecret) == "function" and C_Secrets.ShouldAurasBeSecret() then
                DeferRestrictedUpdate()
                return
            end
            local active = {}
            local index = 1
            while true do
                if C_Secrets and type(C_Secrets.ShouldUnitAuraIndexBeSecret) == "function"
                    and C_Secrets.ShouldUnitAuraIndexBeSecret("player", index, "HELPFUL") then
                    DeferRestrictedUpdate()
                    return
                end
                local aura = C_UnitAuras.GetAuraDataByIndex("player", index, "HELPFUL")
                if not aura then break end
                local id, name = aura.spellId, aura.name
                if IsReadable(id) and IsReadable(name) and type(id) == "number" and type(name) == "string" then
                    active[id] = name
                end
                index = index + 1
            end
            for _, id in ipairs(ids) do
                if type(id) ~= "number" or id <= 0 or id % 1 ~= 0 then
                    Print("XAura: invalid spell ID in aura database; macros left unchanged.")
                    return
                end
                if active[id] then
                    matchedName = active[id]
                    break
                end
            end
        end
        local cancelLine = ""
        if matchedName then
            if matchedName == "" or matchedName:find("[\r\n]") then
                Print("XAura: invalid aura name; macros left unchanged.")
                return
            end
            cancelLine = "/cancelaura " .. matchedName .. "\n"
        end

        UpdateAuraMacro("FGO XAura", 4726195, cancelLine .. "/dejunk destroy", not matchedName)
        UpdateAuraMacro("FGO XAction", 773178,
            "/cancelaura Goblin Glider\n/cancelaura Fishing For Attention\n" ..
            cancelLine .. "/dejunk destroy\n/click ExtraActionButton1", not matchedName)
    end

    local function CancelUpdate()
        if timer then timer:Cancel(); timer = nil end
        pending = false
    end

    local function RequestUpdate()
        if not IsEnabled() then return end
        pending = true
        if not timer then timer = C_Timer.NewTimer(0.1, Update) end
    end

    ns.Macros.XAura_IsEnabled = IsEnabled
    ns.Macros.XAura_SetEnabled = function(on)
        _G.AutoGame_CharSettings = _G.AutoGame_CharSettings or {}
        _G.AutoGame_CharSettings.xAuraEnabled = on and true or false
        CancelUpdate()
        RequestUpdate()
        Print("XAura: " .. (IsEnabled() and "ON" or "OFF"))
    end

    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("PLAYER_LEAVING_WORLD")
    frame:RegisterUnitEvent("UNIT_AURA", "player")
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    if C_Secrets and type(C_Secrets.ShouldAurasBeSecret) == "function" then
        frame:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
    end
    frame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_LEAVING_WORLD" then
            CancelUpdate()
        elseif event ~= "PLAYER_REGEN_ENABLED" or pending then
            RequestUpdate()
        end
    end)
end
ns.Macros.SetMacroPerCharSetting = SetMacroPerCharSetting
ns.Macros.GetMacroOptionalDB = GetMacroOptionalDB
ns.Macros.GetDefaultMacroIcon = GetDefaultMacroIcon
ns.Macros.SetDefaultMacroIcon = SetDefaultMacroIcon
ns.Macros.GetOptionalEntries = GetOptionalEntries
ns.Macros.AddOrUpdateOptionalEntry = AddOrUpdateOptionalEntry
ns.Macros.ToggleOptionalEntry = ToggleOptionalEntry
ns.Macros.IsOptionalEntrySelected = IsOptionalEntrySelected
ns.Macros.GetOptionalEntryText = GetOptionalEntryText
ns.Macros.DeleteOptionalEntry = DeleteOptionalEntry
ns.Macros.ClearOptionalSelections = ClearOptionalSelections
ns.Macros.ApplyOptionalLines = ApplyOptionalLines
ns.Macros.MAX_MACRO_CHARS = MAX_MACRO_CHARS
ns.Macros.EnsureMacro = EnsureMacro
ns.Macros.CreateOrUpdateNamedMacro = CreateOrUpdateNamedMacro
ns.Macros.GetMacroBindText = GetMacroBindText
ns.Macros.SetMacroBinding = SetMacroBinding

ns.Macros.MacroBody_HS_Garrison = MacroBody_HS_Garrison
ns.Macros.MacroBody_HS_Dalaran = MacroBody_HS_Dalaran
ns.Macros.MacroBody_HS_Dornogal = MacroBody_HS_Dornogal
ns.Macros.MacroBody_HS_Arcantina = MacroBody_HS_Arcantina
ns.Macros.MacroBody_HS_Whistle = MacroBody_HS_Whistle
ns.Macros.MacroBody_HS_Delve = MacroBody_HS_Delve
ns.Macros.MacroBody_InstanceIO = MacroBody_InstanceIO
ns.Macros.MacroBody_InstanceReset = MacroBody_InstanceReset
ns.Macros.MacroBody_Rez = MacroBody_Rez
ns.Macros.MacroBody_RezCombat = MacroBody_RezCombat
ns.Macros.MacroBody_ScriptErrors = MacroBody_ScriptErrors

-- Food/Drink macros
ns.Macros.FoodDrink_GetPreferConjured = GetPreferConjured
ns.Macros.FoodDrink_SetPreferConjured = function(on)
    SetPreferConjured(on)
    if (FoodDrink.createdFood or FoodDrink.createdDrink) or ((type(GetMacroIndexByName) == "function") and (((GetMacroIndexByName(FOOD_MACRO_NAME) or 0) > 0) or ((GetMacroIndexByName(DRINK_MACRO_NAME) or 0) > 0))) then
        RequestFoodDrinkScan(true)
    end
end
ns.Macros.FoodDrink_CreateFoodMacro = function()
    FoodDrink.createdFood = true
    local ok, why = UpdateFoodDrinkMacros(true, true, false)
end
ns.Macros.FoodDrink_CreateDrinkMacro = function()
    FoodDrink.createdDrink = true
    local ok, why = UpdateFoodDrinkMacros(true, false, true)
end

ns.Macros.FoodDrink_ForceUpdate = function()
    -- Explicit user action: allow create if missing.
    FoodDrink.createdFood = true
    FoodDrink.createdDrink = true
    FoodDrinkDbg("force update")
    return UpdateFoodDrinkMacros(true, true, true, "force")
end

ns.Macros.FoodDrink_IsDebugEnabled = function()
    return GetFoodDrinkDebugEnabled()
end

ns.Macros.FoodDrink_SetDebugEnabled = function(on)
    local v = SetFoodDrinkDebugEnabled(on)
    FoodDrinkDbg("enabled")
    if not v then
        Print("FoodDbg: OFF")
    end
    return v
end

ns.Macros.Place_IsMuted = GetPlaceMuteEnabled
ns.Macros.Place_SetMuted = SetPlaceMuteEnabled

ns.Macros.FoodDrink_DebugStatus = function()
    local lvl = UnitLevel("player") or 1
    local hpMax = UnitHealthMax("player") or 0
    local mpMax = 0
    do
        local pt = nil
        if UnitPowerType then
            local ok, p = pcall(UnitPowerType, "player")
            if ok then
                pt = p
            end
        end
        if UnitPowerMax and pt ~= nil then
            mpMax = UnitPowerMax("player", pt) or 0
        end
        if mpMax <= 0 and UnitPowerMax then
            for p = 0, 10 do
                local v = UnitPowerMax("player", p) or 0
                if v and v > mpMax then
                    mpMax = v
                end
            end
        end
    end

    local bestFoodID = tonumber(PickBestFromBags("food")) or 0
    local bestDrinkID = tonumber(PickBestFromBags("drink")) or 0

    local foodEntry = (bestFoodID > 0) and ClassifyFoodDrink(bestFoodID) or nil
    local drinkEntry = (bestDrinkID > 0) and ClassifyFoodDrink(bestDrinkID) or nil

    local foodIdx = (type(GetMacroIndexByName) == "function") and (GetMacroIndexByName(FOOD_MACRO_NAME) or 0) or 0
    local drinkIdx = (type(GetMacroIndexByName) == "function") and (GetMacroIndexByName(DRINK_MACRO_NAME) or 0) or 0

    return {
        inCombat = InCombat(),
        needsRewrite = FoodDrink.needsRewrite and true or false,
        scanPending = FoodDrink.scanPending and true or false,
        scanTimerArmed = FoodDrink.scanTimerArmed and true or false,
        retryAttempts = tonumber(FoodDrink.retryAttempts) or 0,
        retryTimerArmed = FoodDrink.retryTimerArmed and true or false,
        level = lvl,
        hpMax = hpMax,
        mpMax = mpMax,
        preferConjured = GetPreferConjured(),
        earthen = IsEarthenPlayer(),
        active = IsFoodDrinkActive(),
        createdFood = FoodDrink.createdFood and true or false,
        createdDrink = FoodDrink.createdDrink and true or false,
        macroPerChar = GetMacroPerCharSetting() and true or false,
        foodMacroIndex = foodIdx,
        drinkMacroIndex = drinkIdx,
        lastFoodID = tonumber(FoodDrink.lastFoodID) or 0,
        lastDrinkID = tonumber(FoodDrink.lastDrinkID) or 0,
        bestFoodID = bestFoodID,
        bestDrinkID = bestDrinkID,
        bestFood = foodEntry,
        bestDrink = drinkEntry,
        pendingItemData = HasPendingItemData() and true or false,
        lastScanAt = tonumber(FoodDrink.lastScanAt) or 0,
        lastPick = FoodDrink.lastPick,
        lastBagScan = {
            anySlots = FoodDrink.lastBagScan.anySlots and true or false,
            anyItems = FoodDrink.lastBagScan.anyItems and true or false,
            at = tonumber(FoodDrink.lastBagScan.at) or 0,
        },
    }
end
