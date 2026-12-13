-- Warlock stones: Healthstone, Soulstone, Spellstone and Firestone.
--
-- For each kind: the best one in your bags (item ids from Data/Warlock.lua,
-- then the item name as a fallback, since Forever may use new ids), the best
-- Create spell you know (highest rank by id, its real name read from the game),
-- and the one-press macro: use the stone if you carry one, else create one.
-- Creating needs a Soul Shard; the button says so instead of failing.
local _, ns = ...
local Items, Spells = ns.Items, ns.Spells

local Stones = {}
ns.Stones = Stones

Stones.KINDS = { "healthstone", "soulstone", "spellstone", "firestone" }

local function def(kind) return ns.Data.Stones[kind] end

-- Which stone kind an item is (or nil).
function Stones.KindOf(id, name)
    for _, kind in ipairs(Stones.KINDS) do
        local d = def(kind)
        if d and d.items[id] then return kind, d.items[id] end
    end
    if name then
        for _, kind in ipairs(Stones.KINDS) do
            local d = def(kind)
            if d and name:find(d.label, 1, true) then return kind, 0 end
        end
    end
    return nil
end

-- Stones of one kind in your bags, best (highest rank, then smallest stack) first.
function Stones.InBags(kind)
    local list, total = {}, 0
    Items.EachSlot(function(bag, slot, info)
        local it = Items.Info(info.itemID)
        local k, rank = Stones.KindOf(info.itemID, it and it.name)
        if k == kind then
            local count = info.stackCount or 1
            total = total + count
            table.insert(list, { bag = bag, slot = slot, id = info.itemID, rank = rank or 0, count = count,
                name = it and it.name, icon = it and it.icon })
        end
    end)
    table.sort(list, function(a, b)
        if a.rank ~= b.rank then return a.rank > b.rank end
        if a.count ~= b.count then return a.count < b.count end
        return a.bag * 100 + a.slot < b.bag * 100 + b.slot
    end)
    return list, total
end

-- The highest rank of the Create spell you know: { name, id, level, rank } or nil.
-- Ranks share one name on Forever, so a rank is only claimed from its id; when
-- only the name is known, rank is nil and "/cast <name>" lets the game pick its
-- highest rank.
function Stones.BestCreate(kind)
    local d = def(kind)
    if not d then return nil end
    local function real(id) return C_Spell and C_Spell.GetSpellName and ns.Readable(ns.Safe(C_Spell.GetSpellName, id)) end
    for i = #d.create, 1, -1 do
        local r = d.create[i]
        if Spells.KnownId(r.id) then return { name = real(r.id) or r.name, id = r.id, level = r.level, rank = i } end
    end
    local first = d.create[1]
    if Spells.Known({ name = first.name, ids = {} }) then
        return { name = real(first.id) or first.name, id = first.id, level = first.level, rank = nil }
    end
    return nil
end

function Stones.KnowsAny(kind)
    return Stones.BestCreate(kind) ~= nil
end

-- What the stone button should do now:
-- { kind, mode = "use"|"create"|"noShard"|nil, stack, create, count, macro, title, lines }
function Stones.Plan(kind, shards)
    local d = def(kind)
    local list, total = Stones.InBags(kind)
    local best = list[1]
    local create = Stones.BestCreate(kind)
    local p = { kind = kind, label = d.label, stack = best, create = create, count = total, icon = d.icon, lines = {} }
    if best then
        p.mode = "use"
        p.icon = best.icon or d.icon
        if d.use == "self" then
            p.macro = ("/use %d %d"):format(best.bag, best.slot)
            table.insert(p.lines, "Click: use " .. (best.name or d.label) .. ".")
        elseif d.use == "friend" then
            p.macro = ("/use [@target,help,nodead] %d %d; [@player] %d %d"):format(best.bag, best.slot, best.bag, best.slot)
            table.insert(p.lines, "Click: put " .. (best.name or d.label) .. " on your friendly target, or on yourself.")
        elseif d.use == "weapon" then
            p.macro = ("/use %d %d\n/use 16"):format(best.bag, best.slot)
            table.insert(p.lines, "Click: put " .. (best.name or d.label) .. " on your main-hand weapon.")
        end
        if create then table.insert(p.lines, "You have one, so this uses it. Make more with " .. create.name .. ".") end
    elseif create then
        shards = shards or ns.Items.Count(ns.Data.SOUL_SHARD)
        if (d.shards or 0) > 0 and shards < d.shards then
            p.mode = "noShard"
            p.icon = d.icon
            table.insert(p.lines, "You have none, and " .. create.name .. " needs a Soul Shard. Drain Soul a mob as it dies.")
        else
            p.mode = "create"
            p.macro = "/cast " .. create.name
            table.insert(p.lines, "You have none. Click: " .. create.name .. (d.shards and d.shards > 0 and " (uses a Soul Shard)." or "."))
        end
    end
    return p
end

-- Is a weapon imbue on your main hand? true, false or nil (can't tell).
function Stones.MainHandImbued()
    if not GetWeaponEnchantInfo then return nil end
    local has = ns.Safe(GetWeaponEnchantInfo)
    if ns.IsSecret(has) then return nil end
    return has and true or false
end
