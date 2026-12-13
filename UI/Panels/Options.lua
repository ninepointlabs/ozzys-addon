-- Settings: Features · General · Bars · What's new · About.
local _, ns = ...
local UI = ns.UI

UI.SettingsSections = UI.SettingsSections or {}
local S = UI.SettingsSections

local TABS = { "Features", "General", "Bars", "What's new", "About" }
local tab = "Features"

-- Cycle a setting through steps (button label "20 shards" -> next value).
local function cycle(t, key, steps, after)
    return function()
        local nextV = steps[1]
        for i, v in ipairs(steps) do if v == t[key] then nextV = steps[i + 1] or steps[1] end end
        t[key] = nextV
        if after then after() end
        UI.Refresh()
    end
end
UI.Cycle = cycle

local function changed() ns.Fire("SETTINGS_CHANGED") end
local function barsChanged() ns.Fire("BARS_CHANGED") UI.Refresh() end
local F = ns.Features
local function dim(text) return UI.Hex(UI.C.dim) .. text .. "|r" end

-- One switch per feature. Off means fully off: no events, frames or messages.
S.Features = function(L, c)
    L:Text("Every feature has its own switch. Off means fully off: no events, no frames, no warnings or chat lines. Switching works without /reload.", { size = 13 })
    local group
    for _, d in ipairs(F.LIST) do
        if d.group ~= group then
            group = d.group
            L:Label(group)
        end
        local label = d.label .. (d.secure and "  " .. dim("(buttons)") or "")
        if F.pending[d.key] ~= nil then label = label .. "  " .. UI.Hex(UI.C.warn) .. "after combat|r" end
        L:Check(label, F.Shown(d.key), function(v) F.Set(d.key, v) UI.Refresh() end, d.desc)
        L:Text(dim(d.desc), { size = 11, indent = 30 })
    end
    L:Space(6)
    L:Buttons({
        { label = "All on", onClick = function() F.SetAll(true) UI.Refresh() end },
        { label = "All off", onClick = function() F.SetAll(false) UI.Refresh() end, tip = "Everything off: the window still opens with /ozzy." },
    })
end

S.General = function(L, c)
    local g, ch = ns.db.global, ns.db.char
    L:Label("Your spec")
    L:Text(dim("Picks your demon and your Spellstone or Firestone on the Warlock bar, and which spec the guide opens on. Under level 10 there are no talents yet: pick what you plan to level as."), { size = 12 })
    local items = {}
    for _, s in ipairs(ns.Data.Specs) do
        table.insert(items, { label = s.name, active = ch.spec == s.key, onClick = function()
            ch.spec = s.key
            barsChanged()
            changed()
        end })
    end
    L:Buttons(items, 130)

    L:Label("Soul Shards")
    if F.On("shards") then
        local s = ch.shards
        L:Row({ title = "Low at", sub = "Warn when you have this many shards or fewer.",
            button = { label = s.low .. " shards", onClick = cycle(s, "low", { 1, 2, 3, 4, 5, 8, 10 }, changed) } })
        L:Row({ title = "Most you want to carry", sub = "Above this, the addon suggests deleting the extra to free bag space. It never deletes them.",
            button = { label = s.cap .. " shards", onClick = cycle(s, "cap", { 5, 10, 15, 20, 24, 28, 32, 36 }, changed) } })
        L:Check("Show the shard counter on screen", s.counter, function(v) s.counter = v barsChanged() end)
        L:Check("Lock the counter's position", s.locked, function(v) s.locked = v end)
        L:Check("A chat line when you run low or your bags fill up", s.chat, function(v) s.chat = v end)
    else
        L:Text(dim("Off. Turn it on in Features."), { size = 12 })
    end

    L:Label("Needs attention panel")
    if F.On("panel") then
        L:Check("Only when something needs attention", ch.panel.onlyWhenNeeded, function(v) ch.panel.onlyWhenNeeded = v ns.Fire("PANEL_TOGGLE") end)
        L:Check("Lock its position", ch.panel.locked, function(v) ch.panel.locked = v end)
        L:Buttons({ { label = "Reset panel position", onClick = function() ch.panel.point = nil ns.Fire("PANEL_RESET") end } })
    else
        L:Text(dim("Off. Turn it on in Features."), { size = 12 })
    end

    L:Label("Reminders")
    if F.On("reminders") then
        local r = ch.reminders
        L:Check("No demon out", r.demon, function(v) r.demon = v changed() end)
        L:Check("No Demon Skin or Demon Armor on", r.armor, function(v) r.armor = v changed() end)
        L:Check("No Healthstone in your bags", r.healthstone, function(v) r.healthstone = v changed() end)
        L:Check("No Soulstone on anyone (when yours is ready)", r.soulstone, function(v) r.soulstone = v changed() end)
        L:Check("No Spellstone or Firestone on your weapon", r.weaponStone, function(v) r.weaponStone = v changed() end)
        L:Check("Your next demon quest", r.quest, function(v) r.quest = v changed() end)
    else
        L:Text(dim("Off. Turn them on in Features."), { size = 12 })
    end

    L:Label("Window")
    L:Check("Debug messages", g.debug, function(v) g.debug = v end)
    L:Text(dim("Slash: /ozzy · demons · learn · shards · quests · features · settings · bars · about · panel · reset · debug"), { size = 12 })
