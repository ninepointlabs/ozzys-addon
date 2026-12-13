-- SavedVariables.
--
-- OzzysAddonDB      (account)        minimap angle, debug, what's new seen
-- OzzysAddonCharDB  (per character)  feature switches, spec, demon choice,
--                                     shard settings, frame positions, bar
--                                     options, reminders, class quests
local _, ns = ...

local DB = {}
ns.DB = DB

DB.SCHEMA = 1

local function deepDefaults(target, defaults)
    for k, v in pairs(defaults) do
        if type(v) == "table" then
            if type(target[k]) ~= "table" then target[k] = {} end
            deepDefaults(target[k], v)
        elseif target[k] == nil then
            target[k] = v
        end
    end
    return target
end
DB.deepDefaults = deepDefaults

DB.accountDefaults = {
    schema = DB.SCHEMA,
    minimap = { angle = 215, hide = false },
    debug = false,
    seenVersion = nil,        -- last version whose "What's new" chat line was shown
}

DB.charDefaults = {
    schema = DB.SCHEMA,
    features = {},            -- filled from Features.Defaults() in DB.Init
    spec = "affliction",      -- affliction | demonology | destruction (Settings > General)
    warlockBar = {
        point = nil, locked = false, scale = 1, vertical = false,
        show = { demon = true, healthstone = true, soulstone = true, weaponStone = true, lifeTap = true },
        demon = nil,          -- left-click demon (summon spell name); nil = suggested for your spec and level
        demon2 = nil,         -- right-click demon; nil = the next best one you know
        weaponStone = nil,    -- "Spellstone" | "Firestone" | nil = suggested for your spec
    },
    shards = {
        low = 3,              -- "low on shards" at or below this many
        cap = 20,             -- "more than you need" above this many (suggest only)
        counter = true,       -- the small on-screen counter
        chat = true,          -- one chat line when you drop to low or fill your bags
        point = nil, locked = false,
    },
    consumables = {
        point = nil, locked = false, scale = 1, vertical = false,
        show = { healthstone = true, food = true, drink = true, bandage = true, health = true, mana = true },
    },
    dots = { point = nil, locked = false },
    reminders = { demon = true, armor = true, healthstone = true, soulstone = true, weaponStone = true, quest = true },
    panel = { onlyWhenNeeded = false, point = nil, locked = false },
    window = { tab = "home" },
    quests = { done = {} },   -- quest key -> true (marked done by hand)
    lastLevel = nil,
}

-- Wire up (or create) the saved tables. Pure function of its inputs so tests can
-- drive it without a client.
function DB.Init(account, char)
    account, char = account or {}, char or {}
    local fresh = next(char) == nil
    account = deepDefaults(account, DB.accountDefaults)
    char = deepDefaults(char, DB.charDefaults)
    if fresh then
        -- A new character follows the account's minimap choice.
        char.features.minimap = not account.minimap.hide
    end
    deepDefaults(char.features, ns.Features.Defaults())
    char.schema = DB.SCHEMA
    DB.global, DB.char = account, char
    ns.db = { global = account, char = char }
    return account, char
end
