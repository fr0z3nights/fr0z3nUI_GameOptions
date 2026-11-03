---@diagnostic disable: undefined-global

local addonName, ns = ...
if type(ns) ~= "table" then
    ns = {}
end

-- Talk (Display/Browse) non-UI logic.
-- Kept separate from TalkUI so the UI layer can stay thin.

ns.Talk = ns.Talk or {}

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

local function GetAccountDb()
    local a = rawget(_G, "AutoGame_Acc")
    if type(a) == "table" then
        return a
    end
    a = rawget(_G, "AutoGossip_Acc")
    if type(a) == "table" then
        return a
    end
    return nil
end

local function GetTalkCacheAcc()
    local acc = GetAccountDb()
    if type(acc) ~= "table" then
        return nil
    end
    if type(acc.gotalkCacheAcc) ~= "table" then
        acc.gotalkCacheAcc = {}
    end
    return acc.gotalkCacheAcc
end

function ns.Talk.CacheGet(key)
    if type(key) ~= "string" or key == "" then
        return nil
    end
    local cache = GetTalkCacheAcc()
    if type(cache) ~= "table" then
        return nil
    end
    return cache[key]
end

function ns.Talk.CacheSet(key, value)
    if type(key) ~= "string" or key == "" then
        return
    end
    local cache = GetTalkCacheAcc()
    if type(cache) ~= "table" then
        return
    end
    if value == nil then
        value = true
    end
    cache[key] = value
end

function ns.Talk.QueueCacheSet(key, value, optionID)
    if type(key) ~= "string" or key == "" then
        return
    end
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function"
        or not (C_GossipInfo and type(C_GossipInfo.GetOptions) == "function") then
        return
    end

    local function ConfirmSelection()
        local ok, options = pcall(C_GossipInfo.GetOptions)
        if not ok or type(options) ~= "table" or #options == 0 then
            ns.Talk.CacheSet(key, value)
            return
        end

        for _, option in ipairs(options) do
            if type(option) == "table" and tonumber(option.gossipOptionID) == tonumber(optionID) then
                return
            end
        end
        ns.Talk.CacheSet(key, value)
    end

    C_Timer.After(0.20, ConfirmSelection)
    C_Timer.After(0.60, ConfirmSelection)
end

local function PlayerHasQuestInLog(questID)
    questID = tonumber(questID)
    if not questID then
        return false
    end

    if C_QuestLog and type(C_QuestLog.IsOnQuest) == "function" then
        local ok, on = pcall(C_QuestLog.IsOnQuest, questID)
        if ok and on then
            return true
        end
    end

    if C_QuestLog and type(C_QuestLog.GetLogIndexForQuestID) == "function" then
        local ok, idx = pcall(C_QuestLog.GetLogIndexForQuestID, questID)
        return ok and type(idx) == "number" and idx > 0
    end

    if type(GetQuestLogIndexByID) == "function" then
        local ok, idx = pcall(GetQuestLogIndexByID, questID)
        return ok and type(idx) == "number" and idx > 0
    end

    return false
end

local function NormalizeRealmName(realm)
    realm = tostring(realm or "")
    realm = realm:gsub("%s+", "")
    realm = realm:gsub("%-+", "")
    return realm:lower()
end

local function PlayerIsCharacter(full)
    full = tostring(full or "")
    if full == "" then
        return false
    end

    local wantName, wantRealm = full:match("^([^%-]+)%-(.+)$")
    if not wantName then
        wantName = full
        wantRealm = nil
    end

    local name, realm
    if UnitName then
        name, realm = UnitName("player")
    end
    if not name then
        return false
    end

    if realm == nil then
        if GetNormalizedRealmName then
            realm = GetNormalizedRealmName()
        elseif GetRealmName then
            realm = GetRealmName()
        end
    end

    if tostring(name):lower() ~= tostring(wantName):lower() then
        return false
    end

    if wantRealm and wantRealm ~= "" then
        return NormalizeRealmName(realm) == NormalizeRealmName(wantRealm)
    end

    return true
end

-- Expose helpers for DB packs (which load before this file) via ruleEntry.when closures.
ns.Talk.PlayerHasQuestInLog = PlayerHasQuestInLog
ns.Talk.PlayerIsCharacter = PlayerIsCharacter

function ns.Talk.PrintSelectedRuleMessage(entry)
    if type(entry) ~= "table" or type(entry.prSel) ~= "string" or entry.prSel == "" then
        return
    end

    local now = GetTime and GetTime() or 0
    -- The SelectOption hook and the auto-select path can both report the same
    -- successful selection. Suppress that duplicate by message and time.
    if ns.Talk._lastPrSelMessage == entry.prSel
        and now - (ns.Talk._lastPrSelAt or 0) < 1.0 then
        return
    end

    ns.Talk._lastPrSelEntry = entry
    ns.Talk._lastPrSelMessage = entry.prSel
    ns.Talk._lastPrSelAt = now
    if type(ns.Talk.Print) == "function" then
        pcall(ns.Talk.Print, entry.prSel)
    elseif print then
        print("|cff00ccff[FGO]|r " .. entry.prSel)
    end
end

-- Forward-declare helpers used by EnsureEngineInitialized() hooks.
-- Without this, Lua closures would resolve to nil globals at runtime.
local GetCurrentNpcID
local GetCurrentRuleID
local GetDbNpcTable

function ns.Talk.EnsureEngineInitialized()
    -- These are legacy globals used by the gossip engine + event wiring.
    -- First-run (fresh login) can hit nil timestamps; force sane defaults.
    lastSelectAt = tonumber(lastSelectAt) or 0
    lastAutoSelectAt = tonumber(lastAutoSelectAt) or 0
    if firstAutoSelectSinceLogin == nil then
        firstAutoSelectSinceLogin = true
    end

    -- Hook manual gossip selection so rule hints (entry.print) can fire even when
    -- the user clicks the option (not only when the auto-selector chooses it).
    if not ns.Talk._didHookSelectOption then
        ns.Talk._didHookSelectOption = true

        if hooksecurefunc and C_GossipInfo and type(C_GossipInfo.SelectOption) == "function" then
            hooksecurefunc(C_GossipInfo, "SelectOption", function(optionID)
                if optionID == nil then
                    return
                end
                local npcID = GetCurrentRuleID()
                if not npcID then
                    return
                end

                local npcTable = GetDbNpcTable(npcID)
                if type(npcTable) ~= "table" then
                    return
                end

                local LookupRuleEntry = ns and ns.LookupRuleEntry
                if type(LookupRuleEntry) ~= "function" then
                    return
                end
                local entry = LookupRuleEntry(npcTable, optionID)
                if entry == nil then
                    return
                end

                if ns.Talk and type(ns.Talk.PrintSelectedRuleMessage) == "function" then
                    ns.Talk.PrintSelectedRuleMessage(entry)
                end

                if type(entry) == "table" and ns and ns.Talk and type(ns.Talk.CacheSet) == "function" then
                    local key = entry.cacheKey or entry.cacheSet or entry.cache
                    if type(key) == "string" and key ~= "" then
                        local v = entry.cacheValue
                        if v == nil then
                            v = true
                        end
                        pcall(ns.Talk.QueueCacheSet, key, v, optionID)
                    end
                end

                if ns and ns.TalkUP and type(ns.TalkUP.SetLastGossipSelection) == "function" then
                    pcall(ns.TalkUP.SetLastGossipSelection, npcID, optionID, entry)
                end
                if ns and ns.TalkUP and type(ns.TalkUP.MaybePrintRuleHint) == "function" then
                    pcall(ns.TalkUP.MaybePrintRuleHint, npcID, optionID, entry)
                end
                if ns and type(ns.Dundun_OnGossipInteraction) == "function" then
                    pcall(ns.Dundun_OnGossipInteraction, npcID, optionID)
                end
            end)
        end
    end

end

local function SafeToString(v)
    if ns and type(ns.SafeToString) == "function" then
        return ns.SafeToString(v)
    end
    return tostring(v)
end

local function IsSecretString(v)
    if ns and type(ns.IsSecretString) == "function" then
        return ns.IsSecretString(v)
    end
    return false
end

local function PrintPrefixed(msg)
    if ns and ns.Talk and type(ns.Talk.Print) == "function" then
        ns.Talk.Print(msg)
        return
    end
    if print then
        print("|cff00ccff[FGO]|r " .. SafeToString(msg))
    end
end

GetCurrentNpcID = function()
    if ns and type(ns.GetCurrentNpcID) == "function" then
        return ns.GetCurrentNpcID()
    end
    return nil
end

local function GetCurrentNpcName()
    if ns and type(ns.GetCurrentNpcName) == "function" then
        return ns.GetCurrentNpcName()
    end
    return nil
end

local function NormalizeMapNpcName(name)
    if IsSecretString(name) then
        return "unknown"
    end

    if type(name) ~= "string" then
        name = tostring(name or "")
    end

    local ok, normalized = pcall(function()
        local v = name
        v = v:gsub("^%s+", ""):gsub("%s+$", "")
        v = v:lower()
        v = v:gsub("[^%w]+", "_")
        v = v:gsub("_+", "_")
        v = v:gsub("^_+", ""):gsub("_+$", "")
        return v
    end)

    if (not ok) or type(normalized) ~= "string" or normalized == "" then
        return "unknown"
    end
    return normalized
end

local function BuildMapRuleKey(mapID, npcName)
    mapID = math.floor(tonumber(mapID) or 0)
    if mapID <= 0 then
        return nil
    end
    local n = NormalizeMapNpcName(npcName)
    return "map:" .. tostring(mapID) .. ":" .. n
end

local function IsMapRuleKey(value)
    return type(value) == "string" and value:match("^map:%d+:") ~= nil
end

local function GetCurrentDisplayNpcID()
    local id = GetCurrentNpcID()
    if type(id) == "number" then
        return id
    end
    if type(id) == "string" then
        if IsMapRuleKey(id) then
            return nil
        end
        local n = tonumber(id)
        if n then
            return n
        end
    end
    return nil
end

GetCurrentRuleID = function()
    local npcID = GetCurrentNpcID()
    if npcID ~= nil and not IsMapRuleKey(npcID) then
        return npcID
    end

    if not (C_Map and type(C_Map.GetBestMapForUnit) == "function") then
        return nil
    end

    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID then
        return nil
    end

    return BuildMapRuleKey(mapID, GetCurrentNpcName())
end