end

local function barOptions(L, key, cfg, cells, label)
    L:Label(label)
    if not F.On(key) then
        L:Text(dim("Off. Turn it on in Features."), { size = 12 })
        return false
    end
    for _, cell in ipairs(cells) do
        L:Check(cell[2], cfg.show[cell[1]], function(v)
            if InCombatLockdown() then ns.Print("Out of combat only.") return end
            cfg.show[cell[1]] = v barsChanged()
        end)
    end
    L:Check("Lock its position", cfg.locked, function(v) cfg.locked = v end)
    L:Check("Vertical", cfg.vertical, function(v)
        if InCombatLockdown() then ns.Print("Out of combat only.") return end
        cfg.vertical = v barsChanged()
    end)
    L:Row({ title = "Size", sub = "Scale of the bar.", button = { label = ("%d%%"):format((cfg.scale or 1) * 100),
        onClick = function()
            if InCombatLockdown() then ns.Print("Out of combat only.") return end
            cycle(cfg, "scale", { 0.8, 1, 1.2, 1.4 }, function() ns.Fire("BARS_CHANGED") end)()
        end } })
    return true
end

-- A button that cycles through `options` (names) plus "Suggested" (nil).
local function choose(L, title, sub, cfg, key, options)
    local label = cfg[key] or "Suggested"
    L:Row({ title = title, sub = sub, button = { label = label, onClick = function()
        if InCombatLockdown() then ns.Print("Out of combat only.") return end
        local list = { false }
        for _, o in ipairs(options) do table.insert(list, o) end
        local cur, nextV = cfg[key] or false, list[1]
        for i, v in ipairs(list) do if v == cur then nextV = list[i + 1] or list[1] end end
        cfg[key] = nextV or nil
        barsChanged()
    end } })
end

S.Bars = function(L, c)
    local ch = ns.db.char
    L:Text("Bars change only out of combat (Blizzard rule). Drag a bar to move it while it's unlocked. /ozzy reset puts them back.", { size = 13 })
    local on = barOptions(L, "warlockBar", ch.warlockBar, {
        { "demon", "Demon button (left: your demon, right: your second demon, middle: Health Funnel)" },
        { "healthstone", "Healthstone (use it, or create one)" }, { "soulstone", "Soulstone (use it, or create one)" },
        { "weaponStone", "Spellstone or Firestone" }, { "lifeTap", "Life Tap" } }, "Warlock bar")
    if on then
        local names = {}
        for _, d in ipairs(ns.Demon.Known()) do table.insert(names, d.summon) end
        local pick, second = ns.Demon.Pick(), nil
        second = ns.Demon.Second(pick)
        choose(L, "Left-click demon", "Suggested for your spec now: " .. (pick and pick.name or "none yet") .. ".", ch.warlockBar, "demon", names)
        choose(L, "Right-click demon", "Suggested now: " .. (second and second.name or "none yet") .. ".", ch.warlockBar, "demon2", names)
        choose(L, "Weapon stone", "Suggested for your spec: " .. ((ns.Data.WeaponStonePick[ch.spec] or {})[1] or "none"):gsub("^%l", string.upper) .. ".",
            ch.warlockBar, "weaponStone", { "Spellstone", "Firestone" })
    end
    barOptions(L, "consumables", ch.consumables, { { "healthstone", "Healthstone" }, { "food", "Food" }, { "drink", "Drink" },
        { "bandage", "Bandage" }, { "health", "Healing potion" }, { "mana", "Mana potion" } }, "Consumables bar")
    L:Label("DoT tracker")
    if F.On("dots") then
        L:Check("Lock its position", ch.dots.locked, function(v) ch.dots.locked = v end)
        L:Text(dim("It shows while you have a living enemy target. Drag it to move it."), { size = 12 })
    else
        L:Text(dim("Off. Turn it on in Features."), { size = 12 })
    end
