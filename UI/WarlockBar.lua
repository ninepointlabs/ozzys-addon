-- Warlock bar (feature "warlockBar"): demon, Healthstone, Soulstone, Spellstone
-- or Firestone, and Life Tap.
--
-- Each button is a secure macro of the addon's own: one press is one action.
-- What a button does is set out of combat from the spells you know and the
-- stones in your bags, and stays fixed in combat (Blizzard rule):
--   Demon       left: your demon for this spec, right: your second demon,
--               middle: Health Funnel on your demon
--   Stones      use the one in your bags; if you have none, create one
--   Life Tap    one cast
local _, ns = ...
local UI = ns.UI
local Spells, Stones = ns.Spells, ns.Stones

local WB = {}
ns.WarlockBar = WB

WB.bar = UI.SecureBar.New({
    name = "OzzysWarlockBar",
    cfg = function() return ns.db.char.warlockBar end,
    defaultPoint = { "BOTTOM", 0, 190 },
    afterClick = function() pcall(WB.Refresh) end,
})
local pending = false

local function stoneCell(key, kind, shards)
    local p = Stones.Plan(kind, shards)
    if not p.mode then return nil end
    local lines = {}
    for _, l in ipairs(p.lines) do table.insert(lines, l) end
    if p.count > 0 then table.insert(lines, ("%d in your bags"):format(p.count)) end
    return { key = key, icon = p.icon, count = p.count > 0 and p.count or "", dim = p.mode == "noShard",
        tint = p.mode ~= "use" and UI.C.warn or nil, tipTitle = p.label, tipLines = lines,
        macros = { [""] = p.macro } }
end
WB.StoneCell = stoneCell

-- Pure: the cells the bar should show now (tests read it).
function WB.Specs()
    local out = {}
    if not ns.Features.On("warlockBar") or not ns.isWarlock then return out end
    local show = ns.db.char.warlockBar.show
    local shards = ns.Items.Count(ns.Data.SOUL_SHARD)
    if show.demon then
        local first = ns.Demon.Pick()
        if first then
            local second = ns.Demon.Second(first)
            local funnel = Spells.Known("Health Funnel") and "Health Funnel" or nil
            local lines = { "Left-click: " .. first.summon .. (first.shard and " (uses a Soul Shard)" or "") }
            if second then table.insert(lines, "Right-click: " .. second.summon .. (second.shard and " (uses a Soul Shard)" or "")) end
            if funnel then table.insert(lines, "Middle-click: Health Funnel (heals your demon with your health)") end
            local cur = ns.Demon.Current()
            table.insert(lines, "Out now: " .. (cur and cur.name or (ns.Demon.Has() and "a demon" or "none")))
            local needShard = first.shard and shards == 0
            table.insert(out, { key = "demon", icon = Spells.Icon(first.summon), tipTitle = "Demon", tipLines = lines,
                tint = (not ns.Demon.Has() or needShard) and UI.C.warn or nil,
                macros = { ["1"] = "/cast " .. first.summon, ["2"] = second and ("/cast " .. second.summon) or nil,
                    ["3"] = funnel and "/cast [@pet,exists,nodead] Health Funnel" or nil } })
        end
    end
    if show.healthstone then
        local c = stoneCell("healthstone", "healthstone", shards)
        if c then table.insert(out, c) end
    end
    if show.soulstone then
        local c = stoneCell("soulstone", "soulstone", shards)
        if c then table.insert(out, c) end
    end
    if show.weaponStone then
        local kind = ns.Warlock.WeaponStoneKind()
        local c = kind and stoneCell("weaponStone", kind, shards)
        if c then table.insert(out, c) end
    end
    if show.lifeTap and Spells.Known("Life Tap") then
        local advice = ns.Warlock.LifeTapAdvice()
        table.insert(out, { key = "lifeTap", icon = Spells.Icon("Life Tap"), tipTitle = "Life Tap",
            tipLines = { "Trades some of your health for mana. Use it when your health is high and mana low, then eat or bandage up.",
                advice and "Now: mana low, health high. A good time to tap." or nil },
            tint = advice and UI.C.good or nil, macros = { [""] = "/cast Life Tap" } })
    end
    return out
end

-- Rebuild out of combat; in combat wait for PLAYER_REGEN_ENABLED.
function WB.Refresh()
    if not ns.db then return end
    if InCombatLockdown() then pending = true return end
    pending = false
    if not ns.Features.On("warlockBar") then
        if WB.bar.holder then WB.bar:Clear() end -- off: never built, or emptied
        return
    end
    WB.bar:Apply(WB.Specs())
end

function WB.AfterCombat()
    if pending then WB.Refresh() end
end

function WB.Shown() return WB.bar:Shown() end
