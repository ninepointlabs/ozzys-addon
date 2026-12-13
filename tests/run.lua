-- Headless tests. Run from the repo root:  lua5.1 tests/run.lua
package.path = "./tests/?.lua;" .. package.path
local M = require("wow_mock")
M.Install()
local S = M.state

local printed = {}
rawset(_G, "print", function(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
    table.insert(printed, table.concat(parts, " "))
end)

local passed, failed = 0, 0
local ns -- loaded below

local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then passed = passed + 1 else
        failed = failed + 1
        io.stderr:write("FAIL " .. name .. ": " .. tostring(err) .. "\n")
        M.RemoveSecrets()
        S.combat = false
    end
end
local function eq(a, b, msg) if a ~= b then error((msg or "") .. " expected " .. tostring(b) .. ", got " .. tostring(a), 2) end end
local function truthy(v, msg) if not v then error(msg or "expected truthy", 2) end end
local function falsy(v, msg) if v then error((msg or "expected falsy") .. " (got " .. tostring(v) .. ")", 2) end end
local function textHas(pattern)
    for _, t in ipairs(M.texts) do if t:find(pattern, 1, true) then return true end end
    return false
end
local function printedHas(pattern)
    for _, t in ipairs(printed) do if t:find(pattern, 1, true) then return true end end
    return false
end
local function findCell(specs, key)
    for _, s in ipairs(specs) do if s.key == key then return s end end
    return nil
end

-- Item fixtures (ids from Data/Warlock.lua where the addon cares about the id).
local D -- ns.Data after load
local SHARD = 6265
M.Item(SHARD, { name = "Soul Shard", classID = 15, subclassID = 0, stack = 1 })
local BREAD = M.Item(4540, { name = "Tough Hunk of Bread", classID = 0, subclassID = 5, stack = 20 })
local BREAD2 = M.Item(4541, { name = "Freshly Baked Bread", classID = 0, subclassID = 5, stack = 20 })
local WATER = M.Item(159, { name = "Refreshing Spring Water", classID = 0, subclassID = 5, stack = 20 })
local POTION = M.Item(118, { name = "Minor Healing Potion", classID = 0, subclassID = 1, stack = 5 })
local LINEN = M.Item(2589, { name = "Linen Cloth", classID = 7, subclassID = 5, stack = 20 })
local POUCH = 22243 -- Small Soul Pouch (14 slots on Forever) (fixture registered after load from Data)
local HS_MINOR, HS_LESSER, SS_MINOR = 5512, 5511, 5232
local NEW_HS = M.Item(990001, { name = "Glowing Healthstone", classID = 0, subclassID = 0, stack = 1 }) -- unknown id, found by name

local function know(...)
    for i = 1, select("#", ...) do S.spells[select(i, ...)] = true end
end

-- Ozzy: level 12 Forsaken Warlock with Imp and Voidwalker, 4 shards, bread and water.
local function ozzy(o)
    o = o or {}
    M.Reset()
    S.level = o.level or 12
    know("Shadow Bolt", "Demon Skin", "Immolate", "Corruption", "Life Tap", "Drain Soul", "Summon Imp", "Summon Voidwalker", "Health Funnel",
        "Fear", "Drain Life")
    if D then know(D.Stones.healthstone.create[1].name) end
    local slot = 1
    for _ = 1, o.shards or 4 do M.Put(0, slot, SHARD, 1) slot = slot + 1 end
    M.Put(0, 12, BREAD, 10)
    M.Put(0, 13, WATER, 10)
    M.Put(0, 16, LINEN, 5)
    if ns and ns.db then ns.db.char.quests.done = {} end
    if ns and ns.Dots then ns.Dots.Reset() end
    if ns and ns.Demon then ns.Demon.lastSummoned = nil end
end

local function renderAll(label)
    for _, key in ipairs(ns.PanelOrder) do
        M.texts = {}
        ns.UI.Open(key)
        for _, t in ipairs(M.texts) do
            if t:find("This panel hit an error", 1, true) then error(label .. "/" .. key .. ": " .. t) end
        end
    end
    for _, sub in ipairs(ns.LearnTabs) do
        M.texts = {}
        ns.UI.Open("learn", sub)
        for _, t in ipairs(M.texts) do
            if t:find("This panel hit an error", 1, true) then error(label .. "/learn/" .. sub .. ": " .. t) end
        end
    end
    for _, sub in ipairs(ns.SettingsTabs) do
        M.texts = {}
        ns.UI.Open("settings", sub)
        for _, t in ipairs(M.texts) do
            if t:find("This panel hit an error", 1, true) then error(label .. "/settings/" .. sub .. ": " .. t) end
        end
    end
end

-- Every frame the addon owns, by global name, and whether any is shown.
local FRAMES = { "OzzysWarlockBar", "OzzysConsumablesBar", "OzzysShardCounter", "OzzysDotFrame", "OzzysAddonPanel", "OzzysAddonMinimapButton" }
local function shownFrames()
    local out = {}
    for _, n in ipairs(FRAMES) do
        local f = rawget(_G, n)
        if f and f:IsShown() then table.insert(out, n) end
    end
    return out
end

local function settle()
    M.RunTimers()
end

----------------------------------------------------------------------------
test("toc files match between plain and _Forever", function()
    local a, b = io.open("OzzysAddon.toc"):read("*a"), io.open("OzzysAddon_Forever.toc"):read("*a")
    eq(a, b)
    truthy(a:find("## Interface: 16001", 1, true), "interface")
    truthy(a:find("## Title: Ozzy's Addon", 1, true), "title")
    truthy(a:find("## X-Website: https://github.com/ninepointlabs/ozzys-addon", 1, true), "website")
    truthy(a:find("## Version: @project-version@", 1, true), "packager version")
    truthy(a:find("## SavedVariables: OzzysAddonDB", 1, true), "saved variables")
    truthy(a:find("## SavedVariablesPerCharacter: OzzysAddonCharDB", 1, true), "per-character saved variables")
    for line in a:gmatch("[^\n]+") do
        if not line:match("^##") and line:match("%S") then truthy(io.open((line:gsub("\\", "/"))), "missing " .. line) end
    end
    falsy(io.open("Bindings.xml"), "no Bindings.xml file")
end)

test("no Hunter, Gunnar or Ace3 leftovers in the addon code", function()
    for line in io.open("OzzysAddon.toc"):read("*a"):gmatch("[^\n]+") do
        if not line:match("^##") and line:match("%S") then
            local path = (line:gsub("\\", "/"))
            local src = io.open(path):read("*a")
            for _, bad in ipairs({ "GunnarsAddon", "SLASH_GUNNAR", "\"/gunnar", "Hunter", "ns.Ammo", "LibStub", "AceAddon", "COMBAT_LOG", "DeleteCursorItem", "C_Item.DeleteItem", "PickupContainerItem" }) do
                if not (bad == "Hunter" and path == "UI/Panels/Options.lua") then -- the sister addons list
                    falsy(src:find(bad, 1, true), path .. " contains " .. bad)
                end
            end
            if path ~= "UI/Panels/Options.lua" and path ~= "Data/Warlock.lua" then falsy(src:find("Gunnar", 1, true), path .. " mentions Gunnar") end
        end
    end
end)

----------------------------------------------------------------------------
ozzy()
ns = M.LoadAddon("OzzysAddon_Forever.toc", ".")
D = ns.Data
M.Item(POUCH, { name = "Small Soul Pouch", classID = 1, subclassID = 1 })
M.Item(HS_MINOR, { name = "Minor Healthstone", classID = 0, subclassID = 0, stack = 1 })
M.Item(HS_LESSER, { name = "Lesser Healthstone", classID = 0, subclassID = 0, stack = 1 })
M.Item(SS_MINOR, { name = "Minor Soulstone", classID = 0, subclassID = 0, stack = 1 })
ozzy()
M.Fire("PLAYER_LOGIN")
settle()

test("login: saved variables, slash command, defaults", function()
    truthy(OzzysAddonDB and OzzysAddonCharDB, "saved variables")
    truthy(SlashCmdList.OZZYSADDON, "slash")
    eq(SLASH_OZZYSADDON1, "/ozzy")
    truthy(ns.isWarlock, "warlock")
    local F = ns.Features
    for _, d in ipairs(F.LIST) do eq(F.On(d.key), d.default ~= false, "default " .. d.key) end
    falsy(F.On("dots"), "dots off by default")
    eq(ns.db.char.spec, "affliction")
    truthy(printedHas("Version"), "what's new line")
end)

test("DB.Init keeps saved values and fills defaults", function()
    local a, c = ns.DB.Init({ debug = true }, { spec = "destruction", shards = { cap = 12 }, features = { dots = true } })
    eq(a.debug, true)
    eq(c.spec, "destruction")
    eq(c.shards.cap, 12)
    eq(c.shards.low, 3)
    eq(c.features.dots, true)
    eq(c.features.warlockBar, true)
    -- restore the live tables
    ns.DB.Init(OzzysAddonDB, OzzysAddonCharDB)
end)

----------------------------------------------------------------------------
test("shards: counted across bags, low, over the cap", function()
    ozzy({ shards = 4 })
    local st = ns.Shards.State()
    eq(st.count, 4)
    falsy(st.low)
    falsy(st.over)
    ozzy({ shards = 2 })
    st = ns.Shards.State()
    eq(st.count, 2)
    truthy(st.low, "2 <= 3 is low")
    ozzy({ shards = 0 })
    for i = 1, 25 do M.Put(i <= 14 and 0 or 1, i <= 14 and i or (i - 14), SHARD, 1) end
    S.bags[1].size = 16
    st = ns.Shards.State()
    eq(st.count, 25)
    truthy(st.over)
    eq(st.extra, 5)
end)

test("shards: not low before you know Drain Soul", function()
    ozzy({ shards = 0, level = 5 })
    S.spells["Drain Soul"] = nil
    local st = ns.Shards.State()
    falsy(st.low)
    falsy(st.inUse)
    eq(#ns.Attention.ShardEntries(st), 0)
end)

test("shards: soul bag found by family and by item class; full bag and outside shards", function()
    ozzy({ shards = 0 })
    M.EquipBag(1, POUCH, 4, 4) -- family bit 4 = soul shards
    for i = 1, 4 do M.Put(1, i, SHARD, 1) end
    M.Put(0, 1, SHARD, 1)
    local st = ns.Shards.State()
    eq(#st.soulBags, 1)
    eq(st.count, 5)
    truthy(st.soulBagFull)
    eq(st.outside, 0, "nothing to move when the soul bag is full")
    M.Clear(1, 4)
    st = ns.Shards.State()
    falsy(st.soulBagFull)
    eq(st.outside, 1)
    -- family unreadable: falls back to the item class
    M.EquipBag(2, POUCH, 6, 0)
    eq(ns.Items.IsSoulBag(2), true)
end)

test("shards: no room for a new shard when every bag is full", function()
    ozzy({ shards = 1 })
    for i = 1, 16 do if not S.bags[0].items[i] then M.Put(0, i, LINEN, 1) end end
    local st = ns.Shards.State()
    falsy(st.roomForShard)
    local ids = {}
    for _, e in ipairs(ns.Attention.ShardEntries(st)) do ids[e.id] = true end
    truthy(ids.bagsFull)
end)

test("shards: attention entries suggest only, never delete", function()
    ozzy({ shards = 0 })
    for i = 1, 14 do M.Put(0, i, SHARD, 1) end
    ns.db.char.shards.cap = 10
    local entries = ns.Attention.ShardEntries()
    local over
    for _, e in ipairs(entries) do if e.id == "overCap" then over = e end end
    truthy(over, "over cap entry")
    truthy(over.detail:find("never deletes", 1, true))
    eq(#M.popups, 0, "no dialogs")
    ns.db.char.shards.cap = 20
end)

test("shard counter: text, colour and visibility", function()
    ozzy({ shards = 2 })
    local text, kind, show = ns.ShardCounter.View()
    eq(text, "2 / 20")
    eq(kind, "warn")
    truthy(show)
    ozzy({ shards = 0 })
    local _, kind2 = ns.ShardCounter.View()
    eq(kind2, "bad")
end)

test("shard chat line: once when you drop to low, not on every update", function()
    ozzy({ shards = 5 })
    printed = {}
    ns.Announce()
    falsy(printedHas("Low on Soul Shards"))
    M.Clear(0, 5) M.Clear(0, 4)
    ns.Announce()
    truthy(printedHas("Low on Soul Shards:|r 3 left"))
    printed = {}
    ns.Announce()
    falsy(printedHas("Low on Soul Shards"), "only once")
end)

----------------------------------------------------------------------------
test("stones: Healthstone in bags is used; none in bags creates one", function()
    ozzy()
    local cname = D.Stones.healthstone.create[1].name
    local p = ns.Stones.Plan("healthstone")
    eq(p.mode, "create")
    eq(p.macro, "/cast " .. cname)
    M.Put(0, 10, HS_MINOR, 1)
    p = ns.Stones.Plan("healthstone")
    eq(p.mode, "use")
    eq(p.macro, "/use 0 10")
end)

test("stones: best rank in bags first, unknown ids found by name", function()
    ozzy()
    M.Put(0, 10, HS_MINOR, 1)
    M.Put(0, 11, HS_LESSER, 1)
    local list = ns.Stones.InBags("healthstone")
    eq(list[1].id, HS_LESSER)
    ozzy()
    M.Put(1, 1, NEW_HS, 1)
    S.bags[1].size = 4
    list = ns.Stones.InBags("healthstone")
    eq(list[1] and list[1].id, NEW_HS, "found by name")
end)

test("stones: create needs a Soul Shard; highest known rank is cast", function()
    ozzy({ shards = 0 })
    local p = ns.Stones.Plan("healthstone")
    eq(p.mode, "noShard")
    eq(p.macro, nil)
    ozzy({ level = 30 })
    local hs = D.Stones.healthstone.create
    know(hs[2].name)
    S.spellIds = { [hs[2].id] = true }
    p = ns.Stones.Plan("healthstone")
    eq(p.mode, "create")
    eq(p.create.rank, 2)
    truthy(p.macro:find(hs[2].name, 1, true) or p.macro:find("Create Healthstone", 1, true))
end)

test("stones: Soulstone goes on your friendly target or yourself", function()
    ozzy({ level = 20 })
    know(D.Stones.soulstone.create[1].name)
    M.Put(0, 10, SS_MINOR, 1)
    local p = ns.Stones.Plan("soulstone")
    eq(p.mode, "use")
    eq(p.macro, "/use [@target,help,nodead] 0 10; [@player] 0 10")
end)

test("stones: weapon stones go on the main hand", function()
    ozzy({ level = 40 })
    local kind
    for _, k in ipairs({ "spellstone", "firestone" }) do if D.Stones[k].use == "weapon" then kind = k end end
    if not kind then return end -- not imbues on this data
    know(D.Stones[kind].create[1].name)
    local id = next(D.Stones[kind].items)
    M.Item(id, { name = D.Stones[kind].label, classID = 0, subclassID = 8 })
    M.Put(0, 10, id, 1)
    local p = ns.Stones.Plan(kind)
    eq(p.mode, "use")
    eq(p.macro, "/use 0 10\n/use 16")
end)

----------------------------------------------------------------------------
test("consumables: Healthstone first, then food and drink, best item and exact stack", function()
    ozzy({ level = 12 })
    M.Put(0, 10, HS_MINOR, 1)
    M.Put(0, 14, BREAD2, 3)
    M.Put(0, 15, POTION, 2)
    S.tooltips["0:12"] = { "Restores 61 health over 18 sec.", "Must remain seated while eating." }
    S.tooltips["0:14"] = { "Restores 243 health over 21 sec.", "Must remain seated while eating." }
    S.tooltips["0:13"] = { "Restores 151 mana over 18 sec.", "Must remain seated while drinking." }
    S.tooltips["0:15"] = { "Restores 70 to 90 health." }
    local specs = ns.ConsumablesBar.Specs()
    eq(specs[1].key, "healthstone", "Healthstone first")
    eq(specs[1].macros[""], "/use 0 10")
    local food = findCell(specs, "food")
    eq(food.macros[""], "/use 0 14", "better bread (level 5) over level 1")
    eq(findCell(specs, "drink").macros[""], "/use 0 13")
    eq(findCell(specs, "health").macros[""], "/use 0 15")
    falsy(findCell(specs, "mana"), "no mana potion carried")
    falsy(findCell(specs, "bandage"))
end)

test("consumables: buff food kept back, too-high items skipped", function()
    ozzy({ level = 3 })
    S.tooltips["0:12"] = { "Restores 61 health over 18 sec.", "Must remain seated while eating." }
    M.Put(0, 14, BREAD2, 3) -- level 5 bread at level 3
    local specs = ns.ConsumablesBar.Specs()
    eq(findCell(specs, "food").macros[""], "/use 0 12")
    S.tooltips["0:12"] = { "Restores 61 health.", "If you spend at least 10 seconds eating you will become well fed." }
    M.Clear(0, 14)
    specs = ns.ConsumablesBar.Specs()
    falsy(findCell(specs, "food"), "buff food is not the plain food button")
end)

test("consumables: healthstones never count as food or potions", function()
    ozzy()
    M.Put(0, 10, HS_MINOR, 1)
    S.tooltips["0:10"] = { "Instantly restores 120 health." }
    local scan = ns.Consumables.Scan()
    eq(scan.health.count, 0)
    eq(scan.healthstone.count, 1)
end)

test("consumables bar: frozen in combat, counts only", function()
    ozzy()
    M.Put(0, 10, HS_MINOR, 1)
    ns.ConsumablesBar.Refresh()
    local b = OzzysConsumablesBar_healthstone
    eq(b:GetAttribute("macrotext"), "/use 0 10")
    S.combat = true
    M.Clear(0, 10)
    M.Put(0, 9, HS_MINOR, 1)
    ns.ConsumablesBar.Refresh()
    eq(b:GetAttribute("macrotext"), "/use 0 10", "unchanged in combat")
    S.combat = false
    M.Fire("PLAYER_REGEN_ENABLED")
    settle()
    eq(b:GetAttribute("macrotext"), "/use 0 9", "re-aimed after combat")
end)

----------------------------------------------------------------------------
test("Warlock bar: demon, Healthstone, Life Tap; one action per press", function()
    ozzy()
    local specs = ns.WarlockBar.Specs()
    local demon = findCell(specs, "demon")
    truthy(demon, "demon cell")
    eq(demon.macros["1"], "/cast Summon Voidwalker", "Affliction levels with the Voidwalker")
    eq(demon.macros["2"], "/cast Summon Imp")
    eq(demon.macros["3"], "/cast [@pet,exists,nodead] Health Funnel")
    local hs = findCell(specs, "healthstone")
    eq(hs.macros[""], "/cast " .. D.Stones.healthstone.create[1].name)
    falsy(findCell(specs, "soulstone"), "no Soulstone known yet")
    eq(findCell(specs, "lifeTap").macros[""], "/cast Life Tap")
    for _, s in ipairs(specs) do
        for _, m in pairs(s.macros) do
            local casts = 0
            for _ in m:gmatch("/cast") do casts = casts + 1 end
            truthy(casts <= 1, s.key .. ": one cast per press")
        end
    end
end)

test("Warlock bar: Destruction picks the Imp; your own choice wins", function()
    ozzy()
    ns.db.char.spec = "destruction"
    eq(ns.Demon.Pick().key, "imp")
    ns.db.char.warlockBar.demon = "Summon Voidwalker"
    eq(ns.Demon.Pick().key, "voidwalker")
    ns.db.char.warlockBar.demon = "Summon Felhunter" -- not known: ignored
    eq(ns.Demon.Pick().key, "imp")
    ns.db.char.warlockBar.demon = nil
    ns.db.char.spec = "affliction"
end)

test("Warlock bar: buttons change only out of combat", function()
    ozzy()
    ns.WarlockBar.Refresh()
    local b = OzzysWarlockBar_healthstone
    local before = b:GetAttribute("macrotext")
    S.combat = true
    M.Put(0, 10, HS_MINOR, 1)
    ns.WarlockBar.Refresh()
    eq(b:GetAttribute("macrotext"), before)
    S.combat = false
    M.Fire("PLAYER_REGEN_ENABLED")
    settle()
    eq(b:GetAttribute("macrotext"), "/use 0 10")
end)

test("Warlock bar: no shard makes the stone cell a hint, not a failing cast", function()
    ozzy({ shards = 0 })
    local hs = findCell(ns.WarlockBar.Specs(), "healthstone")
    truthy(hs.dim)
    eq(hs.macros[""], nil)
end)

----------------------------------------------------------------------------
test("demon: state, readable and hidden values", function()
    ozzy()
    falsy(ns.Demon.State().has)
    S.pet = { name = "Gorzak", family = "Voidwalker", health = 300, healthMax = 400, mana = 50, manaMax = 100 }
    local d = ns.Demon.State()
    truthy(d.has)
    eq(d.demon.key, "voidwalker")
    eq(d.healthPct, 75)
    eq(d.manaPct, 50)
    M.InstallSecrets()
    S.pet.secret, S.pet.secretFamily = true, true
    d = ns.Demon.State()
    eq(d.healthPct, nil, "secret health is unknown")
    eq(ns.Demon.Text(d.healthPct, "Health"), "Health hidden")
    eq(d.demon, nil, "secret family and no summon seen: no guess")
    M.SPELL_NAMES[697] = "Summon Voidwalker"
    ns.Demon.OnOwnCast(697)
    eq(ns.Demon.State().demon.key, "voidwalker", "from your own summon cast")
    M.RemoveSecrets()
end)

test("demon: the next demon quest for a Forsaken Warlock", function()
    ozzy({ level = 12 })
    local nxt = ns.Demon.Next(12)
    truthy(nxt, "a next demon")
    eq(nxt.demon.key, "succubus")
    falsy(nxt.ready, "not at 12")
    ozzy({ level = 20 })
    nxt = ns.Demon.Next(20)
    truthy(nxt.ready)
    truthy(nxt.quest.where:find("Undercity", 1, true), "Undercity version for Undead")
    ns.db.char.quests.done[nxt.quest.key] = true
    local after = ns.Demon.Next(20)
    truthy(after == nil or after.demon.key ~= "succubus", "marked done moves on")
    ns.db.char.quests.done = {}
end)

test("demon: Voidwalker quest for Undead at 10 when only the Imp is known", function()
    ozzy({ level = 10 })
    S.spells["Summon Voidwalker"] = nil
    local nxt = ns.Demon.Next(10)
    eq(nxt.demon.key, "voidwalker")
    truthy(nxt.ready)
    S.raceFile, S.race, S.faction = "Human", "Human", "Alliance"
    nxt = ns.Demon.Next(10)
    truthy(nxt.quest.where:find("Stormwind", 1, true) or nxt.quest.where:find("Goldshire", 1, true), "Alliance version")
end)

----------------------------------------------------------------------------
test("reminders: no demon, no armor, no Healthstone; quiet in combat, dead, on a taxi", function()
    ozzy()
    local ids = {}
    for _, e in ipairs(ns.Warlock.Reminders()) do ids[e.id] = true end
    truthy(ids.noDemon, "no demon")
    truthy(ids.noArmor, "no Demon Skin")
    truthy(ids.noHealthstone, "no Healthstone")
    S.pet = { name = "Gorzak", family = "Voidwalker", health = 1, healthMax = 1, mana = 1, manaMax = 1 }
    S.auras["Demon Skin"] = true
    M.Put(0, 10, HS_MINOR, 1)
    ids = {}
    for _, e in ipairs(ns.Warlock.Reminders()) do ids[e.id] = true end
    falsy(ids.noDemon) falsy(ids.noArmor) falsy(ids.noHealthstone)
    ozzy()
    S.combat = true
    eq(#ns.Warlock.Reminders(), 0, "combat")
    S.combat = false
    S.taxi = true
    eq(#ns.Warlock.Reminders(), 0, "taxi")
    S.taxi = false
    S.deadOrGhost = true
    eq(#ns.Warlock.Reminders(), 0, "dead")
end)

test("reminders: hidden auras give no armor reminder (never guess)", function()
    ozzy()
    M.InstallSecrets()
    S.aurasSecret = true
    for _, e in ipairs(ns.Warlock.Reminders()) do falsy(e.id == "noArmor", "armor reminder while hidden") end
    M.RemoveSecrets()
end)

test("reminders: Soulstone before a pull, only when yours is ready and no one has one", function()
    ozzy({ level = 20 })
    know(D.Stones.soulstone.create[1].name)
    M.Put(0, 10, SS_MINOR, 1)
    local function has(id) for _, e in ipairs(ns.Warlock.Reminders()) do if e.id == id then return e end end end
    truthy(has("noSoulstone"))
    S.cooldowns[SS_MINOR] = { S.time - 60, 1800 }
    falsy(has("noSoulstone"), "on cooldown")
    S.cooldowns[SS_MINOR] = nil
    S.party.party1 = { auras = { [D.SOULSTONE_AURA] = true } }
    falsy(has("noSoulstone"), "your healer has one")
    S.party.party1 = { auras = {} }
    truthy(has("noSoulstone").detail:find("healer", 1, true))
end)

test("trainer note: one line at level up with new spells and the demon quest", function()
    ozzy({ level = 19 })
    ns.db.char.lastLevel = 19
    printed = {}
    S.level = 20
    M.Fire("PLAYER_LEVEL_UP", 20)
    truthy(printedHas("Level 20: new at your Warlock trainer"), "trainer line")
    truthy(printedHas("quest is open"), "demon quest line")
end)

----------------------------------------------------------------------------
test("DoTs: time left when readable, not on, hidden with your own cast time", function()
    ozzy()
    S.target = { hostile = true, guid = "Creature-0-77" }
    S.targetAuras["Corruption"] = { expirationTime = S.time + 12 }
    local rows = ns.Dots.Rows()
    local by = {}
    for _, r in ipairs(rows) do by[r.name] = r end
    eq(by.Corruption.state, "on")
    eq(math.floor(by.Corruption.left), 12)
    eq(by.Immolate.state, "off")
    eq(ns.Dots.RowText(by.Immolate), "Immolate  not on")
    M.InstallSecrets()
    S.targetAurasSecret = true
    M.SPELL_NAMES[172] = "Corruption"
    ns.Dots.OnOwnCast(172)
    S.time = S.time + 5
    rows = ns.Dots.Rows()
    for _, r in ipairs(rows) do by[r.name] = r end
    eq(by.Corruption.state, "hidden")
    eq(ns.Dots.RowText(by.Corruption), "Corruption  hidden  (cast 5s ago)")
    eq(ns.Dots.RowText(by.Immolate), "Immolate  hidden", "never cast: just hidden")
    S.target.guid = "Creature-0-88"
    for _, r in ipairs(ns.Dots.Rows()) do by[r.name] = r end
    eq(by.Corruption.ago, nil, "another target: no cast time")
    M.RemoveSecrets()
end)

test("DoT tracker: ticker only while on and you have an enemy target", function()
    ozzy()
    ns.Features.Set("dots", true)
    settle()
    falsy(ns.DotFrame.Ticking(), "no target")
    S.target = { hostile = true }
    M.Fire("PLAYER_TARGET_CHANGED")
    truthy(ns.DotFrame.Ticking())
    truthy(ns.DotFrame.IsShown())
    S.target = nil
    M.Fire("PLAYER_TARGET_CHANGED")
    falsy(ns.DotFrame.Ticking())
    S.target = { hostile = true }
    M.Fire("PLAYER_TARGET_CHANGED")
    ns.Features.Set("dots", false)
    falsy(ns.DotFrame.Ticking(), "off cancels the ticker")
    falsy(ns.DotFrame.IsShown())
    falsy(ns.Boot.Registered("PLAYER_TARGET_CHANGED"), "event dropped")
    S.target = nil
end)

----------------------------------------------------------------------------
-- Each switch really turns its feature off (events, frames, entries), and on again.
local OWN = {
    warlockBar = { frame = "OzzysWarlockBar", events = {} },
    consumables = { frame = "OzzysConsumablesBar", events = {} },
    shards = { frame = "OzzysShardCounter", events = {} },
    dots = { events = { "PLAYER_TARGET_CHANGED" } },
    panel = { frame = "OzzysAddonPanel", events = {} },
    trainer = { events = {} },
}

test("each switch on, off and on again", function()
    ozzy({ shards = 2 })
    M.Put(0, 10, HS_MINOR, 1)
    S.target = { hostile = true }
    local F = ns.Features
    F.SetAll(true)
    settle()
    for _, d in ipairs(F.LIST) do
        local key = d.key
        F.Set(key, false)
        settle()
        eq(F.On(key), false, key)
        local own = OWN[key]
        if own and own.frame then
            local fr = rawget(_G, own.frame)
            falsy(fr and fr:IsShown(), key .. ": frame hidden when off")
        end
        for _, ev in ipairs(own and own.events or {}) do falsy(ns.Boot.Registered(ev), key .. ": " .. ev .. " still registered") end
        if key == "shards" then eq(#ns.Attention.ShardEntries(), 0, "no shard warnings") end
        if key == "reminders" then eq(#ns.Warlock.Reminders(), 0, "no reminders") end
        if key == "warlockBar" then eq(#ns.WarlockBar.Specs(), 0) end
        if key == "consumables" then eq(#ns.ConsumablesBar.Specs(), 0) end
        if key == "dots" then falsy(ns.DotFrame.Ticking(), "no ticker") end
        if key == "guides" then falsy(ns.UI.PanelEnabled("learn")) end
        if key == "demons" then falsy(ns.UI.PanelEnabled("demons")) end
        if key == "trainer" then
            printed = {}
            ns.Warlock.TrainerNote(30)
            falsy(printedHas("trainer"), "no trainer line when off")
        end
        F.Set(key, true)
        settle()
        eq(F.On(key), true, key .. " back on")
        if own and own.frame and key ~= "panel" then
            local fr = rawget(_G, own.frame)
            truthy(fr and fr:IsShown(), key .. ": frame back")
        end
    end
    S.target = nil
end)

test("everything off: only core events, no frames, no ticker, no chat, every screen renders", function()
    ozzy({ shards = 0 })
    S.target = { hostile = true }
    ns.Features.SetAll(false)
    settle()
    for event in pairs(ns.Boot.EVENTS) do
        if event ~= "PLAYER_REGEN_ENABLED" then falsy(ns.Boot.Registered(event), event .. " registered with everything off") end
    end
    eq(#shownFrames(), 0, "frames shown: " .. table.concat(shownFrames(), ","))
    falsy(ns.DotFrame.Ticking())
    printed = {}
    ns.Announce()
    M.Fire("PLAYER_LEVEL_UP", 13)
    eq(#printed, 0, "no chat lines")
    eq(#ns.Attention.List(), 0)
    renderAll("all off")
    ns.Features.SetAll(true)
    ns.Features.Set("dots", false)
    S.target = nil
end)

test("secure switch flipped in combat waits for combat to end", function()
    ozzy()
    S.combat = true
    eq(ns.Features.Set("warlockBar", false), "after combat")
    eq(ns.Features.On("warlockBar"), true)
    eq(ns.Features.Shown("warlockBar"), false)
    S.combat = false
    M.Fire("PLAYER_REGEN_ENABLED")
    eq(ns.Features.On("warlockBar"), false)
    ns.Features.Set("warlockBar", true)
end)

test("login with everything off and with everything on", function()
    for _, on in ipairs({ false, true }) do
        ozzy()
        ns.Features.SetAll(on)
        M.Fire("PLAYER_LOGIN")
        settle()
        renderAll(on and "login on" or "login off")
    end
    ns.Features.Set("dots", false)
end)

----------------------------------------------------------------------------
test("every screen renders: low level, level 60 with everything, in combat with secrets", function()
    ozzy({ level = 1, shards = 0 })
    S.spells = { ["Summon Imp"] = true, ["Shadow Bolt"] = true }
    renderAll("level 1")
    ozzy({ level = 60, shards = 30 })
    for _, s in ipairs(D.Spells) do S.spells[s.name] = true end
    for _, k in ipairs(ns.Stones.KINDS) do for _, r in ipairs(D.Stones[k].create) do S.spells[r.name] = true end end
    M.EquipBag(1, POUCH, 4, 4)
    S.pet = { name = "Gorzak", family = "Felhunter", health = 1, healthMax = 2, mana = 1, manaMax = 2 }
    renderAll("level 60")
    M.InstallSecrets()
    S.combat, S.aurasSecret, S.targetAurasSecret = true, true, true
    S.pet.secret = true
    renderAll("combat")
    S.combat = false
    M.RemoveSecrets()
end)

test("slash commands", function()
    ozzy()
    local before = ns.UI.IsShown()
    SlashCmdList.OZZYSADDON("")
    eq(ns.UI.IsShown(), not before, "toggles the window")
    SlashCmdList.OZZYSADDON("demons")
    SlashCmdList.OZZYSADDON("shards")
    SlashCmdList.OZZYSADDON("features")
    printed = {}
    SlashCmdList.OZZYSADDON("debug")
    truthy(printedHas("shards="), "debug output")
    SlashCmdList.OZZYSADDON("reset")
    truthy(printedHas("default spots"))
    printed = {}
    SlashCmdList.OZZYSADDON("nonsense")
    truthy(printedHas("/ozzy"), "help line")
    -- reset and debug also work with every feature off (bars never built)
    ns.Features.SetAll(false)
    printed = {}
    SlashCmdList.OZZYSADDON("reset")
    truthy(printedHas("default spots"), "reset with everything off")
    SlashCmdList.OZZYSADDON("debug")
    truthy(printedHas("features on: "), "debug with everything off")
    ns.Features.SetAll(true)
end)

test("not a Warlock: no bars, counter or panel", function()
    ozzy()
    S.class = "MAGE"
    M.Fire("PLAYER_LOGIN")
    settle()
    falsy(ns.isWarlock)
    eq(#ns.WarlockBar.Specs(), 0)
    eq(#ns.ConsumablesBar.Specs(), 0)
    local _, _, show = ns.ShardCounter.View()
    falsy(show)
    S.class = "WARLOCK"
    M.Fire("PLAYER_LOGIN")
    settle()
end)

test("refuses to run outside WoW Forever", function()
    local saved = WOW_PROJECT_ID
    rawset(_G, "WOW_PROJECT_ID", 2)
    local other = M.LoadAddon("OzzysAddon_Forever.toc", ".")
    truthy(other.disabled)
    rawset(_G, "WOW_PROJECT_ID", saved)
end)

io.write(("%d passed, %d failed\n"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
