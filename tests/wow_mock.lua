-- Minimal, strict WoW API mock for headless tests (Lua 5.1), modeled on Tazu's and Gunnar's.
-- Undefined globals raise an error so typos and unmocked APIs surface here
-- instead of in the client. Optional APIs the addon feature-tests are listed in
-- OPTIONAL and read as nil.
local M = {}

M.texts = {}       -- every SetText call, for assertions
M.events = {}      -- frames registered per event
M.timers = {}
M.tickers = {}     -- every C_Timer.NewTicker (cancelled ones keep .cancelled = true)
M.popups = {}      -- StaticPopup_Show calls: { which, a1, a2, data }
M.hidden = {}      -- StaticPopup_Hide calls

local S = {}
M.state = S
function M.Reset()
    local items = S.items -- item fixtures survive a reset
    for k in pairs(S) do S[k] = nil end
    S.level, S.race, S.raceFile, S.class, S.faction, S.money = 12, "Undead", "Scourge", "WARLOCK", "Horde", 123456
    S.projectId, S.combat, S.time = 18, false, 1000
    S.inventory = {}   -- slot -> itemID (16 main hand, 20-23 bags)
    S.bags = {}        -- bag -> { size = n, family = f, items = { [slot] = { id, count } } }
    S.bags[0] = { size = 16, items = {} }
    S.cooldowns = {}   -- itemID -> { start, duration }
    S.imbue = false    -- main-hand temporary enchant
    S.player = { health = 500, healthMax = 500, mana = 600, manaMax = 600 }
    S.targetAuras = {} -- spell name -> { expirationTime } (my debuffs on the target)
    S.targetAurasSecret = false
    S.party = {}       -- party unit -> { auras = { [name] = true } }
    S.taxi, S.deadOrGhost = false, false
    S.items = items or {} -- itemID -> { name, classID, subclassID, subType, stack, sellPrice, icon }
    S.tooltips = {}    -- "bag:slot" -> { "line", ... }
    S.pet = nil        -- { name, family, health, healthMax, mana, manaMax, dead, secret }
    S.cursor = nil     -- itemID on the cursor
    S.spells = {}      -- known spell name -> true
    S.auras = {}       -- player buff name -> true (S.aurasSecret = true hides them)
    S.quests = {}      -- questID -> true (completed)
    S.target = nil     -- { hostile = true, dead, guid }
    S.mounted = false
    M.popups, M.hidden, M.texts = {}, {}, {}
end
M.Reset()

local function newObject(kind)
    local o = { __kind = kind, __shown = true, __scripts = {}, __w = 100, __h = 20 }
    return setmetatable(o, {
        __index = function(t, k)
            if k == "SetText" then
                return function(self, s) self.__text = s table.insert(M.texts, tostring(s or "")) end
            elseif k == "GetText" then
                return function(self) return self.__text end
            elseif k == "SetScript" then
                return function(self, ev, fn) self.__scripts[ev] = fn end
            elseif k == "GetScript" then
                return function(self, ev) return self.__scripts[ev] end
            elseif k == "HookScript" then
                return function(self, ev, fn) self.__scripts[ev] = fn end
            elseif k == "RegisterEvent" or k == "RegisterUnitEvent" then
                return function(self, ev)
                    M.events[ev] = M.events[ev] or {}
                    for _, f in ipairs(M.events[ev]) do if f == self then return end end
                    table.insert(M.events[ev], self)
                end
            elseif k == "UnregisterEvent" then
                return function(self, ev)
                    for i, f in ipairs(M.events[ev] or {}) do if f == self then table.remove(M.events[ev], i) return end end
                end
            elseif k == "UnregisterAllEvents" then
                return function(self)
                    for _, list in pairs(M.events) do
                        for i = #list, 1, -1 do if list[i] == self then table.remove(list, i) end end
                    end
                end
            elseif k == "IsEventRegistered" then
                return function(self, ev)
                    for _, f in ipairs(M.events[ev] or {}) do if f == self then return true end end
                    return false
                end
            elseif k == "Show" then
                return function(self) self.__shown = true if self.__scripts.OnShow then self.__scripts.OnShow(self) end end
            elseif k == "Hide" then
                return function(self) self.__shown = false end
            elseif k == "SetShown" then
                return function(self, v) if v then self:Show() else self:Hide() end end
            elseif k == "IsShown" or k == "IsVisible" then
                return function(self) return self.__shown end
            elseif k == "SetWidth" then
                return function(self, w) self.__w = w end
            elseif k == "SetHeight" then
                return function(self, h) self.__h = h end
            elseif k == "SetSize" then
                return function(self, w, h) self.__w, self.__h = w, h end
            elseif k == "GetWidth" then
                return function(self) return self.__w end
            elseif k == "GetHeight" then
                return function(self) return self.__h end
            elseif k == "GetStringHeight" then
                return function() return 14 end
            elseif k == "GetStringWidth" then
                return function(self) return #(tostring(self.__text or "")) * 6 end
            elseif k == "GetChecked" then
                return function(self) return self.__checked end
            elseif k == "SetChecked" then
                return function(self, v) self.__checked = v end
            elseif k == "GetFrameLevel" then
                return function() return 1 end
            elseif k == "GetPoint" then
                return function() return "CENTER", nil, "CENTER", 0, 0 end
            elseif k == "GetCenter" then
                return function() return 0, 0 end
            elseif k == "GetEffectiveScale" then
                return function() return 1 end
            elseif k == "SetAttribute" then
                return function(self, name, v) rawset(self, "__attr_" .. name, v == nil and false or v) end
            elseif k == "GetAttribute" then
                return function(self, name) local v = rawget(self, "__attr_" .. name) if v == false then return nil end return v end
            elseif k:match("^Create") then
                return function() return newObject(k) end
            elseif k:match("^Is") or k:match("^Can") then
                return function() return false end
            else
                return function() return nil end
            end
        end,
    })
