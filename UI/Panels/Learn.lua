-- Learn the Warlock (feature "guides"): simple guides from Data/Warlock.lua.
-- Tabs: Your specs · Demons · Shards and stones · Weapons · Spells · Class quests.
local _, ns = ...
local UI = ns.UI
local D = ns.Data

local TABS = { "Your specs", "Demons", "Shards and stones", "Weapons", "Spells", "Class quests" }
local tab = TABS[1]

local function sources(L, keys)
    for _, k in ipairs(keys or {}) do
        if D.Sources[k] then L:Source({ source_url = D.Sources[k], checked = D.CHECKED }) end
    end
end
local function dim(text) return UI.Hex(UI.C.dim) .. text .. "|r" end

local render = {}

render["Your specs"] = function(L, c)
    L:Text(D.SpecIntro, { size = 13 })
    local mine = ns.db.char.spec
    for _, s in ipairs(D.Specs) do
        L:Label(s.name .. (s.key == mine and "  (yours)" or ""))
        L:Row({ icon = s.icon, title = s.role, sub = s.best })
        for _, line in ipairs(s.how) do L:Text("·  " .. line, { size = 13 }) end
        L:Text(dim("Key buttons: " .. table.concat(s.buttons, " · ")), { size = 12 })
        L:Text(dim("Demon: " .. s.demon), { size = 12 })
        if s.talents then L:Text(dim("Talents to look at: " .. s.talents), { size = 12 }) end
        sources(L, s.src)
    end
    for _, n in ipairs(D.SpecNotes or {}) do L:Note(n) end
end

render["Demons"] = function(L, c)
    for _, g in ipairs(D.DemonGuide) do L:Row({ title = g.title, sub = g.text }) end
    L:Label("Each demon")
    for _, d in ipairs(D.Demons) do
        local known = d.summon and ns.Spells.Known(d.summon)
        local q = ns.Demon.QuestFor(d, c.factionFile, c.raceFile)
        L:Row({ icon = d.summon and ns.Spells.Icon(d.summon) or ns.Demon.ICON,
            chip = known and { text = "Yours", kind = "good" } or { text = "Level " .. ((q and q.level) or d.level), kind = "neutral" },
            title = d.name, sub = d.role .. " " .. d.when })
    end
    sources(L, D.DemonGuideSrc)
    for _, n in ipairs(D.DemonNotes or {}) do L:Note(n) end
end

render["Shards and stones"] = function(L, c)
    L:Label("Soul Shards")
    for _, g in ipairs(D.ShardGuide) do L:Row({ title = g.title, sub = g.text }) end
    if ns.isWarlock then
        local st = ns.Shards.State()
        L:Text(dim("You carry " .. ns.Shards.Summary(st) .. "."), { size = 12 })
    end
    L:Label("Shard bags")
    local bags = {}
    for id, b in pairs(D.ShardBags) do table.insert(bags, { id = id, b = b }) end
    table.sort(bags, function(a, b) if a.b.slots ~= b.b.slots then return a.b.slots < b.b.slots end return a.id < b.id end)
    for _, e in ipairs(bags) do L:Item(e.id, e.b.name, ("%d slots · %s"):format(e.b.slots, e.b.how)) end
    L:Label("Stones")
    for _, kind in ipairs(ns.Stones.KINDS) do
        local s = D.Stones[kind]
        local best = ns.Stones.BestCreate(kind)
        L:Row({ icon = s.icon, chip = best and { text = "Known", kind = "good" } or { text = "Level " .. s.create[1].level, kind = "neutral" },
            title = s.label, sub = s.text })
    end
    sources(L, D.ShardGuideSrc)
    for _, n in ipairs(D.ShardNotes or {}) do L:Note(n) end
end

render["Weapons"] = function(L, c)
    for _, w in ipairs(D.Weapons) do L:Row({ title = w.when, sub = w.text }) end
    sources(L, D.WeaponsSrc)
    for _, n in ipairs(D.WeaponNotes or {}) do L:Note(n) end
end

render["Spells"] = function(L, c)
    local waiting = ns.Warlock.Waiting(c.level)
    if #waiting > 0 then
        L:Label("Waiting at your trainer")
        for _, s in ipairs(waiting) do L:Spell(s.ids[1], s.name, s.text, "Level " .. s.level, nil, { chip = { text = "Train", kind = "warn" } }) end
    end
    L:Label("Coming next")
    local n = 0
    for _, s in ipairs(D.Spells) do
        if s.level > c.level and n < 14 then
            n = n + 1
            L:Spell(s.ids[1], s.name, s.text, (s.quest and "Quest, level " or "Level ") .. s.level)
        end
    end
    if n == 0 then L:Text(dim("Nothing new: you have every trainer spell.")) end
    L:Note("Levels are rank 1. Higher ranks come every few levels at your trainer.")
    sources(L, D.SpellsSrc)
end

render["Class quests"] = function(L, c)
    L:Text("Your demons (after the Imp) and both mounts come from Warlock quests. Your trainer starts each one.", { size = 13 })
    for _, d in ipairs(D.Demons) do
        local q = ns.Demon.QuestFor(d, c.factionFile, c.raceFile)
        if q then
            local done = ns.Demon.QuestDone(q) or (d.summon and ns.Spells.Known(d.summon))
            L:Row({ chip = done and { text = "Done", kind = "good" } or { text = "Level " .. q.level, kind = c.level >= q.level and "warn" or "neutral" },
                title = d.name .. ": " .. q.name, sub = ("%s, %s. %s"):format(q.giver or "Your trainer", q.where, q.text or ""),
                button = (not done) and { label = "Mark done", onClick = function() ns.db.char.quests.done[q.key] = true UI.Refresh() end } or nil })
            if q.unconfirmed then L:Note(d.name .. ": " .. (q.note or "from one guide only, not confirmed in game.")) end
            sources(L, q.src)
        end
    end
    L:Label("Other class quests")
    for _, q in ipairs(D.ClassQuests) do
        L:Row({ chip = { text = "Level " .. q.level, kind = c.level >= q.level and "info" or "neutral" }, title = q.name, sub = q.text })
        if q.unconfirmed then L:Note(q.name .. ": " .. (q.note or "from one guide only, not confirmed.")) end
        sources(L, q.src)
    end
end

UI.RegisterPanel({
    key = "learn", label = "Learn the Warlock",
    enabled = function() return ns.Features.On("guides") end,
    setSub = function(sub) for _, t in ipairs(TABS) do if t == sub then tab = sub end end end,
    render = function(L, c)
        L:Title("Learn the Warlock", "Simple guides for WoW Forever. Plain words, short lists.")
        local items = {}
        for _, t in ipairs(TABS) do
            table.insert(items, { label = t, active = tab == t, onClick = function() tab = t UI.Refresh() end })
        end
        L:Tabs(items)
        render[tab](L, c)
    end,
})
ns.LearnTabs = TABS
