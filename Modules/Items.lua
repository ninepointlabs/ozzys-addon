-- Item and bag helpers: bag scans, equipped bags, soul bags, free slots.
-- See docs/API-CHECK.md for where each call comes from.
local _, ns = ...

local Items = {}
ns.Items = Items

Items.CLASS_CONSUMABLE = 0
Items.CLASS_CONTAINER = 1
Items.CLASS_WEAPON = 2
Items.SUB_SOUL_BAG = 1      -- container subclass 1 = Soul Bag (classic ids)
Items.SUB_FOOD = 5          -- Enum.ItemConsumableSubclass.Fooddrink
Items.FAMILY_SOUL = 4       -- bag family bit for soul shards (GetContainerNumFreeSlots)

local function instant(id)
    if not id or not (C_Item and C_Item.GetItemInfoInstant) then return nil end
    local itemID, _, subType, equipLoc, icon, classID, subclassID = C_Item.GetItemInfoInstant(id)
    if not itemID then return nil end
    return { id = itemID, subType = subType, equipLoc = equipLoc, icon = icon, classID = classID, subclassID = subclassID }
end
Items.Instant = instant

-- Name, link, quality, level, stack size and vendor price (may be nil until cached).
function Items.Info(id)
    local t = instant(id)
    if not t then return nil end
    local name, link, quality, ilvl, minLevel, _, _, stack, _, _, sellPrice = C_Item.GetItemInfo(id)
    t.name = name or (C_Item.GetItemNameByID and C_Item.GetItemNameByID(t.id)) or ("item " .. t.id)
    t.link, t.quality, t.ilvl, t.minLevel = link, quality, ilvl, minLevel
    t.stack = stack
    t.sellPrice = sellPrice or 0
    return t
end

function Items.NumBags()
    return NUM_BAG_SLOTS or 4
end

-- fn(bag, slot, info) for every filled slot in the backpack and bags 1-4.
-- info = C_Container.GetContainerItemInfo (stackCount, itemID, hyperlink, ...).
function Items.EachSlot(fn)
    for bag = 0, Items.NumBags() do
        local n = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, n do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then fn(bag, slot, info) end
        end
    end
end

-- How many of an item you carry (bags 0-4).
function Items.Count(id)
    local n = 0
    Items.EachSlot(function(_, _, info) if info.itemID == id then n = n + (info.stackCount or 1) end end)
    return n
end

-- The item equipped in bag slot `bag` (1-4), or nil.
function Items.BagItemID(bag)
    if bag == 0 or not C_Container.ContainerIDToInventoryID then return nil end
    local inv = C_Container.ContainerIDToInventoryID(bag)
    return inv and GetInventoryItemID("player", inv) or nil
end

-- Free slots and bag family of one bag (family 0 = any item).
function Items.Free(bag)
    if not C_Container.GetContainerNumFreeSlots then return 0, 0 end
    local free, family = C_Container.GetContainerNumFreeSlots(bag)
    return ns.Readable(free) or 0, ns.Readable(family) or 0
end

local function hasBit(n, b) return math.floor((n or 0) / b) % 2 == 1 end

-- Is the bag in slot `bag` a soul bag? (bag family bit, then the item class.)
function Items.IsSoulBag(bag)
    if bag == 0 then return false end
    local _, family = Items.Free(bag)
    if hasBit(family, Items.FAMILY_SOUL) then return true end
    local id = Items.BagItemID(bag)
    local t = id and instant(id)
    if t and t.classID == Items.CLASS_CONTAINER and t.subclassID == Items.SUB_SOUL_BAG then return true end
    return id ~= nil and ns.Data.ShardBags[id] ~= nil
end

function Items.Money(copper)
    copper = math.floor(copper or 0)
    local g, s, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
    local parts = {}
    if g > 0 then table.insert(parts, g .. "g") end
    if s > 0 then table.insert(parts, s .. "s") end
    if c > 0 or #parts == 0 then table.insert(parts, c .. "c") end
    return table.concat(parts, " ")
end