end

S["What's new"] = function(L, c)
    for _, v in ipairs(ns.Data.WhatsNew) do
        L:Label(("Version %s · %s"):format(v.version, v.date))
        for _, line in ipairs(v.lines) do L:Text("·  " .. line, { size = 13 }) end
    end
end

S.About = function(L, c)
    local version = tostring(ns.VERSION)
    if not version:match("^v") then version = "v" .. version end
    L:Row({ icon = ns.ICON, title = ns.TITLE .. " " .. version,
        sub = "The Warlock companion for World of Warcraft: Forever: demons, Soul Shards, Healthstones and Soulstones, consumables, and simple guides." })
    L:Label("Named for")
    L:Row({ icon = "Interface\\Icons\\Spell_Shadow_SummonImp", title = "Ozzy",
        sub = "A Forsaken Warlock of the Horde, raised in Tirisfal Glades and trained in the Undercity. This addon was built for him." })
    L:Text(dim("If a grinning Forsaken with an Imp on his shoulder asks you for a Soul Shard, say no politely."), { size = 12 })
    L:Label("Links")
    L:Link("Source and issues", "https://github.com/ninepointlabs/ozzys-addon")
    L:Label("Sister addons")
    L:Link("Gunnar's Addon (Hunter)", "https://github.com/ninepointlabs/gunnars-addon")
    L:Link("Moonhoof's Addon (Druid)", "https://github.com/ninepointlabs/moonhoofs-addon")
    L:Link("Tazu's Addon (Shaman)", "https://github.com/ninepointlabs/tazus-addon")
    L:Link("Forever Rogue", "https://github.com/ninepointlabs/forever-rogue")
    L:Link("Andric's Addon (Priest)", "https://andricsaddon.myazerothlife.com")
    L:Link("Parzelle's Addon (Mage)", "https://parzelles-addon.myazerothlife.com")
    L:Link("Tristan's Addon (Paladin)", "https://tristans-addon.myazerothlife.com")
    L:Link("My Azeroth Life", "https://myazerothlife.com")
    L:Label("Credits")
    L:Row({ title = "Made by Nine Point Labs", sub = "Free and open source, MIT licence." })
    L:Row({ title = "Built on Blizzard's own Forever UI code", sub = "Every API it uses was checked against the Forever client's interface files (build 1.60.1.71346). See docs/API-CHECK.md in the source." })
    L:Text(dim("Ozzy's Addon is an unofficial fan project, not affiliated with or endorsed by Blizzard Entertainment. World of Warcraft and Warcraft are trademarks of Blizzard Entertainment, Inc."), { size = 11 })
end

UI.RegisterPanel({
    key = "settings", label = "Settings",
    setSub = function(sub) for _, t in ipairs(TABS) do if t == sub then tab = sub end end end,
    render = function(L, c)
        L:Title("Settings")
        local items = {}
        for _, t in ipairs(TABS) do
            table.insert(items, { label = t, active = tab == t, onClick = function() tab = t UI.Refresh() end })
        end
        L:Tabs(items)
        local fn = S[tab] or S.General
        fn(L, c)
    end,
})
ns.SettingsTabs = TABS