local function CloseGossipWindow(isRetry)
    local attempt
    if type(isRetry) == "number" then
        attempt = isRetry
    elseif isRetry then
        attempt = 1
    else
        attempt = 0
    end

    local function Try(fn, ...)
        if type(fn) ~= "function" then
            return false
        end
        local ok = pcall(fn, ...)
        return ok and true or false
    end

    if ns and type(ns.CloseGossipWindow) == "function" then
        Try(ns.CloseGossipWindow)
    end

    if C_GossipInfo and type(C_GossipInfo.CloseGossip) == "function" then
        Try(C_GossipInfo.CloseGossip)
    end

    -- Newer interactions are owned by PlayerInteractionManager.
    if C_PlayerInteractionManager then
        local it = nil
        if type(C_PlayerInteractionManager.GetInteractionType) == "function" then
            local okT, vT = pcall(C_PlayerInteractionManager.GetInteractionType)
            it = okT and vT or nil
        end
        if type(C_PlayerInteractionManager.ClearInteraction) == "function" then
            if it ~= nil then
                Try(C_PlayerInteractionManager.ClearInteraction, it)
            end
            Try(C_PlayerInteractionManager.ClearInteraction)
        end
        -- Some clients/APIs may expose alternate close helpers.
        if type(C_PlayerInteractionManager.CloseInteraction) == "function" then
            if it ~= nil then
                Try(C_PlayerInteractionManager.CloseInteraction, it)
            end
            Try(C_PlayerInteractionManager.CloseInteraction)
        end
    end

    -- Some conversations use PlayerChoice / QuestChoice frames rather than GossipFrame.
    if C_PlayerChoice and type(C_PlayerChoice.ClosePlayerChoice) == "function" then
        Try(C_PlayerChoice.ClosePlayerChoice)
    end
    if _G and type(_G.ClosePlayerChoice) == "function" then
        Try(_G.ClosePlayerChoice)
    end
    if _G and _G.PlayerChoiceFrame then
        local f = _G.PlayerChoiceFrame
        -- Guard: some client builds can throw inside Blizzard_PlayerChoice when the frame
        -- is asked to hide while choiceInfo is nil. Prefer API close helpers above; only
        -- attempt UI-driven hiding when the frame looks fully initialized.
        local okToHide = false
        if f and type(f) == "table" then
            local shown = (type(f.IsShown) == "function") and f:IsShown() or false
            if shown then
                okToHide = (type(rawget(f, "choiceInfo")) == "table")
            end
        end
        if okToHide then
            local closeBtn = f.CloseButton
            if closeBtn and type(closeBtn.Click) == "function" then
                Try(closeBtn.Click, closeBtn)
            end
            if type(_G.HideUIPanel) == "function" then
                Try(_G.HideUIPanel, f)
            elseif type(f.Hide) == "function" then
                Try(f.Hide, f)
            end
        end
    end

    if C_QuestChoice and type(C_QuestChoice.CloseQuestChoice) == "function" then
        Try(C_QuestChoice.CloseQuestChoice)
    end
    if _G and type(_G.CloseQuestChoice) == "function" then
        Try(_G.CloseQuestChoice)
    end
    if _G and _G.QuestChoiceFrame then
        local f = _G.QuestChoiceFrame
        local closeBtn = f.CloseButton
        if closeBtn and type(closeBtn.Click) == "function" then
            Try(closeBtn.Click, closeBtn)
        end
        if type(_G.HideUIPanel) == "function" then
            Try(_G.HideUIPanel, f)
        elseif type(f.Hide) == "function" then
            Try(f.Hide, f)
        end
    end

    if _G and type(_G.CloseGossipWindow) == "function" then
        Try(_G.CloseGossipWindow)
    end

    if _G and _G.GossipFrame then
        local closeBtn = _G.GossipFrame.CloseButton
        if closeBtn and type(closeBtn.Click) == "function" then
            Try(closeBtn.Click, closeBtn)
        end
        if type(_G.HideUIPanel) == "function" then
            Try(_G.HideUIPanel, _G.GossipFrame)
        elseif type(_G.GossipFrame.Hide) == "function" then
            Try(_G.GossipFrame.Hide, _G.GossipFrame)
        end
    end

    -- Some gossip options transition to the QuestFrame; honor close=true by closing that too.
    if _G and type(_G.CloseQuest) == "function" then
        Try(_G.CloseQuest)
    end
    if _G and _G.QuestFrame then
        local closeBtn = _G.QuestFrame.CloseButton
        if closeBtn and type(closeBtn.Click) == "function" then
            Try(closeBtn.Click, closeBtn)
        end
        if type(_G.HideUIPanel) == "function" then
            Try(_G.HideUIPanel, _G.QuestFrame)
        elseif type(_G.QuestFrame.Hide) == "function" then
            Try(_G.QuestFrame.Hide, _G.QuestFrame)
        end
    end

    -- Retry a few times after the UI has had time to transition.
    -- Some options bounce between GossipFrame -> QuestFrame -> GossipFrame.
    if attempt < 4 and C_Timer and type(C_Timer.After) == "function" then
        local delays = { 0.10, 0.28, 0.55, 0.90 }
        local d = delays[attempt + 1] or 0.20
        C_Timer.After(d, function()
            CloseGossipWindow(attempt + 1)
        end)
    end
end

local function CloseMerchantWindow()
    local function Try(fn, ...)
        if type(fn) ~= "function" then
            return false
        end
        local ok = pcall(fn, ...)
        return ok and true or false
    end

    if _G and type(_G.CloseMerchant) == "function" then
        Try(_G.CloseMerchant)
    end

    -- Clear the merchant interaction
    if C_PlayerInteractionManager then
        if type(C_PlayerInteractionManager.ClearInteraction) == "function" then
            if _G and _G.Enum and _G.Enum.PlayerInteractionType and _G.Enum.PlayerInteractionType.Merchant then
                Try(C_PlayerInteractionManager.ClearInteraction, _G.Enum.PlayerInteractionType.Merchant)
            end
            Try(C_PlayerInteractionManager.ClearInteraction)
        end
    end

    if _G and _G.MerchantFrame then
        local closeBtn = _G.MerchantFrame.CloseButton
        if closeBtn and type(closeBtn.Click) == "function" then
            Try(closeBtn.Click, closeBtn)
        end
        if type(_G.HideUIPanel) == "function" then
            Try(_G.HideUIPanel, _G.MerchantFrame)
        elseif type(_G.MerchantFrame.Hide) == "function" then
            Try(_G.MerchantFrame.Hide, _G.MerchantFrame)
        end
    end
end