end
M.newObject = newObject

function M.Fire(event, ...)
    for _, f in ipairs(M.events[event] or {}) do
        local fn = f.__scripts.OnEvent
        if fn then fn(f, event, ...) end
    end
end

function M.ActiveTickers()
    local n = 0
    for _, t in ipairs(M.tickers) do if not t.cancelled then n = n + 1 end end
    return n
end

function M.RunTimers()
    for _ = 1, 5 do
        local list = M.timers
        M.timers = {}
        if #list == 0 then return end
        for _, t in ipairs(list) do if not t.cancelled then t.fn() end end
    end
end

-- Helpers for building the world.
function M.Item(id, t) S.items[id] = t return id end
function M.Put(bag, slot, id, count) S.bags[bag] = S.bags[bag] or { size = 16, items = {} } S.bags[bag].items[slot] = { id = id, count = count or 1 } end
function M.Clear(bag, slot) S.bags[bag].items[slot] = nil end
function M.EquipBag(bag, id, size, family) S.inventory[19 + bag] = id S.bags[bag] = { size = size, family = family or 0, items = {} } end
function M.Link(id) return "|cffffffff|Hitem:" .. id .. "::::::::8:::::|h[" .. ((S.items[id] or {}).name or "?") .. "]|h|r" end

local G = {}

G.CreateFrame = function(kind, name) local f = newObject(kind) if name then _G[name] = f end return f end
G.UIParent = newObject("UIParent")
G.ChatFontNormal = newObject("Font")
G.Minimap = newObject("Minimap")
G.GameTooltip = newObject("GameTooltip")
G.UISpecialFrames = {}
G.StaticPopupDialogs = {}
G.StaticPopup_Show = function(which, a1, a2, data) table.insert(M.popups, { which = which, a1 = a1, a2 = a2, data = data }) end
G.StaticPopup_Hide = function(which) table.insert(M.hidden, which) end
G.SlashCmdList = {}
G.CLOSE = "Close"
G.Mixin = function(o, m) for k, v in pairs(m) do o[k] = v end return o end
G.BackdropTemplateMixin = {}
G.Settings = { RegisterCanvasLayoutCategory = function() return {} end, RegisterAddOnCategory = function() end }
G.SettingsPanel = newObject("SettingsPanel")
G.HideUIPanel = function() end
G.Enum = { TooltipDataType = { Item = 0 }, BagSlotFlags = { DisableAutoSort = 1 } }
G.TooltipDataProcessor = { AddTooltipPostCall = function(_, fn) M.tooltipHook = fn end }
G.C_Timer = {
    After = function(_, fn) table.insert(M.timers, { fn = fn }) end,
    NewTimer = function(_, fn) local t = { fn = fn, Cancel = function(self) self.cancelled = true end } table.insert(M.timers, t) return t end,
    NewTicker = function(_, fn)
        local t = { fn = fn, Cancel = function(self) self.cancelled = true end, IsCancelled = function(self) return self.cancelled end }
        table.insert(M.tickers, t)
        return t
    end,
}
G.C_AddOns = { GetAddOnMetadata = function() return "test" end }
G.NUM_BAG_SLOTS = 4

