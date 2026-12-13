-- Features: one on/off switch per feature (Settings > Features).
--
-- A feature that is off is really off: Core/Boot.lua registers only the events
-- an enabled feature needs, its frames are hidden, its OnUpdate scripts are
-- cleared, and it adds no warnings, chat lines or reminders. Switching works
-- without /reload. Features that own secure buttons (the Warlock bar and the
-- consumables bar) can only show or hide out of combat (Blizzard rule): a
-- switch flipped in combat is saved and applied when combat ends.
--
-- Storage: OzzysAddonCharDB.features[key] = true|false (per character).
-- `default = false` starts a feature off for a new character.
local _, ns = ...

local F = {}
ns.Features = F

-- Order = the order in Settings > Features.
F.LIST = {
    { key = "warlockBar", group = "Warlock", label = "Warlock bar", secure = true,
        desc = "Summon your demon, Healthstone and Soulstone (uses the one in your bags, or creates one when you have none), Spellstone or Firestone, and Life Tap. One press is one cast. The buttons only change out of combat." },
    { key = "shards", group = "Warlock", label = "Soul Shard counter and warnings",
        desc = "A small counter with your Soul Shards, and a warning when you are low, over the number you want to carry, or your bags or shard bag are full. It only suggests: you delete shards yourself." },
    { key = "demons", group = "Warlock", label = "Demon screen",
        desc = "Your demon now (health and mana where the game shows them), the demons you have, and the class quest that gets you the next one." },
    { key = "dots", group = "Warlock", label = "DoT tracker on your target", default = false,
        desc = "Your Corruption, Curses, Immolate and other DoTs on your current target, with time left. Off by default: WoW Forever hides your target's auras in combat, so in a fight it mostly says \"hidden\" and when you last cast each one." },
    { key = "reminders", group = "Warlock", label = "Reminders",
        desc = "Out of combat only: no demon out, no Demon Skin or Demon Armor, no Healthstone, no Soulstone on anyone before a pull, no weapon stone, and your next class quest." },
    { key = "trainer", group = "Warlock", label = "Trainer note at level up",
        desc = "A short chat note when new Warlock spells are waiting at your trainer, and when a demon quest opens up." },
    { key = "consumables", group = "Supplies", label = "Consumables bar", secure = true,
        desc = "Healthstone first, then food, drink, bandage, healing potion and mana potion: the best one you carry, and one press uses exactly that stack." },
    { key = "guides", group = "Guides", label = "Learn the Warlock screen",
        desc = "Simple guides: the three specs, demons made simple, Soul Shards and stones made simple, weapons by level, spells and class quests." },
    { key = "panel", group = "Window", label = "Needs attention panel",
        desc = "The small on-screen list of what needs your attention. Click it to open the window." },
    { key = "minimap", group = "Window", label = "Minimap button",
        desc = "Opens the window. /ozzy always works." },
}
F.BY_KEY = {}
for _, d in ipairs(F.LIST) do F.BY_KEY[d.key] = d end

F.pending = {} -- key -> value waiting for combat to end

local function store()
    return ns.db and ns.db.char and ns.db.char.features
end

-- Is the feature on? Unknown keys are an error (tests catch typos).
function F.On(key)
    assert(F.BY_KEY[key], "unknown feature " .. tostring(key))
    local s = store()
    if not s then return false end
    return s[key] == true
end

function F.Defaults()
    local t = {}
    for _, d in ipairs(F.LIST) do t[d.key] = d.default ~= false end
    return t
end

-- Turn a feature on or off. Returns "applied" or "after combat".
function F.Set(key, on)
    assert(F.BY_KEY[key], "unknown feature " .. tostring(key))
    on = on and true or false
    local def = F.BY_KEY[key]
    if def.secure and InCombatLockdown() then
        F.pending[key] = on
        ns.Print(def.label .. ": " .. (on and "on" or "off") .. " after combat (Blizzard only lets buttons change out of combat).")
        return "after combat"
    end
    F.pending[key] = nil
    store()[key] = on
    ns.Fire("FEATURE_CHANGED", key, on)
    return "applied"
end

-- Flipped in combat: apply now (PLAYER_REGEN_ENABLED).
function F.ApplyPending()
    for key, on in pairs(F.pending) do
        F.pending[key] = nil
        store()[key] = on
        ns.Fire("FEATURE_CHANGED", key, on)
    end
end

-- The value Settings should show (the pending one, if any).
function F.Shown(key)
    if F.pending[key] ~= nil then return F.pending[key] end
    return F.On(key)
end

function F.AnyOn(...)
    for i = 1, select("#", ...) do
        if F.On(select(i, ...)) then return true end
    end
    return false
end

function F.SetAll(on)
    for _, d in ipairs(F.LIST) do F.Set(d.key, on) end
end
