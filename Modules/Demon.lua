-- Demons: which one is out, its health and mana where readable, which ones you
-- know, the one to summon for your spec, and the quest for the next one.
--
-- Forever rules (docs/API-CHECK.md): UnitHealth and UnitPower can return
-- secret values. A StatusBar draws a secret value, so the bars still move;
-- the numbers say "hidden". The demon's family (UnitCreatureFamily) can be
-- secret where unit identity is restricted; then the addon uses the last demon
-- you summoned yourself (your own UNIT_SPELLCAST_SUCCEEDED), and never guesses.
local _, ns = ...
local Spells = ns.Spells

local Demon = {}
ns.Demon = Demon

Demon.ICON = "Interface\\Icons\\Spell_Shadow_SummonImp"
Demon.lastSummoned = nil -- demon key from your own last summon cast

function Demon.Has()
    if not UnitExists("pet") then return false end
    if HasPetUI then
        local hasUI = HasPetUI()
        if ns.IsSecret(hasUI) then return true end
        return hasUI and true or false
    end
    return true
end

function Demon.ByKey(key)
    for _, d in ipairs(ns.Data.Demons) do if d.key == key then return d end end
    return nil
end

function Demon.BySummon(name)
    for _, d in ipairs(ns.Data.Demons) do if d.summon == name then return d end end
    return nil
end

-- Which demon is out: data record, or nil (none / can't tell).
function Demon.Current()
    if not Demon.Has() then return nil end
    local fam = ns.Readable(ns.Safe(UnitCreatureFamily, "pet"))
    if fam then
        for _, d in ipairs(ns.Data.Demons) do
            if d.name == fam or (d.family and d.family == fam) or (d.altName and d.altName == fam) then return d end
        end
    end
    return Demon.lastSummoned and Demon.ByKey(Demon.lastSummoned) or nil
end

-- Your own summon cast (UNIT_SPELLCAST_SUCCEEDED, player).
function Demon.OnOwnCast(spellID)
    spellID = ns.Readable(spellID)
    if not spellID then return nil end
    local name = C_Spell and C_Spell.GetSpellName and ns.Readable(ns.Safe(C_Spell.GetSpellName, spellID))
    local d = name and Demon.BySummon(name)
    if d then Demon.lastSummoned = d.key end
    return d
end

-- Raw values for a StatusBar (may be secret) and readable numbers (or nil).
local function power(fn, ...)
    local v = ns.Safe(fn, ...)
    return v, ns.Readable(v)
end

function Demon.State()
    local st = { has = Demon.Has() }
    if not st.has then return st end
    st.demon = Demon.Current()
    st.name = ns.Readable(ns.Safe(UnitName, "pet"))
    st.dead = ns.Readable(ns.Safe(UnitIsDead, "pet")) or false
    st.rawHealth, st.health = power(UnitHealth, "pet")
    st.rawHealthMax, st.healthMax = power(UnitHealthMax, "pet")
    st.rawMana, st.mana = power(UnitPower, "pet", 0)
    st.rawManaMax, st.manaMax = power(UnitPowerMax, "pet", 0)
    if st.health and st.healthMax and st.healthMax > 0 then st.healthPct = math.floor(st.health / st.healthMax * 100 + 0.5) end
    if st.mana and st.manaMax and st.manaMax > 0 then st.manaPct = math.floor(st.mana / st.manaMax * 100 + 0.5) end
    return st
end

-- "Health 80%" or "Health hidden".
function Demon.Text(pct, label)
    if pct then return ("%s %d%%"):format(label, pct) end
    return label .. " hidden"
end

-- Every demon you can summon now, in data order.
function Demon.Known()
    local out = {}
    for _, d in ipairs(ns.Data.Demons) do
        if d.summon and not d.temporary and Spells.Known(d.summon) then table.insert(out, d) end
    end
    return out
end

-- A DemonPick key: a demon key, or a group ("sayaad" = Succubus or Incubus).
-- Returns the first matching demon you know (or nil).
local function resolve(key)
    local d = Demon.ByKey(key)
    if d then return (d.summon and Spells.Known(d.summon)) and d or nil end
    for _, g in ipairs(ns.Data.Demons) do
        if g.group == key and g.summon and Spells.Known(g.summon) then return g end
    end
    return nil
end
Demon.Resolve = resolve

-- Do you have this demon or its pair (Succubus and Incubus are one choice)?
local function haveSlot(d)
    for _, o in ipairs(ns.Data.Demons) do
        if (o == d or (d.group and o.group == d.group)) then
            if o.summon and Spells.Known(o.summon) then return true end
            local q = Demon.QuestFor(o)
            if q and ns.db.char.quests.done[q.key] then return true end
        end
    end
    return false
end

-- The demon to summon for your spec: your choice in Settings, else the first
-- one you know from the spec's list (Data/Warlock.lua DemonPick).
function Demon.Pick(spec)
    local choice = ns.db.char.warlockBar.demon
    if choice and Spells.Known(choice) then return Demon.BySummon(choice) end
    spec = spec or ns.db.char.spec
    for _, key in ipairs(ns.Data.DemonPick[spec] or ns.Data.DemonPick.affliction) do
        local d = resolve(key)
        if d then return d end
    end
    return nil
end

-- The right-click demon: your choice, else the next one you know after the pick.
function Demon.Second(first)
    local choice = ns.db.char.warlockBar.demon2
    if choice and Spells.Known(choice) and (not first or choice ~= first.summon) then return Demon.BySummon(choice) end
    local spec = ns.db.char.spec
    for _, key in ipairs(ns.Data.DemonPick[spec] or ns.Data.DemonPick.affliction) do
        local d = resolve(key)
        if d and d ~= first then return d end
    end
    for _, d in ipairs(Demon.Known()) do if d ~= first then return d end end
    return nil
end

-- The quest record for a demon, for your faction and race (or nil).
function Demon.QuestFor(d, faction, race)
    if not d or not d.quests then return nil end
    faction = faction or select(2, UnitFactionGroup("player"))
    if not race then local _, file = UnitRace("player") race = file end
    local fallback
    for _, q in ipairs(d.quests) do
        if q.faction == faction then
            if q.races then
                for _, r in ipairs(q.races) do if r == race then return q end end
            else
                fallback = fallback or q
            end
        end
    end
    return fallback
end

-- Is a quest record done? true, false, or nil (unknown: no id and not marked).
function Demon.QuestDone(q)
    if not q then return nil end
    if ns.db.char.quests.done[q.key] then return true end
    local any = false
    for _, id in ipairs(q.ids or {}) do
        any = true
        if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
            local ok, done = pcall(C_QuestLog.IsQuestFlaggedCompleted, id)
            if ok and ns.Readable(done) then return true end
        end
    end
    return any and false or nil
end

-- The next demon you don't have yet that comes from a quest: { demon, quest, ready }.
function Demon.Next(level)
    level = level or UnitLevel("player") or 1
    for _, d in ipairs(ns.Data.Demons) do
        if d.summon and not haveSlot(d) then
            local q = Demon.QuestFor(d)
            if q and Demon.QuestDone(q) ~= true then
                return { demon = d, quest = q, ready = level >= (q.level or d.level) }
            elseif not q and d.trainer then
                return { demon = d, ready = level >= d.level }
            end
        end
    end
    return nil
end