local function idOf(x) return tonumber(tostring(x):match("item:(%d+)")) or tonumber(x) end

G.C_Item = {
    GetItemInfoInstant = function(x)
        local id = idOf(x)
        local t = id and S.items[id]
        if not t then return nil end
        return id, "Type", t.subType or "Sub", t.equipLoc or "", t.icon or 134400, t.classID, t.subclassID
    end,
    GetItemInfo = function(x)
        local id = idOf(x)
        local t = id and S.items[id]
        if not t then return nil end
        return t.name, M.Link(id), t.quality or 1, t.ilvl or 5, t.minLevel or 1, "Type", t.subType or "Sub", t.stack or 1, t.equipLoc or "", t.icon or 134400, t.sellPrice or 0
    end,
    GetItemNameByID = function(id) return S.items[id] and S.items[id].name end,
    GetItemIconByID = function() return 134400 end,
    GetItemSubClassInfo = function(classID, sub)
        if classID == 6 and sub == 2 then return "Arrow" end
        if classID == 6 and sub == 3 then return "Bullet" end
        return "Sub"
    end,
    GetItemIDByGUID = function(guid) return tonumber(tostring(guid):match("^Item%-(%d+)")) end,
}
G.C_Container = {
    GetContainerNumSlots = function(bag) return S.bags[bag] and S.bags[bag].size or 0 end,
    GetContainerItemInfo = function(bag, slot)
        local it = S.bags[bag] and S.bags[bag].items[slot]
        if not it then return nil end
        return { itemID = it.id, stackCount = it.count, hyperlink = M.Link(it.id), quality = 1 }
    end,
    ContainerIDToInventoryID = function(bag) return 19 + bag end,
    GetContainerNumFreeSlots = function(bag)
        local b = S.bags[bag]
        if not b then return 0, 0 end
        local used = 0
        for _ in pairs(b.items) do used = used + 1 end
        return b.size - used, b.family or 0
    end,
    GetItemCooldown = function(id) local c = S.cooldowns[id] if c then return c[1], c[2], 1 end return 0, 0, 1 end,
}
G.C_TooltipInfo = {
    GetBagItem = function(bag, slot)
        local lines = S.tooltips[bag .. ":" .. slot]
        if not lines then return nil end
        local out = {}
        for i, l in ipairs(lines) do
            if type(l) == "table" then out[i] = { leftText = l[1], leftColor = l.color } else out[i] = { leftText = l } end
        end
        return { lines = out }
    end,
}
M.SPELL_NAMES = {}  -- spell id -> name (tests fill it for cast events)
G.C_Spell = {
    GetSpellName = function(id) return M.SPELL_NAMES[id] end,
    GetSpellInfo = function(name) if S.spells[name] then return { name = name, spellID = 1, iconID = 136243 } end return nil end,
    GetSpellTexture = function(x) return 136243 end,
}
G.C_SpellBook = { IsSpellKnown = function(id) return S.spellIds and S.spellIds[id] or false end }
G.C_UnitAuras = {
    GetAuraDataBySpellName = function(unit, name, filter)
        if unit == "target" then
            if S.targetAurasSecret then return M.SECRET end
            local a = S.target and S.targetAuras[name]
            return a and { name = name, expirationTime = a.expirationTime or 0 } or nil
        end
        if S.aurasSecret then return M.SECRET end
        if unit == "player" and S.auras[name] then return { name = name, expirationTime = 0 } end
        local p = S.party[unit]
        if p and p.auras[name] then return { name = name, expirationTime = 0 } end
        return nil
    end,
}
G.C_QuestLog = { IsQuestFlaggedCompleted = function(id) return S.quests[id] == true end }
G.UnitCanAttack = function(_, u) return u == "target" and S.target ~= nil and S.target.hostile ~= false end
G.UnitGUID = function(u) if u == "target" and S.target then return S.target.guid or "Creature-0-1" end return nil end
local function petOr(u, key, playerKey)
    if u == "pet" then
        if not S.pet then return nil end
        if S.pet.secret then return M.SECRET end
        return S.pet[key]
    end
    if u == "player" then return S.player[playerKey] end
    return nil
