-- Events, slash command, startup. Loaded last.
--
-- Event gating: EVENTS lists, per game event, the features that need it.
-- Boot.SyncEvents() registers an event only while at least one of those
-- features is on (CORE events stay registered: login and combat end, which
-- applies switches flipped in combat). A feature that's off gets no events.
local ADDON, ns = ...

local f = CreateFrame("Frame")
ns.EventFrame = f
local Boot = {}
ns.Boot = Boot

local CORE = "core"
Boot.EVENTS = {
    PLAYER_REGEN_ENABLED = { CORE },
    PLAYER_REGEN_DISABLED = { "warlockBar", "consumables", "reminders", "panel" },
    BAG_UPDATE_DELAYED = { "warlockBar", "shards", "consumables", "reminders", "panel" },
    UNIT_PET = { "warlockBar", "demons", "reminders", "panel" },
    PLAYER_ENTERING_WORLD = { "warlockBar", "shards", "consumables", "reminders", "panel", "dots" },
    PLAYER_LEVEL_UP = { "trainer", "warlockBar", "consumables", "reminders" },
    SPELLS_CHANGED = { "warlockBar", "consumables", "shards", "reminders", "dots" },
    UNIT_AURA = { "reminders", "dots" },
    UNIT_SPELLCAST_SUCCEEDED = { "warlockBar", "demons", "dots", "reminders" },
    PLAYER_TARGET_CHANGED = { "dots" },
    GET_ITEM_INFO_RECEIVED = { "warlockBar", "consumables", "shards" },
    GROUP_ROSTER_UPDATE = { "reminders" },
    PLAYER_EQUIPMENT_CHANGED = { "warlockBar", "reminders" },
    UNIT_INVENTORY_CHANGED = { "reminders" },
    QUEST_TURNED_IN = { "reminders", "demons" },
}
-- Events registered for a single unit.
Boot.UNIT_EVENTS = { UNIT_SPELLCAST_SUCCEEDED = "player", UNIT_PET = "player", UNIT_INVENTORY_CHANGED = "player" }

local registered = {}

local function wanted(event)
    for _, key in ipairs(Boot.EVENTS[event]) do
        if key == CORE or ns.Features.On(key) then return true end
    end
    return false
end

function Boot.SyncEvents()
    for event in pairs(Boot.EVENTS) do
        local want = wanted(event)
        if want and not registered[event] then
            local unit = Boot.UNIT_EVENTS[event]
            local ok
            if unit and f.RegisterUnitEvent then ok = pcall(f.RegisterUnitEvent, f, event, unit) else ok = pcall(f.RegisterEvent, f, event) end
            registered[event] = ok and true or nil
        elseif not want and registered[event] then
            pcall(f.UnregisterEvent, f, event)
            registered[event] = nil
        end
    end
end

function Boot.Registered(event) return registered[event] == true end

-- One chat line when your shards drop to low or a new shard has no room
-- (feature "shards", option "chat"); not on every update.
local lastShardState
local function Announce()
    if not (ns.Features.On("shards") and ns.isWarlock and ns.db.char.shards.chat) then
        lastShardState = nil
        return
    end
    local st = ns.Shards.State()
    local now = (not st.roomForShard and "full") or (st.inUse and st.count == 0 and "none") or (st.low and "low") or "ok"
    if lastShardState and now ~= lastShardState then
        if now == "none" then ns.Print("|cffff6666Out of Soul Shards.|r Drain Soul a mob as it dies.")
        elseif now == "low" and lastShardState == "ok" then ns.Print(("|cffffc14dLow on Soul Shards:|r %d left."):format(st.count))
        elseif now == "full" then ns.Print("|cffff6666Your bags are full:|r Drain Soul won't give you a shard.") end
    end
    lastShardState = now
end
ns.Announce = Announce

-- Secure bars (Warlock bar, consumables): out of combat only.
function ns.RefreshBars()
    if InCombatLockdown() then
        pcall(ns.ConsumablesBar.Refresh) -- counts only
        return
    end
    pcall(ns.WarlockBar.Refresh)
    pcall(ns.ConsumablesBar.Refresh)
end

-- Coalesce bursts of bag/inventory events into one refresh.
local pending
local function Refresh()
    if pending then return end
    pending = true
    C_Timer.After(0.4, function()
        pending = false
        pcall(Announce)
        pcall(ns.Panel.Refresh)
        pcall(ns.ShardCounter.Refresh)
        ns.RefreshBars()
        ns.UI.Refresh()
        ns.UI.UpdateMinimap()
    end)