GetDbNpcTable = function(npcID)
    local rules = ns and ns.db and ns.db.rules
    if type(rules) ~= "table" then
        return nil
    end

    local function MatchMapRuleTable(id)
        if type(id) ~= "string" then
            return nil
        end

        local mapID, tail = id:match("^map:(%d+):?(.*)$")
        if not mapID then
            return nil
        end

        mapID = tonumber(mapID)
        if not mapID or mapID <= 0 then
            return nil
        end

        local prefix = "map:" .. tostring(mapID) .. ":"
        local normalizedTail = NormalizeMapNpcName(tail)

        local exactKey = nil
        if normalizedTail ~= "" and normalizedTail ~= "unknown" then
            exactKey = prefix .. normalizedTail
            local exactTable = rules[exactKey]
            if type(exactTable) == "table" then
                return exactTable
            end
        end

        local unknownKey = prefix .. "unknown"
        local unknownTable = rules[unknownKey]
        if type(unknownTable) == "table" then
            return unknownTable
        end

        local bestKey = nil
        for k, v in pairs(rules) do
            if type(k) == "string" and type(v) == "table" and k:sub(1, #prefix) == prefix then
                if not bestKey or k < bestKey then
                    bestKey = k
                end
            end
        end

        if bestKey then
            return rules[bestKey]
        end
        return nil
    end

    local npcTable = rules[npcID]
    if type(npcTable) ~= "table" then
        if type(npcID) == "number" then
            npcTable = rules[tostring(npcID)]
        elseif type(npcID) == "string" then
            local n = tonumber(npcID)
            if n then
                npcTable = rules[n]
            else
                npcTable = MatchMapRuleTable(npcID)
            end
        end
    end
    return (type(npcTable) == "table") and npcTable or nil
end

local function HasAutocompleteQuest(npcID, questID)
    local function Contains(npcTable)
        local meta = type(npcTable) == "table" and rawget(npcTable, "__meta")
        local spec = type(meta) == "table" and rawget(meta, "autocompleteQuest")
        if type(spec) == "number" or type(spec) == "string" then
            return tonumber(spec) == questID, 0
        end
        if type(spec) == "table" then
            for key, value in pairs(spec) do
                if type(value) == "table" then
                    if tonumber(value[1]) == questID then
                        local rewardID = tonumber(value[2])
                        if rewardID and rewardID >= 0 and rewardID == math.floor(rewardID) then
                            return true, rewardID
                        end
                        ns.Talk.Print("Quest " .. tostring(questID) .. ": invalid autocomplete reward item ID.")
                        return false
                    end
                elseif tonumber(value) == questID or (value == true and tonumber(key) == questID) then
                    return true, 0
                end
            end
        end
        return false
    end

    if ns and type(ns.LookupNpcBucket) == "function" then
        local found, rewardID = Contains(ns.LookupNpcBucket(AutoGossip_Char, npcID))
        if found then return found, rewardID end
        found, rewardID = Contains(ns.LookupNpcBucket(AutoGossip_Acc, npcID))
        if found then return found, rewardID end
    end
    return Contains(GetDbNpcTable(npcID))
end

local function QuestAutomationBlocked()
    if IsShiftKeyDown and IsShiftKeyDown() then
        return true
    end
    if AutoGossipOptions and AutoGossipOptions.IsShown and AutoGossipOptions:IsShown() then
        local visible = not AutoGossipOptions.IsVisible or AutoGossipOptions:IsVisible()
        local alpha = AutoGossipOptions.GetEffectiveAlpha and AutoGossipOptions:GetEffectiveAlpha() or 1
        return visible and alpha > 0.05
    end
    return false
end

local autocompleteToken = 0

local function GetAutocompleteRewardIndex(rewardID)
    local count = GetNumQuestChoices()
    if count == 0 then
        if rewardID == 0 then return 1 end
        return nil, "configured reward item " .. tostring(rewardID) .. " is not offered"
    end

    local bestIndex, bestValue
    local pending = false
    for index = 1, count do
        local _, _, quantity, _, _, itemID = GetQuestItemInfo("choice", index)
        if not itemID then
            pending = true
        elseif rewardID > 0 then
            if itemID == rewardID then return index end
        else
            local name, _, _, _, _, _, _, _, _, _, sellPrice = GetItemInfo(itemID)
            if not name or sellPrice == nil then
                pending = true
                if C_Item and C_Item.RequestLoadItemDataByID then
                    C_Item.RequestLoadItemDataByID(itemID)
                end
            else
                local value = sellPrice * (tonumber(quantity) or 1)
                if not bestIndex or value > bestValue then
                    bestIndex, bestValue = index, value
                end
            end
        end
    end
    -- Do not choose from only the cached subset of rewards.
    if pending then return nil, "reward item data is not ready", true end
    if rewardID > 0 then
        return nil, "configured reward item " .. tostring(rewardID) .. " is not offered"
    end
    return bestIndex
end

function ns.Talk.TryAutocompleteQuest(event)
    if QuestAutomationBlocked() then
        return false
    end
    local npcID = GetCurrentRuleID()
    if not npcID then
        return false
    end

    if event == "GOSSIP_SHOW" then
        if not (C_GossipInfo and C_GossipInfo.GetActiveQuests and C_GossipInfo.SelectActiveQuest) then
            return false
        end
        for _, quest in ipairs(C_GossipInfo.GetActiveQuests() or {}) do
            if quest.isComplete and HasAutocompleteQuest(npcID, quest.questID) then
                C_GossipInfo.SelectActiveQuest(quest.questID)
                return true
            end
        end
        return false
    end

    local questID = GetQuestID()
    if not questID or questID <= 0 then return false end
    local enabled, rewardID = HasAutocompleteQuest(npcID, questID)
    if not enabled then
        return false
    end
    if event == "QUEST_PROGRESS" and not IsQuestCompletable() then
        return false
    end
    autocompleteToken = autocompleteToken + 1
    local token = autocompleteToken
    local attempts = 0
    local function Apply()
        if token ~= autocompleteToken then return end
        if QuestAutomationBlocked() or GetCurrentRuleID() ~= npcID or GetQuestID() ~= questID
            or not HasAutocompleteQuest(npcID, questID) then
            return
        end
        if event == "QUEST_PROGRESS" then
            if IsQuestCompletable() then
                CompleteQuest()
            end
        elseif event == "QUEST_COMPLETE" then
            local _, currentRewardID = HasAutocompleteQuest(npcID, questID)
            if currentRewardID ~= rewardID then return end
            local index, reason, pending = GetAutocompleteRewardIndex(rewardID)
            if index then
                GetQuestReward(index)
            elseif pending and attempts < 20 then
                attempts = attempts + 1
                C_Timer.After(0.25, Apply)
            else
                ns.Talk.Print("Quest " .. tostring(questID) .. ": " .. tostring(reason)
                    .. "; choose a reward manually.")
            end
        end
    end
    if event == "QUEST_COMPLETE" then
        Apply()
    else
        C_Timer.After(0, Apply)
    end
    return true
end

do
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("QUEST_PROGRESS")
    frame:RegisterEvent("QUEST_COMPLETE")
    frame:RegisterEvent("QUEST_FINISHED")
    frame:SetScript("OnEvent", function(_, event)
        if event == "QUEST_FINISHED" then
            autocompleteToken = autocompleteToken + 1
            return
        end
        ns.Talk.InitSV()
        ns.Talk.TryAutocompleteQuest(event)
    end)
end

local gossipRetryToken = 0
local lastGossipEntriesDebugAt = 0
local lastGossipEntriesDebugKey = nil

local function GetGossipDisplayEntries()
    local entries = {}
    if not (C_GossipInfo and C_GossipInfo.GetOptions) then
        return entries
    end

    local options = C_GossipInfo.GetOptions() or {}
    for _, opt in ipairs(options) do
        local optionID = opt and opt.gossipOptionID
        if optionID then
            entries[#entries + 1] = { kind = "option", id = optionID, data = opt }
        end
    end

    return entries
end

local selectConfirmToken = 0
local lastConfirmSession = nil
local confirmTries = 0

local lastAutoSelectAttemptKey = nil
local lastAutoSelectAttemptAt = 0
local lastAutoSelectAttemptCount = 0

local function GetConfirmTryCount()
    local sess = ns and ns.GossipSession
    if sess ~= lastConfirmSession then
        lastConfirmSession = sess
        confirmTries = 0
    end
    confirmTries = confirmTries + 1
    return confirmTries
end

local function ComputeEntriesKey(npcID, entries)
    local parts = { tostring(npcID) }
    for _, g in ipairs(entries or {}) do
        parts[#parts + 1] = tostring(g.kind) .. ":" .. tostring(g.id)
    end
    return table.concat(parts, "|")
end

function ns.Talk.TryAutoSelect(isRetry)
    if ns and ns.Talk and type(ns.Talk.InitSV) == "function" then
        ns.Talk.InitSV()
    end
    if ns and ns.Talk and type(ns.Talk.EnsureEngineInitialized) == "function" then
        ns.Talk.EnsureEngineInitialized()
    end

    local debug = AutoGossip_Settings and AutoGossip_Settings.debugAcc
    local function Debug(msg)
        if debug then
            PrintPrefixed("Gossip: " .. SafeToString(msg))
        end
    end

    local function RuleAllowsAutoSelect(ruleEntry, npcID, optionID, gossipEntry)
        local ctrlDown = IsControlKeyDown and IsControlKeyDown() or false
        local altDown = IsAltKeyDown and IsAltKeyDown() or false
        local hold
        if type(ruleEntry) == "table" then
            hold = ruleEntry.hold
        end
        if hold == nil or hold == false then
            if ctrlDown or altDown then
                return false
            end
        elseif hold == "ctrl" then
            if not ctrlDown then
                return false
            end
        elseif hold == "alt" then
            if not altDown then
                return false
            end
        elseif type(hold) == "table" and #hold > 0 then
            local held = false
            for _, key in ipairs(hold) do
                if key == "ctrl" then
                    held = held or ctrlDown
                elseif key == "alt" then
                    held = held or altDown
                else
                    Debug("Match ignored (invalid hold; expected ctrl, alt, or false): "
                        .. tostring(npcID) .. ":" .. tostring(optionID))
                    return false
                end
            end
            if not held then
                return false
            end
        else
            Debug("Match ignored (invalid hold; expected ctrl, alt, or false): "
                .. tostring(npcID) .. ":" .. tostring(optionID))
            return false
        end

        if type(ruleEntry) ~= "table" then
            return true
        end

        local function MatchesQuestInLogSpec(spec)
            if spec == nil then
                return nil
            end

            if type(spec) == "table" then
                for _, q in ipairs(spec) do
                    if PlayerHasQuestInLog(q) then
                        return true
                    end
                end
                return false
            end

            if type(spec) == "number" or type(spec) == "string" then
                return PlayerHasQuestInLog(spec) and true or false
            end

            return false
        end

        local function MatchesCharacterSpec(spec)
            if spec == nil then
                return nil
            end

            if type(spec) == "table" then
                for _, who in ipairs(spec) do
                    if PlayerIsCharacter(who) then
                        return true
                    end
                end
                return false
            end

            if type(spec) == "string" then
                return PlayerIsCharacter(spec) and true or false
            end

            return false
        end

        local function HasCurrencyAmount(currencyID, requiredAmount)
            currencyID = tonumber(currencyID)
            requiredAmount = tonumber(requiredAmount)
            if not currencyID or currencyID <= 0 or not requiredAmount then
                return false
            end
            if requiredAmount < 0 then
                requiredAmount = 0
            end

            if C_CurrencyInfo and type(C_CurrencyInfo.GetCurrencyInfo) == "function" then
                local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, currencyID)
                if ok and type(info) == "table" then
                    local quantity = tonumber(info.quantity or info.currentAmount)
                    if quantity ~= nil then
                        return quantity >= requiredAmount
                    end
                end
            end

            if type(GetCurrencyInfo) == "function" then
                local ok, _, quantity = pcall(GetCurrencyInfo, currencyID)
                if ok and tonumber(quantity) ~= nil then
                    return tonumber(quantity) >= requiredAmount
                end
            end

            return false
        end

        local function MatchesCurrencySpec(spec)
            if type(spec) ~= "table" then
                return nil
            end

            local currencyID = spec[1] or spec.currencyID or spec.id
            local requiredAmount = spec[2] or spec.amount or spec.quantity or spec.required
            if currencyID == nil or requiredAmount == nil then
                return false
            end
            return HasCurrencyAmount(currencyID, requiredAmount)
        end

        local function GetMajorFactionRenownLevel(factionID)
            if C_MajorFactions and type(C_MajorFactions.GetMajorFactionData) == "function" then
                local ok, majorData = pcall(C_MajorFactions.GetMajorFactionData, factionID)
                if ok and type(majorData) == "table" and majorData.renownLevel ~= nil then
                    return tonumber(majorData.renownLevel)
                end
            end
            return nil
        end

        local function GetFriendshipRepLevel(factionID)
            if C_GossipInfo and type(C_GossipInfo.GetFriendshipReputationRanks) == "function" then
                local ok, a, b = pcall(C_GossipInfo.GetFriendshipReputationRanks, factionID)
                if ok then
                    if type(a) == "table" and a.currentLevel ~= nil then
                        return tonumber(a.currentLevel)
                    elseif type(a) == "number" then
                        return a
                    end
                end
            end
            return nil
        end

        local function GetParagonLevel(factionID)
            if C_Reputation and type(C_Reputation.IsFactionParagon) == "function" and type(C_Reputation.GetFactionParagonInfo) == "function" then
                local okIs, isParagon = pcall(C_Reputation.IsFactionParagon, factionID)
                if okIs and isParagon then
                    local okInfo, currentValue, threshold = pcall(C_Reputation.GetFactionParagonInfo, factionID)
                    if okInfo and type(currentValue) == "number" and type(threshold) == "number" and threshold > 0 then
                        return math.floor(currentValue / threshold)
                    end
                end
            end
            return nil
        end

        local function GetFactionReputationLevel(factionID)
            factionID = tonumber(factionID)
            if not factionID then
                return nil
            end

            if C_Reputation and type(C_Reputation.GetFactionDataByID) == "function" then
                local ok, data = pcall(C_Reputation.GetFactionDataByID, factionID)
                if ok and type(data) == "table" then
                    -- Renown factions track progress via C_MajorFactions/Friendship ranks/Paragon cycles;
                    -- data.reaction from C_Reputation is just the 1-8 standing enum and stays maxed (8) once Exalted.
                    return GetMajorFactionRenownLevel(factionID)
                        or GetFriendshipRepLevel(factionID)
                        or GetParagonLevel(factionID)
                        or tonumber(data.reaction), data
                end
            end
            return nil, nil
        end

        local function MatchesReputationSpec(spec)
            if type(spec) ~= "table" then
                return nil
            end
            local factionID = spec[1] or spec.factionID or spec.id
            local operator = tostring(spec[2] or spec.operator or "=")
            local requiredLevel = tonumber(spec[3] or spec.level or spec.required)
            local currentLevel, factionData = GetFactionReputationLevel(factionID)
            local matches = false
            if currentLevel ~= nil and requiredLevel ~= nil then
                if operator == "=" or operator == "==" then
                    matches = currentLevel == requiredLevel
                elseif operator == "<" then
                    matches = currentLevel < requiredLevel
                elseif operator == "<=" then
                    matches = currentLevel <= requiredLevel
                elseif operator == ">" then
                    matches = currentLevel > requiredLevel
                elseif operator == ">=" then
                    matches = currentLevel >= requiredLevel
                end
            end

            if tonumber(factionID) == 2744 then
                Debug(
                    "replvl option="
                        .. tostring(optionID)
                        .. " name="
                        .. SafeToString(factionData and factionData.name)
                        .. " reaction="
                        .. SafeToString(currentLevel)
                        .. " standing="
                        .. SafeToString(factionData and factionData.currentStanding)
                        .. " thresholds="
                        .. SafeToString(factionData and factionData.currentReactionThreshold)
                        .. "/"
                        .. SafeToString(factionData and factionData.nextReactionThreshold)
                        .. " test="
                        .. SafeToString(currentLevel)
                        .. " "
                        .. operator
                        .. " "
                        .. SafeToString(requiredLevel)
                        .. " result="
                        .. tostring(matches)
                )
            end
            return matches
        end

        local pred = ruleEntry.when or ruleEntry.cond or ruleEntry.condition
        local okReputation = MatchesReputationSpec(ruleEntry.replvl or ruleEntry.repLevel)

        -- Shorthand (DB packs):
        --   `qil = 123` / `qil = {123, 456}` => only allow if quest(s) are in your log
        --   `pcn = "Name-Realm"` / `pcn = {"Name-Realm", ...}` => only allow on specific character(s)
        if pred == nil then
            local allow = true
            local saw = false

            local qil = ruleEntry.qil or ruleEntry.questInLog
            local okQ = MatchesQuestInLogSpec(qil)
            if okQ ~= nil then
                saw = true
                allow = allow and (okQ and true or false)
            end

            local pcn = ruleEntry.pcn or ruleEntry.playerCharacterName
            local okP = MatchesCharacterSpec(pcn)
            if okP ~= nil then
                saw = true
                allow = allow and (okP and true or false)
            end

            local okCurrency = MatchesCurrencySpec(ruleEntry.currency)
            if okCurrency ~= nil then
                saw = true
                allow = allow and (okCurrency and true or false)
            end

            if okReputation ~= nil then
                saw = true
                allow = allow and (okReputation and true or false)
            end

            if not saw then
                return true
            end
            return allow and true or false
        end

        if type(pred) == "function" then
            local ok, ret = pcall(pred, npcID, optionID, gossipEntry, ruleEntry)
            if not ok then
                if debug then
                    Debug(
                        "Match ignored (condition error): "
                            .. tostring(npcID)
                            .. ":"
                            .. tostring(optionID)
                            .. " :: "
                            .. SafeToString(ret)
                    )
                end
                return false
            end
            return ret and okReputation ~= false and true or false
        end

        -- Unknown condition type -> be safe and do not auto-select.
        if debug then
            Debug("Match ignored (condition invalid): " .. tostring(npcID) .. ":" .. tostring(optionID))
        end
        return false
    end

    if IsShiftKeyDown and IsShiftKeyDown() then
        Debug("Blocked (Shift held)")
        return false, "blocked"
    end
    -- When the options window is open, behave like Shift is held:
    -- don't auto-select while the user is inspecting/editing rules.
    if AutoGossipOptions and AutoGossipOptions.IsShown and AutoGossipOptions:IsShown() then
        -- Prefer IsVisible so a "shown but effectively invisible" frame (e.g. after /reload or bad strata)
        -- doesn't permanently disable auto-select until the user toggles the UI.
        local isVisible = true
        if AutoGossipOptions.IsVisible then
            isVisible = AutoGossipOptions:IsVisible() and true or false
        end
        local alpha = 1
        if AutoGossipOptions.GetEffectiveAlpha then
            alpha = tonumber(AutoGossipOptions:GetEffectiveAlpha()) or 1
        end

        if isVisible and alpha > 0.05 then
            Debug("Blocked (options window open)")
            return false, "blocked"
        end
    end
    if not (C_GossipInfo and C_GossipInfo.GetOptions and C_GossipInfo.SelectOption) then
        Debug("Blocked (missing C_GossipInfo APIs)")
        return false, "no-api"
    end

    local npcID = GetCurrentRuleID()
    if not npcID then
        Debug("Blocked (could not resolve NPC/map key)")
        return false, "no-npc"
    end

    if ns.Talk.TryAutocompleteQuest("GOSSIP_SHOW") then
        return true, "selected"
    end

    local now = (GetTime and GetTime()) or 0

    if not isRetry then
        if now - lastSelectAt < 0.25 then
            Debug("Blocked (debounce)")
            return false, "blocked"
        end
    end

    local function NoteLastGossipSelection(selectedNpcID, selectedOptionID, entry)
        -- This is used by the TalkUP module to scope StaticPopup auto-confirms
        -- to the specific gossip option we just selected.
        if ns and ns.TalkUP and type(ns.TalkUP.SetLastGossipSelection) == "function" then
            pcall(ns.TalkUP.SetLastGossipSelection, selectedNpcID, selectedOptionID, entry)

            -- Optional per-rule hint printing (e.g. training reminders).
            if type(ns.TalkUP.MaybePrintRuleHint) == "function" then
                pcall(ns.TalkUP.MaybePrintRuleHint, selectedNpcID, selectedOptionID, entry)
            end
            return
        end
        ns = (type(ns) == "table") and ns or {}
        ns._lastGossipSelection = {
            npcID = selectedNpcID,
            optionID = selectedOptionID,
            at = now,
            entry = entry,
        }
    end

    local entries = GetGossipDisplayEntries()
    if #entries == 0 then
        Debug("No gossip entries")
        return false, "no-options"
    end

    -- Stable signature of the current gossip list; used to avoid repeatedly selecting
    -- the same option when the game returns you to the same gossip after selection.
    local entrySigParts = { tostring(npcID) }
    for _, g in ipairs(entries) do
        entrySigParts[#entrySigParts + 1] = tostring(g.kind) .. ":" .. tostring(g.id)
    end
    local entriesKey = table.concat(entrySigParts, "|")

    -- Debug helper: dump the entry list so DB authors can see the real IDs.
    if debug then
        local parts = { tostring(npcID) }
        for _, g in ipairs(entries) do
            parts[#parts + 1] = tostring(g.kind) .. ":" .. tostring(g.id)
        end
        local k = table.concat(parts, "|")
        if k ~= lastGossipEntriesDebugKey or (now - (lastGossipEntriesDebugAt or 0)) > 2 then
            lastGossipEntriesDebugKey = k
            lastGossipEntriesDebugAt = now

            Debug("Entries for NPC " .. tostring(npcID) .. ":")
            for i, g in ipairs(entries) do
                local label = tostring(i) .. ") " .. tostring(g.kind) .. " " .. tostring(g.id)
                local d = g and g.data
                if g.kind == "option" then
                    local txt = (d and (d.name or d.optionText or d.text))
                    if txt then
                        label = label .. " :: " .. SafeToString(txt)
                    end
                else
                    local title = d and d.title
                    if title then
                        label = label .. " :: " .. SafeToString(title)
                    end
                end
                Debug(label)
            end
        end
    end

    local function SelectEntry(entry, contextNpcID, contextEntriesKey, isFirstSelectSinceLogin)
        if not entry then
            return false
        end

        local function SelectNextFrame(fn, id, retryDelay)
            if not fn then
                return false
            end

            local function SameGossipStillOpen()
                local curNpcID = GetCurrentRuleID()
                if not curNpcID or curNpcID ~= contextNpcID then
                    return false
                end

                local curEntries = GetGossipDisplayEntries()
                if type(curEntries) ~= "table" or #curEntries == 0 then
                    return false
                end

                local parts = { tostring(curNpcID) }
                for _, g in ipairs(curEntries) do
                    parts[#parts + 1] = tostring(g.kind) .. ":" .. tostring(g.id)
                end
                local curKey = table.concat(parts, "|")
                return curKey == contextEntriesKey
            end

            -- On cold login / first interaction, selecting in the same frame as GOSSIP_SHOW
            -- can be ignored by the client. Debug printing incidentally delays enough to
            -- make it work, so we explicitly do a small guarded re-attempt sequence.
            if C_Timer and C_Timer.After then
                -- Always try immediately first (same event frame) to avoid timing/race issues
                -- where delayed calls get ignored unless debug printing slows execution down.
                if SameGossipStillOpen() then
                    pcall(fn, id)
                end

                local delays = { 0, 0.06, 0.18 }
                if isFirstSelectSinceLogin then
                    -- Older clients/first interaction sometimes need a longer settle.
                    delays[#delays + 1] = (retryDelay and retryDelay > 0) and retryDelay or 0.40
                    delays[#delays + 1] = 0.65
                end

                for _, d in ipairs(delays) do
                    C_Timer.After(d, function()
                        if SameGossipStillOpen() then
                            pcall(fn, id)
                        end
                    end)
                end
                return true
            end

            if SameGossipStillOpen() then
                return pcall(fn, id)
            end
            return false
        end

        if entry.kind == "option" then
            if not (C_GossipInfo and C_GossipInfo.SelectOption) then
                return false
            end
            return SelectNextFrame(C_GossipInfo.SelectOption, entry.id, 0.20)
        elseif entry.kind == "availableQuest" then
            if not (C_GossipInfo and C_GossipInfo.SelectAvailableQuest) then
                return false
            end
            return SelectNextFrame(C_GossipInfo.SelectAvailableQuest, entry.id, 0.20)
        elseif entry.kind == "activeQuest" then
            if not (C_GossipInfo and C_GossipInfo.SelectActiveQuest) then
                return false
            end
            return SelectNextFrame(C_GossipInfo.SelectActiveQuest, entry.id, 0.20)
        end
        return false
    end

    local function EntryWantsCloseOnly(ruleEntry)
        if type(ruleEntry) ~= "table" then
            return false
        end
        local a = ruleEntry.action or ruleEntry.cmd
        if type(a) ~= "string" then
            return false
        end
        a = a:lower()
        return (a == "close" or a == "closegossip" or a == "closewindow")
    end

    local function EntryWantsCloseAfterSelect(ruleEntry)
        if type(ruleEntry) ~= "table" then
            return false
        end
        if ruleEntry.close == true or ruleEntry.closeGossip == true or ruleEntry.closeWindow == true then
            return true
        end
        local a = ruleEntry.after or ruleEntry.post
        if type(a) ~= "string" then
            return false
        end
        a = a:lower()
        return (a == "close" or a == "closegossip" or a == "closewindow")
    end

    local function EntryWantsXvendDelay(ruleEntry)
        if type(ruleEntry) ~= "table" then
            return nil
        end
        local x = ruleEntry.xvend
        if type(x) == "number" and x > 0 then
            return x
        end
        if type(x) == "string" then
            local n = tonumber(x)
            if n and n > 0 then
                return n
            end
        end
        return nil
    end

    local function ApplyMountUpSilentOff(ruleEntry)
        if type(ruleEntry) ~= "table" then
            return
        end
        if ruleEntry.mount ~= true and ruleEntry.flight ~= true then
            return
        end

        -- Dismount first (silent). Safety: don't dismount while flying/falling.
        if type(IsMounted) == "function" and IsMounted() then
            local flying = (type(IsFlying) == "function") and (IsFlying() and true or false) or false
            local falling = (type(IsFalling) == "function") and (IsFalling() and true or false) or false
            if not flying and not falling and type(Dismount) == "function" then
                pcall(Dismount)
            end
        end

        if type(AutoGossip_CharSettings) ~= "table" then
            return
        end

        AutoGossip_CharSettings.mountUpEnabledChar = false
        if ns and ns.SwitchesMU and type(ns.SwitchesMU.OnSettingsChanged) == "function" then
            pcall(ns.SwitchesMU.OnSettingsChanged)
        end
    end

    local function ScheduleFirstRunSelectConfirm(contextNpcID, contextEntriesKey)

        AutoGossip_CharSettings.mountUpEnabledChar = false
        if ns and ns.SwitchesMU and type(ns.SwitchesMU.OnSettingsChanged) == "function" then
            pcall(ns.SwitchesMU.OnSettingsChanged)
        end

        if ruleEntry.flight == true then
            StartFlightWatcher()
        end
    end

    local function ScheduleFirstRunSelectConfirm(contextNpcID, contextEntriesKey)
        if not (C_Timer and C_Timer.After) then
            return
        end

        selectConfirmToken = (selectConfirmToken or 0) + 1
        local token = selectConfirmToken

        local function SameGossipStillOpen()
            local curNpcID = GetCurrentRuleID()
            if not curNpcID or curNpcID ~= contextNpcID then
                return false
            end
            local curEntries = GetGossipDisplayEntries()
            if type(curEntries) ~= "table" or #curEntries == 0 then
                return false
            end
            return ComputeEntriesKey(curNpcID, curEntries) == contextEntriesKey
        end

                local function CheckAfter(delay)
            C_Timer.After(delay, function()
                if token ~= selectConfirmToken then
                    return
                end
                if not SameGossipStillOpen() then
                    return
                end
                -- Still the exact same gossip list after a selection attempt on first-run.
                -- Client sometimes ignores the first attempt; re-run silently a limited number of times.
                if GetConfirmTryCount() > 3 then
                    return
                end
                if ns and ns.Talk and type(ns.Talk.TryAutoSelect) == "function" then
                    ns.Talk.TryAutoSelect(true)
                end
            end)
        end

        CheckAfter(0.22)
        CheckAfter(0.48)
    end

    local function ArmAutoSelectAttemptGuard(contextEntriesKey, optionID)
        local attemptKey = tostring(contextEntriesKey) .. ":" .. tostring(optionID)
        local now2 = (GetTime and GetTime()) or 0

        if attemptKey ~= lastAutoSelectAttemptKey or (now2 - (lastAutoSelectAttemptAt or 0)) > 2.0 then
            lastAutoSelectAttemptKey = attemptKey
            lastAutoSelectAttemptAt = now2
            lastAutoSelectAttemptCount = 0

            -- Legacy globals used for the generic loop guard.
            lastAutoSelectKey = contextEntriesKey
            lastAutoSelectOptionID = optionID
            lastAutoSelectAt = now2
        end

        lastAutoSelectAttemptCount = (tonumber(lastAutoSelectAttemptCount) or 0) + 1
        return lastAutoSelectAttemptCount
    end

    local function ShouldBlockRepeatAttempt(contextEntriesKey, optionID)
        if lastAutoSelectKey ~= contextEntriesKey or lastAutoSelectOptionID ~= optionID then
            return false
        end

        local now2 = (GetTime and GetTime()) or 0
        local since = now2 - (tonumber(lastAutoSelectAt) or 0)
        if since >= 2.0 then
            return false
        end

        -- Allow a small burst of retries when the client ignores the first select
        -- (common when timing is tight and debug printing “fixes” it).
        if since < 1.0 then
            local attemptKey = tostring(contextEntriesKey) .. ":" .. tostring(optionID)
            if attemptKey == lastAutoSelectAttemptKey and (tonumber(lastAutoSelectAttemptCount) or 0) < 3 then
                return false
            end
        end

        return true
    end

    local LookupNpcBucket = ns and ns.LookupNpcBucket
    local LookupRuleEntry = ns and ns.LookupRuleEntry
    local IsDisabled = ns and ns.IsDisabled
    local IsDisabledAccOnChar = ns and ns.IsDisabledAccOnChar
    local IsDisabledDB = ns and ns.IsDisabledDB
    local IsDisabledDBOnChar = ns and ns.IsDisabledDBOnChar

    -- Per-NPC quest gating (opt-in via NPC.__meta.stopIfQuestAvailable/TurnIn)
    --
    -- This is intentionally narrow: it only suppresses selecting "option" entries
    -- when a specific quest is being offered or is ready to turn in on that NPC.
    -- It does not auto-accept/turn-in quests.
    local function PlayerIsOnQuestID(questID)
        questID = tonumber(questID)
        if not questID then
            return false
        end

        if C_QuestLog and type(C_QuestLog.IsOnQuest) == "function" then
            local ok, on = pcall(C_QuestLog.IsOnQuest, questID)
            return ok and on and true or false
        end

        if C_QuestLog and type(C_QuestLog.GetLogIndexForQuestID) == "function" then
            local ok, idx = pcall(C_QuestLog.GetLogIndexForQuestID, questID)
            return ok and type(idx) == "number" and idx > 0
        end

        if type(GetQuestLogIndexByID) == "function" then
            local ok, idx = pcall(GetQuestLogIndexByID, questID)
            return ok and type(idx) == "number" and idx > 0
        end

        return false
    end

    local function QuestIsCompleted(questID)
        questID = tonumber(questID)
        if not questID then
            return false
        end

        if C_QuestLog and type(C_QuestLog.IsQuestFlaggedCompleted) == "function" then
            local ok, done = pcall(C_QuestLog.IsQuestFlaggedCompleted, questID)
            return ok and done and true or false
        end

        if type(IsQuestFlaggedCompleted) == "function" then
            local ok, done = pcall(IsQuestFlaggedCompleted, questID)
            return ok and done and true or false
        end

        return false
    end

    local function QuestReadyForTurnIn(questID)
        questID = tonumber(questID)
        if not questID then
            return false
        end

        if C_QuestLog and type(C_QuestLog.ReadyForTurnIn) == "function" then
            local ok, ready = pcall(C_QuestLog.ReadyForTurnIn, questID)
            return ok and ready and true or false
        end

        return false
    end

    local function GossipHasAvailableQuest(questID)
        questID = tonumber(questID)
        if not questID then
            return false
        end
        if not (C_GossipInfo and type(C_GossipInfo.GetAvailableQuests) == "function") then
            return false
        end
        for _, q in ipairs(C_GossipInfo.GetAvailableQuests() or {}) do
            local qid = tonumber((q and (q.questID or q.questId or q.id)) or (q and q[1]))
            if qid == questID then
                return true
            end
        end
        return false
    end

    local function GossipHasActiveQuest(questID)
        questID = tonumber(questID)
        if not questID then
            return false
        end
        if not (C_GossipInfo and type(C_GossipInfo.GetActiveQuests) == "function") then
            return false
        end
        for _, q in ipairs(C_GossipInfo.GetActiveQuests() or {}) do
            local qid = tonumber((q and (q.questID or q.questId or q.id)) or (q and q[1]))
            if qid == questID then
                return true
            end
        end
        return false
    end

    local function GossipActiveQuestIsTurnInReady(questID)
        questID = tonumber(questID)
        if not questID then
            return false
        end
        if not (C_GossipInfo and type(C_GossipInfo.GetActiveQuests) == "function") then
            return false
        end

        for _, q in ipairs(C_GossipInfo.GetActiveQuests() or {}) do
            local qid = tonumber((q and (q.questID or q.questId or q.id)) or (q and q[1]))
            if qid == questID then
                local isComplete = q and q.isComplete
                if isComplete == true or isComplete == 1 then
                    return true
                end
                if isComplete == nil and QuestReadyForTurnIn(questID) then
                    return true
                end
            end
        end

        return false
    end

    local function GetStopIfQuestAvailableSet(npcTable)
        if type(npcTable) ~= "table" then
            return nil
        end
        local meta = rawget(npcTable, "__meta")
        if type(meta) ~= "table" then
            return nil
        end
        local v = rawget(meta, "stopIfQuestAvailable")
        if v == nil then
            return nil
        end

        local set = {}
        if type(v) == "number" or type(v) == "string" then
            local q = tonumber(v)
            if q and q > 0 then
                set[q] = true
            end
            return next(set) and set or nil
        end

        if type(v) == "table" then
            for k, vv in pairs(v) do
                local q = tonumber(type(k) == "number" and vv or k)
                if q and q > 0 then
                    set[q] = true
                elseif vv == true then
                    local q2 = tonumber(k)
                    if q2 and q2 > 0 then
                        set[q2] = true
                    end
                end
            end
            return next(set) and set or nil
        end

        return nil
    end

    local function GetIgnoreIfQuestAvailableSet(npcTable)
        if type(npcTable) ~= "table" then
            return nil
        end
        local meta = rawget(npcTable, "__meta")
        if type(meta) ~= "table" then
            return nil
        end
        local v = rawget(meta, "ignoreIfQuestAvailable")
        if v == nil then
            return nil
        end

        local set = {}
        if type(v) == "number" or type(v) == "string" then
            local q = tonumber(v)
            if q and q > 0 then
                set[q] = true
            end
        elseif type(v) == "table" then
            for k, vv in pairs(v) do
                local q = tonumber(type(k) == "number" and vv or k)
                if q and q > 0 then
                    set[q] = true
                elseif vv == true then
                    local q2 = tonumber(k)
                    if q2 and q2 > 0 then
                        set[q2] = true
                    end
                end
            end
        end

        return next(set) and set or nil
    end

    local function GetStopIfQuestTurnInSet(npcTable)
        if type(npcTable) ~= "table" then
            return nil
        end
        local meta = rawget(npcTable, "__meta")
        if type(meta) ~= "table" then
            return nil
        end

        local v = rawget(meta, "stopIfQuestTurnIn")
        if v == nil then
            v = rawget(meta, "stopIfQuestReadyForTurnIn")
        end
        if v == nil then
            return nil
        end

        local set = {}
        if type(v) == "number" or type(v) == "string" then
            local q = tonumber(v)
            if q and q > 0 then
                set[q] = true
            end
            return next(set) and set or nil
        end

        if type(v) == "table" then
            for k, vv in pairs(v) do
                local q = tonumber(type(k) == "number" and vv or k)
                if q and q > 0 then
                    set[q] = true
                elseif vv == true then
                    local q2 = tonumber(k)
                    if q2 and q2 > 0 then
                        set[q2] = true
                    end
                end
            end
            return next(set) and set or nil
        end

        return nil
    end

    local function MergeQuestSet(dst, src)
        if type(dst) ~= "table" or type(src) ~= "table" then
            return
        end
        for q in pairs(src) do
            dst[q] = true
        end
    end

    local function ShouldBlockOptionAutoSelectForNpc(targetNpcID)
        local mergedAvailable = {}
        local mergedTurnIn = {}

        if type(LookupNpcBucket) == "function" then
            MergeQuestSet(mergedAvailable, GetStopIfQuestAvailableSet(LookupNpcBucket(AutoGossip_Char, targetNpcID)) or {})
            MergeQuestSet(mergedTurnIn, GetStopIfQuestTurnInSet(LookupNpcBucket(AutoGossip_Char, targetNpcID)) or {})

            MergeQuestSet(mergedAvailable, GetStopIfQuestAvailableSet(LookupNpcBucket(AutoGossip_Acc, targetNpcID)) or {})
            MergeQuestSet(mergedTurnIn, GetStopIfQuestTurnInSet(LookupNpcBucket(AutoGossip_Acc, targetNpcID)) or {})
        end

        MergeQuestSet(mergedAvailable, GetStopIfQuestAvailableSet(GetDbNpcTable(targetNpcID)) or {})
        MergeQuestSet(mergedTurnIn, GetStopIfQuestTurnInSet(GetDbNpcTable(targetNpcID)) or {})

        if next(mergedAvailable) == nil and next(mergedTurnIn) == nil then
            return false, nil, nil
        end

        for questID in pairs(mergedAvailable) do
            if GossipHasAvailableQuest(questID)
                and (not GossipHasActiveQuest(questID))
                and (not PlayerIsOnQuestID(questID)) then
                return true, questID, "available"
            end
        end

        for questID in pairs(mergedTurnIn) do
            if GossipActiveQuestIsTurnInReady(questID) then
                return true, questID, "turnin"
            end
        end

        return false, nil, nil
    end

    local optionGate, optionGateQuestID, optionGateWhy = ShouldBlockOptionAutoSelectForNpc(npcID)
    if optionGate and debug then
        Debug("Auto-select suppressed (quest gate: " .. tostring(optionGateWhy) .. " questID=" .. tostring(optionGateQuestID) .. ")")
    end

    local function ConsiderCandidate(state, g, id, ruleEntry, pr)
        local isRandom = type(ruleEntry) == "table" and ruleEntry.random == true
        if state.bestG == nil or pr > (state.bestPrio or 0) then
            state.bestG, state.bestID, state.bestEntry, state.bestPrio = g, id, ruleEntry, pr
            state.randomPool = isRandom and { { g = g, id = id, entry = ruleEntry } } or {}
        elseif pr == state.bestPrio and isRandom and type(state.randomPool) == "table" and #state.randomPool > 0 then
            state.randomPool[#state.randomPool + 1] = { g = g, id = id, entry = ruleEntry }
        end
    end

    local function PickRandomCandidate(state)
        if type(state.randomPool) ~= "table" or #state.randomPool == 0 then return end
        local pick = state.randomPool[math.random(1, #state.randomPool)]
        state.bestG, state.bestID, state.bestEntry = pick.g, pick.id, pick.entry
    end

    local ignoredAvailableQuests = {}
    if type(LookupNpcBucket) == "function" then
        MergeQuestSet(ignoredAvailableQuests, GetIgnoreIfQuestAvailableSet(LookupNpcBucket(AutoGossip_Char, npcID)) or {})
        MergeQuestSet(ignoredAvailableQuests, GetIgnoreIfQuestAvailableSet(LookupNpcBucket(AutoGossip_Acc, npcID)) or {})
    end
    MergeQuestSet(ignoredAvailableQuests, GetIgnoreIfQuestAvailableSet(GetDbNpcTable(npcID)) or {})

    -- Prefer character rules over account rules, then DB pack.
    for _, scope in ipairs({ "char", "acc" }) do
        local db = (scope == "acc") and AutoGossip_Acc or AutoGossip_Char
        local npcTable = (type(LookupNpcBucket) == "function") and LookupNpcBucket(db, npcID) or nil
        if npcTable then
            local state = { randomPool = {} }
            for _, g in ipairs(entries) do
                local id = g and g.id
                if g and g.kind == "availableQuest" and ignoredAvailableQuests[tonumber(id)] then
                    if debug then
                        Debug("Match ignored (ignoreIfQuestAvailable): " .. tostring(npcID) .. ":" .. tostring(id))
                    end
                elseif optionGate and g and g.kind == "option" then
                    -- Quest gate active: do not auto-select option entries.
                    -- This intentionally leaves the gossip open for manual quest accept/turn-in.
                else
                local ruleEntry = (id and type(LookupRuleEntry) == "function") and LookupRuleEntry(npcTable, id) or nil
                if ruleEntry ~= nil then
                    if type(IsDisabled) == "function" and IsDisabled(scope, npcID, id) then
                        Debug("Match blocked (" .. scope .. " disabled): " .. tostring(npcID) .. ":" .. tostring(id))
                    elseif scope == "acc" and type(IsDisabledAccOnChar) == "function" and IsDisabledAccOnChar(npcID, id) then
                        Debug("Match blocked (acc disabled on this char): " .. tostring(npcID) .. ":" .. tostring(id))
                    else
                        -- Manual-only rules: keep them for popup scoping, but do not auto-select.
                        if type(ruleEntry) == "table" then
                            local t = tostring(ruleEntry.type or "")
                            local noAuto = (ruleEntry.noAuto == true) or (ruleEntry.manual == true) or (t ~= "" and t:lower() == "manual")
                            if noAuto then
                                if debug then
                                    Debug("Match ignored (manual): " .. tostring(npcID) .. ":" .. tostring(id))
                                end
                                ruleEntry = nil
                            end
                        end

                        if ruleEntry ~= nil then
                            local pr = 0
                            if not RuleAllowsAutoSelect(ruleEntry, npcID, id, g) then
                                if debug then
                                    Debug("Match ignored (condition false): " .. tostring(npcID) .. ":" .. tostring(id))
                                end
                                ruleEntry = nil
                            elseif type(ruleEntry) == "table" then
                                pr = tonumber(ruleEntry.prio or ruleEntry.order or ruleEntry.priority) or 0
                            end

                            if ruleEntry ~= nil then
                                ConsiderCandidate(state, g, id, ruleEntry, pr)
                                if debug then
                                    Debug(
                                        "Match ("
                                            .. scope
                                            .. ", "
                                            .. tostring(g.kind)
                                            .. ") prio="
                                            .. tostring(pr)
                                            .. ": "
                                            .. tostring(npcID)
                                            .. ":"
                                            .. tostring(id)
                                    )
                                end
                            end
                        end
                    end
                end
                end
            end

            PickRandomCandidate(state)
            local bestG, bestID, bestEntry, bestPrio = state.bestG, state.bestID, state.bestEntry, state.bestPrio
            if bestG and bestID then
                -- Loop guard: prevent infinite reselection loops when the game returns you
                -- to the same gossip list, but allow a small retry burst when the client
                -- ignores the first select.
                if bestG.kind == "option" and ShouldBlockRepeatAttempt(entriesKey, bestID) then
                    Debug("Blocked (repeat selection): " .. tostring(npcID) .. ":" .. tostring(bestID))
                    return false, "blocked"
                end

                lastSelectAt = now

                if EntryWantsCloseOnly(bestEntry) then
                    Debug(
                        "Closing gossip ("
                            .. scope
                            .. ", "
                            .. tostring(bestG.kind)
                            .. ") prio="
                            .. tostring(bestPrio or 0)
                            .. ": "
                            .. tostring(npcID)
                            .. ":"
                            .. tostring(bestID)
                    )
                    if C_Timer and C_Timer.After then
                        C_Timer.After(0, CloseGossipWindow)
                    else
                        CloseGossipWindow()
                    end
                    return true, "closed"
                end

                Debug(
                    "Selecting ("
                        .. scope
                        .. ", "
                        .. tostring(bestG.kind)
                        .. ") prio="
                        .. tostring(bestPrio or 0)
                        .. ": "
                        .. tostring(npcID)
                        .. ":"
                        .. tostring(bestID)
                )
                ApplyMountUpSilentOff(bestEntry)
                if bestG.kind == "option" then
                    NoteLastGossipSelection(npcID, bestID, bestEntry)
                    if ns.Talk and type(ns.Talk.PrintSelectedRuleMessage) == "function" then
                        ns.Talk.PrintSelectedRuleMessage(bestEntry)
                    end
                end
                local isFirst = firstAutoSelectSinceLogin and true or false
                firstAutoSelectSinceLogin = false
                if bestG.kind == "option" then
                    local n = ArmAutoSelectAttemptGuard(entriesKey, bestID)
                    if (not isRetry) and n == 1 then
                        ScheduleFirstRunSelectConfirm(npcID, entriesKey)
                    end
                end

                if SelectEntry(bestG, npcID, entriesKey, isFirst) then
                    if type(bestEntry) == "table" and ns and ns.Talk and type(ns.Talk.CacheSet) == "function" then
                        local key = bestEntry.cacheKey or bestEntry.cacheSet or bestEntry.cache
                        if type(key) == "string" and key ~= "" then
                            local v = bestEntry.cacheValue
                            if v == nil then
                                v = true
                            end
                            pcall(ns.Talk.QueueCacheSet, key, v, bestID)
                        end
                    end
                    if EntryWantsCloseAfterSelect(bestEntry) then
                        local d = isFirst and 0.65 or 0.35
                        if C_Timer and C_Timer.After then
                            C_Timer.After(d, CloseGossipWindow)
                        else
                            CloseGossipWindow()
                        end
                    elseif EntryWantsXvendDelay(bestEntry) then
                        local d = EntryWantsXvendDelay(bestEntry)
                        if C_Timer and C_Timer.After then
                            C_Timer.After(d, CloseMerchantWindow)
                        else
                            CloseMerchantWindow()
                        end
                    end
                    return true, "selected"
                end
                Debug("Select failed (" .. tostring(bestG.kind) .. "): " .. tostring(npcID) .. ":" .. tostring(bestID))
                return false, "blocked"
            end
        end
    end

    local dbNpc = GetDbNpcTable(npcID)
    if dbNpc then
        local state = { randomPool = {} }
        for _, g in ipairs(entries) do
            local id = g and g.id
            if optionGate and g and g.kind == "option" then
                -- Quest gate active: do not auto-select option entries.
            else
            local ruleEntry = (id and type(LookupRuleEntry) == "function") and LookupRuleEntry(dbNpc, id) or nil
            if ruleEntry ~= nil then
                if type(IsDisabledDB) == "function" and IsDisabledDB(npcID, id) then
                    Debug("DB match blocked (disabled): " .. tostring(npcID) .. ":" .. tostring(id))
                elseif type(IsDisabledDBOnChar) == "function" and IsDisabledDBOnChar(npcID, id) then
                    Debug("DB match blocked (disabled on this char): " .. tostring(npcID) .. ":" .. tostring(id))
                else
                    -- Manual-only DB rules: keep them for popup scoping, but do not auto-select.
                    if type(ruleEntry) == "table" then
                        local t = tostring(ruleEntry.type or "")
                        local noAuto = (ruleEntry.noAuto == true) or (ruleEntry.manual == true) or (t ~= "" and t:lower() == "manual")
                        if noAuto then
                            if debug then
                                Debug("DB match ignored (manual): " .. tostring(npcID) .. ":" .. tostring(id))
                            end
                            ruleEntry = nil
                        end
                    end

                    if ruleEntry ~= nil then
                        local pr = 0
                        if not RuleAllowsAutoSelect(ruleEntry, npcID, id, g) then
                            if debug then
                                Debug("DB match ignored (condition false): " .. tostring(npcID) .. ":" .. tostring(id))
                            end
                            ruleEntry = nil
                        elseif type(ruleEntry) == "table" then
                            pr = tonumber(ruleEntry.prio or ruleEntry.order or ruleEntry.priority) or 0
                        end

                        if ruleEntry ~= nil then
                            ConsiderCandidate(state, g, id, ruleEntry, pr)
                            if debug then
                                Debug("DB match (" .. tostring(g.kind) .. ") prio=" .. tostring(pr) .. ": " .. tostring(npcID) .. ":" .. tostring(id))
                            end
                        end
                    end
                end
            end
            end
        end

        PickRandomCandidate(state)
        local bestG, bestID, bestEntry, bestPrio = state.bestG, state.bestID, state.bestEntry, state.bestPrio
        if bestG and bestID then
            -- Loop guard: prevent infinite reselection loops when the game returns you
            -- to the same gossip list, but allow a small retry burst when the client
            -- ignores the first select.
            if bestG.kind == "option" and ShouldBlockRepeatAttempt(entriesKey, bestID) then
                Debug("Blocked (repeat selection): " .. tostring(npcID) .. ":" .. tostring(bestID))
                return false, "blocked"
            end

            lastSelectAt = now

            if EntryWantsCloseOnly(bestEntry) then
                Debug(
                    "Closing gossip (DB, "
                        .. tostring(bestG.kind)
                        .. ") prio="
                        .. tostring(bestPrio or 0)
                        .. ": "
                        .. tostring(npcID)
                        .. ":"
                        .. tostring(bestID)
                )
                if C_Timer and C_Timer.After then
                    C_Timer.After(0, CloseGossipWindow)
                else
                    CloseGossipWindow()
                end
                return true, "closed"
            end

            Debug(
                "Selecting (DB, "
                    .. tostring(bestG.kind)
                    .. ") prio="
                    .. tostring(bestPrio or 0)
                    .. ": "
                    .. tostring(npcID)
                    .. ":"
                    .. tostring(bestID)
            )
            ApplyMountUpSilentOff(bestEntry)
            if bestG.kind == "option" then
                NoteLastGossipSelection(npcID, bestID, bestEntry)
                if ns.Talk and type(ns.Talk.PrintSelectedRuleMessage) == "function" then
                    ns.Talk.PrintSelectedRuleMessage(bestEntry)
                end
            end
            local isFirst = firstAutoSelectSinceLogin and true or false
            firstAutoSelectSinceLogin = false
            if bestG.kind == "option" then
                local n = ArmAutoSelectAttemptGuard(entriesKey, bestID)
                if (not isRetry) and n == 1 then
                    ScheduleFirstRunSelectConfirm(npcID, entriesKey)
                end
            end

            if SelectEntry(bestG, npcID, entriesKey, isFirst) then
                if type(bestEntry) == "table" and ns and ns.Talk and type(ns.Talk.CacheSet) == "function" then
                    local key = bestEntry.cacheKey or bestEntry.cacheSet or bestEntry.cache
                    if type(key) == "string" and key ~= "" then
                        local v = bestEntry.cacheValue
                        if v == nil then
                            v = true
                        end
                        pcall(ns.Talk.QueueCacheSet, key, v, bestID)
                    end
                end
                if EntryWantsCloseAfterSelect(bestEntry) then
                    local d = isFirst and 0.65 or 0.35
                    if C_Timer and C_Timer.After then
                        C_Timer.After(d, CloseGossipWindow)
                    else
                        CloseGossipWindow()
                    end
                end
                return true, "selected"
            end
            Debug("Select failed (DB, " .. tostring(bestG.kind) .. "): " .. tostring(npcID) .. ":" .. tostring(bestID))
            return false, "blocked"
        end
    end

    Debug("No matching enabled rules")
    return false, "no-match"
end

function ns.Talk.ScheduleGossipRetry()
    if not (C_Timer and C_Timer.After) then
        return
    end

    if ns and ns.Talk and type(ns.Talk.EnsureEngineInitialized) == "function" then
        ns.Talk.EnsureEngineInitialized()
    end

    gossipRetryToken = (gossipRetryToken or 0) + 1
    local token = gossipRetryToken

    local function RetryAfter(delay)
        C_Timer.After(delay, function()
            if token ~= gossipRetryToken then
                return
            end
            if ns and ns.Talk and type(ns.Talk.TryAutoSelect) == "function" then
                ns.Talk.TryAutoSelect(true)
            end
        end)
    end

    -- Give a successful selection time to transition before reevaluating rules.
    -- A faster retry can observe the cache value written by the first selection
    -- while the original gossip list is still open and select the opposite rule.
    RetryAfter(0.35)
    RetryAfter(0.80)
    RetryAfter(1.40)
    RetryAfter(2.20)
end

local lastPrintOnShowAt = 0
local lastPrintOnShowKey = nil
local PRINT_ON_SHOW_DEBOUNCE_WINDOW = 0.75

function ns.Talk.PrintCurrentOptions(debounce)
    if not (C_GossipInfo and C_GossipInfo.GetOptions) then
        PrintPrefixed("Gossip API not available")
        return
    end

    if ns and ns.Talk and type(ns.Talk.InitSV) == "function" then
        ns.Talk.InitSV()
    end
    local minOptions = tonumber(AutoGossip_UI and AutoGossip_UI.printOnShowMinOptions) or 2
    minOptions = math.floor(minOptions)
    if minOptions < 1 then
        minOptions = 1
    end

    local options = C_GossipInfo.GetOptions() or {}
    local optionCount = #options
    -- Avoid chat spam: by default, skip single-option NPCs.
    if optionCount < minOptions then
        return
    end

    local function GetPlayerContinentNameForHeader()
        if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetMapInfo) then
            return ""
        end
        local mapID = C_Map.GetBestMapForUnit("player")
        local safety = 0
        while mapID and safety < 30 do
            local info = C_Map.GetMapInfo(mapID)
            if not info then
                break
            end
            if Enum and Enum.UIMapType and info.mapType == Enum.UIMapType.Continent then
                local name = info.name or ""
                -- Some APIs/overrides may include commas in continent names; normalize to spaces.
                if type(name) == "string" and name:find(",", 1, true) then
                    name = name:gsub("%s*,%s*", " ")
                    name = name:gsub("%s%s+", " ")
                    name = name:gsub("^%s+", ""):gsub("%s+$", "")
                end
                return name
            end
            mapID = info.parentMapID
            safety = safety + 1
        end
        return ""
    end

    local function GetPlayerZoneNameForHeader()
        if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetMapInfo) then
            return ""
        end
        local mapID = C_Map.GetBestMapForUnit("player")
        local safety = 0
        while mapID and safety < 30 do
            local info = C_Map.GetMapInfo(mapID)
            if not info then
                break
            end
            if Enum and Enum.UIMapType and info.mapType == Enum.UIMapType.Zone then
                return info.name or ""
            end
            mapID = info.parentMapID
            safety = safety + 1
        end
        return ""
    end

    local function GetLocationTextForHeader()
        local zone = GetPlayerZoneNameForHeader()
        if zone == "" then
            zone = (GetRealZoneText and GetRealZoneText()) or ((GetZoneText and GetZoneText()) or "")
        end
        local continent = GetPlayerContinentNameForHeader()
        if zone ~= "" and continent ~= "" then
            return zone .. ", " .. continent
        end
        return zone ~= "" and zone or (continent ~= "" and continent or "")
    end

    local npcID = GetCurrentDisplayNpcID()
    local npcName = GetCurrentNpcName()
    if IsSecretString(npcName) then
        npcName = ""
    end
    npcName = npcName or ""

    -- Print-on-show is primarily used for building rules; if we don't have the NPC ID yet,
    -- skip so we don't double-print when the ID becomes available a fraction later.
    -- Exception: in instances NPC IDs are no longer visible in GUIDs, so the ID will
    -- never arrive — proceed so the map-ID fallback can still print.
    if debounce and not npcID then
        local inInstance = false
        if type(IsInInstance) == "function" then
            local ok, inst = pcall(IsInInstance)
            inInstance = ok and inst == true
        end
        if not inInstance then
            return
        end
    end

    -- Debounce only for Print-on-show. Both GOSSIP_SHOW and
    -- PLAYER_INTERACTION_MANAGER_FRAME_SHOW can fire for the same interaction.
    if debounce then
        local ids = {}
        for _, opt in ipairs(options) do
            local optionID = opt and opt.gossipOptionID
            if optionID then
                ids[#ids + 1] = optionID
            end
        end
        table.sort(ids)
        local key = tostring(optionCount) .. ":" .. table.concat(ids, ",")

        local now = (GetTime and GetTime()) or 0
        if lastPrintOnShowKey == key and (now - (lastPrintOnShowAt or 0)) < PRINT_ON_SHOW_DEBOUNCE_WINDOW then
            return
        end
        lastPrintOnShowKey = key
        lastPrintOnShowAt = now
    end

    local mapIDFallback = nil
    local mapLabel = ""
    if not npcID and C_Map and type(C_Map.GetBestMapForUnit) == "function" then
        local ok, mid = pcall(C_Map.GetBestMapForUnit, "player")
        if ok then
            mapIDFallback = tonumber(mid)
            if mapIDFallback and mapIDFallback > 0 then
                local ok2, info = pcall(C_Map.GetMapInfo, mapIDFallback)
                if ok2 and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then
                    mapLabel = info.name
                end
            end
        end
    end

    if npcID then
        PrintPrefixed(string.format("NPC:  %s (%d)", npcName, npcID))
    elseif mapIDFallback then
        PrintPrefixed(string.format("MAP:  %s (%d)", mapLabel ~= "" and mapLabel or (npcName ~= "" and npcName or "?"), math.floor(mapIDFallback)))
    end

    do
        local locText = GetLocationTextForHeader()
        if IsSecretString(locText) then
            locText = ""
        end
        if type(locText) == "string" and locText ~= "" then
            PrintPrefixed("LOC:  " .. locText)
        end
    end

    local HasRule = ns and ns.HasRule
    local HasDbRule = ns and ns.HasDbRule
    local IsDisabled = ns and ns.IsDisabled
    local IsDisabledDB = ns and ns.IsDisabledDB
    local IsDisabledDBOnChar = ns and ns.IsDisabledDBOnChar

    -- Falls back to the current MAP rule key so MAP-sourced OIDs get the same
    -- green highlight NPC-sourced OIDs already get.
    local ruleID = npcID or GetCurrentRuleID()

    for _, opt in ipairs(options) do
        if opt and opt.gossipOptionID then
            local optName = opt.name
            if IsSecretString(optName) then
                optName = ""
            end
            local optionID = opt.gossipOptionID
            local isSet = false
            if ruleID and optionID then
                if type(HasRule) == "function" and type(IsDisabled) == "function" and HasRule("char", ruleID, optionID) and (not IsDisabled("char", ruleID, optionID)) then
                    isSet = true
                elseif type(HasRule) == "function" and type(IsDisabled) == "function" and HasRule("acc", ruleID, optionID) and (not IsDisabled("acc", ruleID, optionID)) then
                    isSet = true
                elseif type(HasDbRule) == "function" and type(IsDisabledDB) == "function" and type(IsDisabledDBOnChar) == "function" and HasDbRule(ruleID, optionID) and (not IsDisabledDB(ruleID, optionID)) and (not IsDisabledDBOnChar(ruleID, optionID)) then
                    isSet = true
                end
            end

            if isSet then
                PrintPrefixed(string.format("OID:  |cff00ff00%d|r  %s", optionID, optName or ""))
            else
                PrintPrefixed(string.format("OID:  %d  %s", optionID, optName or ""))
            end
        end
    end
end

local lastDebugPrintAt = 0
local lastDebugPrintKey = nil

function ns.Talk.PrintDebugOptionsOnShow(skipOptionLines)
    if ns and ns.Talk and type(ns.Talk.InitSV) == "function" then
        ns.Talk.InitSV()
    end

    if not (C_GossipInfo and C_GossipInfo.GetOptions) then
        return
    end

    local options = C_GossipInfo.GetOptions() or {}

    local npcID = GetCurrentDisplayNpcID()
    local npcName = GetCurrentNpcName()
    if IsSecretString(npcName) then
        npcName = ""
    end
    npcName = npcName or ""

    -- Debounce: both GOSSIP_SHOW and PLAYER_INTERACTION_MANAGER_FRAME_SHOW can fire for the
    -- same interaction, which would otherwise print the same block twice.
    do
        local ids = {}
        for _, opt in ipairs(options) do
            local optionID = opt and opt.gossipOptionID
            if optionID then
                ids[#ids + 1] = optionID
            end
        end
        table.sort(ids)
        local key = tostring(npcID or "?") .. ":" .. tostring(#options) .. ":" .. table.concat(ids, ",")

        local now = (GetTime and GetTime()) or 0
        if lastDebugPrintKey == key and (now - (lastDebugPrintAt or 0)) < 0.20 then
            return
        end
        lastDebugPrintKey = key
        lastDebugPrintAt = now
    end

    if npcID then
        PrintPrefixed(string.format("%s (%d)", npcName, npcID))
    else
        PrintPrefixed(string.format("%s (?)", npcName))
    end

    -- When Print-on-show is enabled, avoid printing a second OID list.
    -- The Print-on-show block already prints OIDs (with green highlighting), so here we only emit the header.
    if skipOptionLines then
        return
    end

    for _, opt in ipairs(options) do
        local optionID = opt and opt.gossipOptionID
        if optionID then
            local text = opt.name
            if IsSecretString(text) then
                text = ""
            end
            if type(text) ~= "string" or text == "" then
                text = "(no text)"
            end
            PrintPrefixed(string.format("OID:  %d  %s", optionID, text))
        end
    end
end

function ns.Talk.InitSV()
    if ns and type(ns._InitSV) == "function" then
        ns._InitSV()
    end
end

function ns.Talk.Print(msg)
    if ns and type(ns._Print) == "function" then
        ns._Print(msg)
        return
    end
    print("|cff00ccff[FGO]|r " .. tostring(msg))
end

-- Debug: print current standing for a faction without needing to open gossip (e.g. Valeera rep = 2744).
function ns.Talk.DebugPrintFactionRep(factionID)
    factionID = tonumber(factionID)
    if not factionID then
        PrintPrefixed("DebugPrintFactionRep: missing/invalid factionID")
        return
    end

    if not (C_Reputation and type(C_Reputation.GetFactionDataByID) == "function") then
        PrintPrefixed("DebugPrintFactionRep: C_Reputation.GetFactionDataByID unavailable")
        return
    end

    local ok, data = pcall(C_Reputation.GetFactionDataByID, factionID)
    if not ok or type(data) ~= "table" then
        PrintPrefixed("DebugPrintFactionRep: no data for faction " .. tostring(factionID))
        return
    end

    local renownLevel
    if C_MajorFactions and type(C_MajorFactions.GetMajorFactionData) == "function" then
        local okMajor, majorData = pcall(C_MajorFactions.GetMajorFactionData, factionID)
        if okMajor and type(majorData) == "table" then
            renownLevel = majorData.renownLevel
        end
    end

    local friendshipLevel, friendshipMax
    if C_GossipInfo and type(C_GossipInfo.GetFriendshipReputationRanks) == "function" then
        local okFriend, a, b = pcall(C_GossipInfo.GetFriendshipReputationRanks, factionID)
        if okFriend then
            if type(a) == "table" then
                friendshipLevel, friendshipMax = a.currentLevel, a.maxLevel
            elseif type(a) == "number" then
                friendshipLevel, friendshipMax = a, b
            end
        end
    end

    local paragonLevel, paragonValue, paragonThreshold
    if C_Reputation and type(C_Reputation.IsFactionParagon) == "function" and type(C_Reputation.GetFactionParagonInfo) == "function" then
        local okIs, isParagon = pcall(C_Reputation.IsFactionParagon, factionID)
        if okIs and isParagon then
            local okInfo, currentValue, threshold = pcall(C_Reputation.GetFactionParagonInfo, factionID)
            if okInfo and type(currentValue) == "number" and type(threshold) == "number" and threshold > 0 then
                paragonValue, paragonThreshold = currentValue, threshold
                paragonLevel = math.floor(currentValue / threshold)
            end
        end
    end

    local compareLevel = tonumber(renownLevel) or tonumber(friendshipLevel) or paragonLevel or tonumber(data.reaction)

    PrintPrefixed(string.format(
        "Faction %d (%s): compareLevel=%s renownLevel=%s friendship=%s/%s paragon=%s(%s/%s) reaction=%s standing=%s/%s",
        factionID,
        SafeToString(data.name),
        SafeToString(compareLevel),
        SafeToString(renownLevel),
        SafeToString(friendshipLevel),
        SafeToString(friendshipMax),
        SafeToString(paragonLevel),
        SafeToString(paragonValue),
        SafeToString(paragonThreshold),
        SafeToString(data.reaction),
        SafeToString(data.currentStanding),
        SafeToString(data.currentReactionThreshold or data.nextReactionThreshold)
    ))
end

SLASH_FGOVALEERA1 = "/fgovaleera"
---@diagnostic disable-next-line: duplicate-set-field
SlashCmdList["FGOVALEERA"] = function()
    ns.Talk.DebugPrintFactionRep(2744)
end
