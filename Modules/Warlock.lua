-- Warlock: reminders, the trainer note at level up, and Life Tap advice.
--
-- What Forever lets an addon read (docs/API-CHECK.md):
--   * Your own auras can be hidden in combat, so reminders run out of combat only.
--   * Party members' auras are read out of combat only; hidden means no reminder.
--   * Item cooldowns and quest completion are plain data.
local _, ns = ...
local Spells = ns.Spells

local W = {}
ns.Warlock = W

local function cfg() return ns.db.char end

----------------------------------------------------------------------------
-- Armor (Demon Skin, later Demon Armor)
----------------------------------------------------------------------------
function W.BestArmor()
    for _, name in ipairs(ns.Data.Armor) do
        if Spells.Known(name) then return name end
    end
    return nil
end

-- The armor you have on: name, false (none) or nil (hidden right now).
function W.ArmorOn()
    return Spells.ActiveOf(ns.Data.Armor)
end

----------------------------------------------------------------------------
-- Soulstone on someone in your group (out of combat)
----------------------------------------------------------------------------
-- true (someone has one), false (no one), nil (can't tell).
function W.SoulstoneOnSomeone()
    local units = { "player" }
    if IsInGroup and IsInGroup() and not (IsInRaid and IsInRaid()) then
        for i = 1, 4 do table.insert(units, "party" .. i) end
    end
    local unknown = false
    for _, u in ipairs(units) do
        if UnitExists(u) then
            local data = ns.Safe(C_UnitAuras.GetAuraDataBySpellName, u, ns.Data.SOULSTONE_AURA, "HELPFUL")
            if ns.IsSecret(data) then unknown = true
            elseif type(data) == "table" then return true end
        end
    end
    if unknown then return nil end
    return false
end

-- Seconds left on an item's cooldown (0 = ready), or nil when unknown.
function W.ItemCooldown(id)
    local fn = C_Container and C_Container.GetItemCooldown
    if not fn or not id then return nil end
    local start, duration = ns.Safe(fn, id)
    start, duration = ns.Readable(start), ns.Readable(duration)
    if not start or not duration then return nil end
    if start == 0 or duration == 0 then return 0 end
    return math.max(0, start + duration - GetTime())
end

----------------------------------------------------------------------------
-- Life Tap: out of combat, low mana and plenty of health.
----------------------------------------------------------------------------
function W.LifeTapAdvice()
    if not Spells.Known("Life Tap") or InCombatLockdown() then return nil end
    local hp, hpMax = ns.Readable(ns.Safe(UnitHealth, "player")), ns.Readable(ns.Safe(UnitHealthMax, "player"))
    local mp, mpMax = ns.Readable(ns.Safe(UnitPower, "player", 0)), ns.Readable(ns.Safe(UnitPowerMax, "player", 0))
    if not (hp and hpMax and mp and mpMax) or hpMax == 0 or mpMax == 0 then return nil end
    local hpPct, mpPct = hp / hpMax, mp / mpMax
    if mpPct < 0.5 and hpPct > 0.8 then return { hp = hpPct, mp = mpPct } end
    return nil
end

----------------------------------------------------------------------------
-- Trainer
----------------------------------------------------------------------------
-- Trainer spells with a rank 1 level in (from, to] that you don't know yet.
function W.NewSpells(from, to)
    local out = {}
    for _, s in ipairs(ns.Data.Spells) do
        if not s.quest and s.level > from and s.level <= to and not Spells.Known(s) then table.insert(out, s) end
    end
    return out
end

-- All trainer spells up to your level that you don't know (Learn screen).
function W.Waiting(level)
    return W.NewSpells(0, level or UnitLevel("player") or 1)
end

-- PLAYER_LEVEL_UP: one chat line (feature "trainer"), plus a demon quest line.
function W.TrainerNote(newLevel)
    if not ns.Features.On("trainer") then return nil end
    local old = cfg().lastLevel or (newLevel - 1)
    cfg().lastLevel = newLevel
    local list = W.NewSpells(math.min(old, newLevel - 1), newLevel)
    if #list > 0 then
        local names = {}
        for _, s in ipairs(list) do table.insert(names, s.name) end
        ns.Print(("Level %d: new at your Warlock trainer: %s."):format(newLevel, table.concat(names, ", ")))
    end
    local nxt = ns.Demon.Next(newLevel)
    if nxt and nxt.quest and nxt.ready and (nxt.quest.level or 0) > math.min(old, newLevel - 1) then
        ns.Print(("Level %d: your %s quest is open: %s (%s)."):format(newLevel, nxt.demon.name, nxt.quest.name, nxt.quest.where))
    end
    return list
end

----------------------------------------------------------------------------
-- Reminders (feature "reminders"): out of combat only.
----------------------------------------------------------------------------
local function quiet()
    if InCombatLockdown() then return true end
    if UnitIsDeadOrGhost and ns.Readable(ns.Safe(UnitIsDeadOrGhost, "player")) then return true end
    if UnitOnTaxi and ns.Readable(ns.Safe(UnitOnTaxi, "player")) then return true end
    return false
end
W.Quiet = quiet

function W.Reminders()
    local out = {}
    if not ns.db or not ns.Features.On("reminders") or not ns.isWarlock or quiet() then return out end
    local r = cfg().reminders
    local function add(e) table.insert(out, e) end
    if r.demon and #ns.Demon.Known() > 0 and not ns.Demon.Has() and not (IsMounted and IsMounted()) then
        local pick = ns.Demon.Pick()
        add({ id = "noDemon", kind = "warn", icon = pick and Spells.Icon(pick.summon) or ns.Demon.ICON, open = { "demons" },
            title = "No demon out", detail = pick and (pick.summon .. " before your next pull.") or "Summon a demon before your next pull." })
    end
    if r.armor then
        local best = W.BestArmor()
        if best and W.ArmorOn() == false then
            add({ id = "noArmor", kind = "warn", icon = Spells.Icon(best), title = "No " .. best .. " on",
                detail = best .. " gives you armor and health regen. Recast it after you die." })
        end
    end
    if r.healthstone and ns.Stones.KnowsAny("healthstone") then
        local _, total = ns.Stones.InBags("healthstone")
        if total == 0 then
            local plan = ns.Stones.Plan("healthstone")
            add({ id = "noHealthstone", kind = "info", icon = ns.Data.Stones.healthstone.icon, open = { "learn", "Shards and stones" },
                title = "No Healthstone in your bags",
                detail = plan.mode == "noShard" and "Get a Soul Shard first (Drain Soul as a mob dies), then create one." or ("Create one: " .. plan.create.name .. ".") })
        end
    end
    if r.soulstone and ns.Stones.KnowsAny("soulstone") then
        local list = ns.Stones.InBags("soulstone")
        local cd = list[1] and W.ItemCooldown(list[1].id)
        local on = W.SoulstoneOnSomeone()
        if on == false and (not list[1] or cd == 0) then
            local inGroup = IsInGroup and IsInGroup()
            add({ id = "noSoulstone", kind = "info", icon = ns.Data.Stones.soulstone.icon, open = { "learn", "Shards and stones" },
                title = "No Soulstone on anyone",
                detail = (list[1] and "Put your Soulstone on " or "Create a Soulstone and put it on ") ..
                    (inGroup and "your healer (or yourself) before the next pull." or "yourself before a risky pull.") })
        end
    end
    if r.weaponStone then
        local kind = W.WeaponStoneKind()
        if kind and ns.Stones.MainHandImbued() == false then
            local plan = ns.Stones.Plan(kind)
            if plan.mode == "use" or plan.mode == "create" then
                add({ id = "noWeaponStone", kind = "info", icon = ns.Data.Stones[kind].icon, open = { "learn", "Shards and stones" },
                    title = "No " .. ns.Data.Stones[kind].label .. " on your weapon",
                    detail = plan.mode == "use" and ("Use your " .. (plan.stack.name or ns.Data.Stones[kind].label) .. " on your main hand.") or ("Create one: " .. plan.create.name .. ".") })
            end
        end
    end
    if r.quest then
        local nxt = ns.Demon.Next()
        if nxt and nxt.quest and nxt.ready then
            add({ id = "demonQuest", kind = "info", icon = ns.Demon.ICON, open = { "learn", "Class quests" },
                title = nxt.demon.name .. " quest", detail = ("%s: %s (%s)."):format(nxt.quest.name, nxt.quest.giver or "your trainer", nxt.quest.where) })
        end
    end
    return out
end

-- Spellstone or Firestone for the weapon reminder and the bar: your choice,
-- else the one your spec uses (Data/Warlock.lua), if you know how to make it.
function W.WeaponStoneKind()
    local choice = cfg().warlockBar.weaponStone
    local order = {}
    if choice then table.insert(order, choice:lower()) end
    for _, k in ipairs(ns.Data.WeaponStonePick[cfg().spec] or {}) do table.insert(order, k) end
    for _, k in ipairs(order) do
        if ns.Data.Stones[k] and ns.Data.Stones[k].use == "weapon" and (ns.Stones.KnowsAny(k) or ns.Stones.InBags(k)[1]) then return k end
    end
    return nil
end