end
ns.Refresh = Refresh

-- What switching a feature does right away (no /reload).
local APPLY = {
    warlockBar = function() pcall(ns.WarlockBar.Refresh) end,
    consumables = function() pcall(ns.ConsumablesBar.Refresh) end,
    shards = function() pcall(ns.ShardCounter.Refresh) end,
    dots = function() pcall(ns.DotFrame.Refresh) end,
    panel = function() pcall(ns.Panel.Refresh) end,
    minimap = function() ns.UI.MinimapButton() end,
    trainer = function() if ns.Features.On("trainer") then ns.db.char.lastLevel = UnitLevel("player") end end,
}
ns.On("FEATURE_CHANGED", function(key)
    Boot.SyncEvents()
    if APPLY[key] then pcall(APPLY[key]) end
    Refresh()
    ns.UI.RefreshNav()
    ns.UI.Refresh()
end)

local function WhatsNewLine()
    local g = ns.db.global
    local latest = ns.Data.WhatsNew[1].version
    if g.seenVersion == latest then return end
    g.seenVersion = latest
    ns.Print(("Version %s. Type /ozzy to open the window; every feature has its own switch in Settings > Features."):format(latest))
end
Boot.WhatsNewLine = WhatsNewLine

local function OnLogin()
    if ns.disabled then
        ns.Print(("This addon is for WoW Forever only (needs WOW_PROJECT_ID %d, this client reports %s). It will stay off."):format(
            ns.FOREVER_PROJECT_ID, tostring(WOW_PROJECT_ID)))
        return
    end
    OzzysAddonDB, OzzysAddonCharDB = ns.DB.Init(OzzysAddonDB, OzzysAddonCharDB)
    local _, class = UnitClass("player")
    ns.isWarlock = (class == "WARLOCK")
    ns.db.char.lastLevel = ns.db.char.lastLevel or UnitLevel("player")

    ns.UI.MinimapButton()
    ns.UI.RegisterSettings()
    Boot.SyncEvents()

    if not ns.isWarlock then
        ns.Print("You're not a Warlock, so the bars, counter and warnings stay off. /ozzy opens the window.")
    end
    C_Timer.After(3, function()
        pcall(Announce)
        pcall(ns.Panel.Refresh)
        pcall(ns.ShardCounter.Refresh)
        pcall(ns.DotFrame.Refresh)
        ns.RefreshBars()
        pcall(WhatsNewLine)
        ns.UI.UpdateMinimap()
    end)
end

f:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        if ... == ADDON then f:UnregisterEvent("ADDON_LOADED") end
        return
    end
    if event == "PLAYER_LOGIN" then
        OnLogin()
        return
    end
    if ns.disabled or not ns.db then return end
    local F = ns.Features
    if event == "PLAYER_REGEN_DISABLED" then
        Refresh()
    elseif event == "PLAYER_REGEN_ENABLED" then
        F.ApplyPending()
        pcall(ns.WarlockBar.AfterCombat)
        pcall(ns.ConsumablesBar.AfterCombat)
        Refresh()
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        local unit, _, spellID = ...
        if unit ~= "player" then return end
        if F.AnyOn("warlockBar", "demons", "reminders") then pcall(ns.Demon.OnOwnCast, spellID) end
        if F.On("dots") then pcall(ns.Dots.OnOwnCast, spellID) end
        if not InCombatLockdown() then Refresh() end
    elseif event == "PLAYER_TARGET_CHANGED" then
        pcall(ns.DotFrame.Refresh)
    elseif event == "UNIT_AURA" then
        local unit = ...
        if unit == "target" then pcall(ns.DotFrame.Refresh) return end
        if unit == "player" and not InCombatLockdown() then Refresh() end
    elseif event == "UNIT_PET" then
        local unit = ...
        if unit == "player" then
            if not UnitExists("pet") then ns.Demon.lastSummoned = nil end
            Refresh()
        end
    elseif event == "PLAYER_LEVEL_UP" then
        local level = ...
        pcall(ns.Warlock.TrainerNote, tonumber(level) or UnitLevel("player"))
        Refresh()
    elseif event == "PLAYER_ENTERING_WORLD" then
        pcall(ns.DotFrame.Refresh)
        Refresh()
    else
        Refresh()
    end