end
G.UnitHealth = function(u) return petOr(u, "health", "health") end
G.UnitHealthMax = function(u) return petOr(u, "healthMax", "healthMax") end
G.UnitPower = function(u) return petOr(u, "mana", "mana") end
G.UnitPowerMax = function(u) return petOr(u, "manaMax", "manaMax") end
G.UnitCreatureFamily = function(u) if u == "pet" and S.pet then if S.pet.secretFamily then return M.SECRET end return S.pet.family end return nil end
G.UnitIsDeadOrGhost = function() return S.deadOrGhost end
G.UnitOnTaxi = function() return S.taxi end
G.IsInGroup = function() return next(S.party) ~= nil end
G.IsInRaid = function() return false end
G.GetWeaponEnchantInfo = function() return S.imbue end
G.IsMounted = function() return S.mounted end
G.GetMoney = function() return S.money end
G.GetInventoryItemID = function(_, slot) return S.inventory[slot] end
G.HasPetUI = function() return S.pet ~= nil, false end
G.UnitExists = function(u)
    if u == "pet" then return S.pet ~= nil end
    if u == "target" then return S.target ~= nil end
    if S.party[u] then return true end
    return u == "player"
end
G.UnitName = function(u) if u == "pet" then return S.pet and S.pet.name end return "Ozzy" end
G.UnitIsDead = function(u)
    if u == "pet" then return S.pet and S.pet.dead or false end
    if u == "target" then return S.target and S.target.dead or false end
    return false
end
G.UnitClass = function() return S.class == "WARLOCK" and "Warlock" or "Other", S.class end
G.UnitLevel = function() return S.level end
G.UnitRace = function() return S.race, S.raceFile or (S.race:gsub(" ", "")) end
G.UnitFactionGroup = function() return S.faction, S.faction end
G.InCombatLockdown = function() return S.combat end
G.GetTime = function() return S.time end
G.GetCursorPosition = function() return 0, 0 end
G.GetCursorInfo = function() if S.cursor then return "item", S.cursor end return nil end
G.ClearCursor = function() S.cursor = nil end
G.IsShiftKeyDown = function() return false end
G.IsModifiedClick = function() return false end
G.ChatEdit_InsertLink = function() end
M.hooks = {}
G.hooksecurefunc = function(a, b, c)
    if type(a) == "table" then
        local orig = a[b]
        a[b] = function(...) local r = orig and orig(...) c(...) return r end
    else
        local orig = _G[a]
        M.hooks[a] = b
        rawset(_G, a, function(...) local r = orig and orig(...) b(...) return r end)
    end
end

-- Secret values (Forever's addon restrictions): an opaque sentinel that
-- issecretvalue() recognises once a test installs it.
M.SECRET = setmetatable({}, { __tostring = function() return "<secret>" end })
function M.InstallSecrets() rawset(_G, "issecretvalue", function(v) return v == M.SECRET end) end
function M.RemoveSecrets() rawset(_G, "issecretvalue", nil) end

local OPTIONAL = {
    issecretvalue = true, WOW_PROJECT_CAMELOT = true,
    OzzysAddonDB = true, OzzysAddonCharDB = true, OzzysAddonFrame = true, OzzysAddonPanel = true,
    OzzysAddonMinimapButton = true, OzzysAddonNotes = true, OzzysShardCounter = true, OzzysDotFrame = true,
    SLASH_OZZYSADDON1 = true, IsSpellKnown = true, IsPlayerSpell = true,
    OzzysWarlockBar = true, OzzysConsumablesBar = true, OzzysAddon_OnCompartmentClick = true,
}

function M.Install()
    for k, v in pairs(G) do rawset(_G, k, v) end
    rawset(_G, "WOW_PROJECT_ID", S.projectId)
    setmetatable(_G, {
        __index = function(_, k)
            if OPTIONAL[k] then return nil end
            error("undefined global: " .. tostring(k), 2)
        end,
    })
end

-- Load every file listed in the TOC with (addonName, ns) varargs.
function M.LoadAddon(tocPath, root)
    local ns = {}
    for line in io.lines(tocPath) do
        if not line:match("^##") and line:match("%S") then
            local path = root .. "/" .. line:gsub("\\", "/"):gsub("%s+$", "")
            local chunk = assert(loadfile(path))
            chunk("OzzysAddon", ns)
        end
    end
    return ns
end

return M