end)
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")

ns.On("SETTINGS_CHANGED", Refresh)
ns.On("PANEL_TOGGLE", function() ns.Panel.Refresh() end)
ns.On("PANEL_RESET", function() ns.Panel.Place() end)
ns.On("BARS_CHANGED", function() ns.RefreshBars() pcall(ns.ShardCounter.Refresh) end)

-- /ozzy debug: what the addon reads right now (for the in-game API checks).
local function Debug()
    ns.Print("Debug:")
    local st = ns.Shards.State()
    print(("  shards=%d low=%s over=%s soulBags=%d soulFree=%d normalFree=%d room=%s"):format(st.count, tostring(st.low), tostring(st.over),
        #st.soulBags, st.soulFree, st.normalFree, tostring(st.roomForShard)))
    for _, b in ipairs(st.soulBags) do print(("  soul bag %d: %s, %d slots, %d free"):format(b.bag, tostring(b.name), b.slots, b.free)) end
    local d = ns.Demon.State()
    local fam = ns.Safe(UnitCreatureFamily, "pet")
    print(("  demon=%s family=%s lastSummoned=%s health=%s mana=%s dead=%s"):format(tostring(d.has), ns.IsSecret(fam) and "<secret>" or tostring(fam),
        tostring(ns.Demon.lastSummoned), tostring(d.healthPct), tostring(d.manaPct), tostring(d.dead)))
    local pick = ns.Demon.Pick()
    print(("  spec=%s pick=%s known=%d next=%s"):format(tostring(ns.db.char.spec), tostring(pick and pick.name), #ns.Demon.Known(),
        tostring((ns.Demon.Next() or {}).demon and ns.Demon.Next().demon.name)))
    for _, kind in ipairs(ns.Stones.KINDS) do
        local p = ns.Stones.Plan(kind)
        print(("  %s: mode=%s inBags=%d create=%s"):format(kind, tostring(p.mode), p.count, tostring(p.create and (p.create.name .. " #" .. p.create.id))))
    end
    print(("  armor=%s armorOn=%s imbue=%s weaponStone=%s"):format(tostring(ns.Warlock.BestArmor()), tostring(ns.Warlock.ArmorOn()),
        tostring(ns.Stones.MainHandImbued()), tostring(ns.Warlock.WeaponStoneKind())))
    local on = {}
    for _, def in ipairs(ns.Features.LIST) do if ns.Features.On(def.key) then table.insert(on, def.key) end end
    print("  features on: " .. table.concat(on, ", "))
end

local function Slash(msg)
    if ns.disabled then
        ns.Print("Disabled: WoW Forever only.")
        return
    end
    msg = (msg or ""):match("^%s*(.-)%s*$")
    local cmd = (msg:match("^(%S*)") or ""):lower()
    local screens = { home = "home", demons = "demons", demon = "demons", pet = "demons", learn = "learn", guide = "learn",
        guides = "learn", specs = "specs", shards = "shards", stones = "shards", quests = "quests", settings = "settings",
        options = "settings", config = "settings", features = "features", general = "general", bars = "bars", news = "news",
        about = "about" }
    if cmd == "" then
        ns.UI.Toggle()
    elseif cmd == "panel" then
        ns.Features.Set("panel", not ns.Features.On("panel"))
        ns.Print("Needs attention panel " .. (ns.Features.On("panel") and "shown." or "hidden."))
    elseif cmd == "reset" then
        if InCombatLockdown() then ns.Print("Out of combat only.") return end
        ns.WarlockBar.bar:ResetPosition()
        ns.ConsumablesBar.bar:ResetPosition()
        ns.db.char.shards.point, ns.db.char.dots.point, ns.db.char.panel.point = nil, nil, nil
        pcall(ns.ShardCounter.Place)
        pcall(ns.DotFrame.Place)
        pcall(ns.Panel.Place)
        ns.Print("Bars, shard counter, DoT tracker and panel moved back to their default spots.")
    elseif cmd == "debug" then
        Debug()
    elseif screens[cmd] then
        ns.UI.Open(screens[cmd])
    else
        ns.Print("/ozzy [home|demons|learn|shards|quests|settings|features|bars|about] · /ozzy panel · /ozzy reset (move bars back) · /ozzy debug")
    end
end

SLASH_OZZYSADDON1 = "/ozzy"
SlashCmdList.OZZYSADDON = Slash
