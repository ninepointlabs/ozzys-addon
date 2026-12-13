-- Soul Shards: how many you carry, your soul bags, and whether a new shard has room.
--
-- Shards are counted from your bags (the item id in Data/Warlock.lua). Nothing
-- here deletes or moves an item: the addon only suggests. Bag contents and
-- free slots are plain data on Forever (docs/API-CHECK.md).
local _, ns = ...
local Items = ns.Items

local Shards = {}
ns.Shards = Shards

Shards.ICON = "Interface\\Icons\\INV_Misc_Gem_Amethyst_02"

local function cfg() return ns.db.char.shards end

-- Do you use shards yet? (You get them from Drain Soul.)
function Shards.InUse()
    return ns.Spells.Known("Drain Soul")
end

-- { count, low, over, extra, cap, soulBags = { {bag, id, name, slots, free} }, soulSlots, soulFree,
--   normalFree, roomForShard, soulBagFull, outside (shards outside a soul bag while it has room) }
function Shards.State()
    local c = cfg()
    local st = { count = 0, soulBags = {}, soulSlots = 0, soulFree = 0, normalFree = 0, outside = 0, cap = c.cap }
    local soul = {}
    for bag = 1, Items.NumBags() do
        if Items.IsSoulBag(bag) then
            soul[bag] = true
            local id = Items.BagItemID(bag)
            local info = id and Items.Info(id)
            local free = Items.Free(bag)
            local slots = C_Container.GetContainerNumSlots(bag) or 0
            table.insert(st.soulBags, { bag = bag, id = id, name = info and info.name, slots = slots, free = free })
            st.soulSlots, st.soulFree = st.soulSlots + slots, st.soulFree + free
        end
    end
    for bag = 0, Items.NumBags() do
        if not soul[bag] and (C_Container.GetContainerNumSlots(bag) or 0) > 0 then
            local free, family = Items.Free(bag)
            if family == 0 then st.normalFree = st.normalFree + free end
        end
    end
    Items.EachSlot(function(bag, _, info)
        if info.itemID == ns.Data.SOUL_SHARD then
            local n = info.stackCount or 1
            st.count = st.count + n
            if not soul[bag] then st.outside = st.outside + n end
        end
    end)
    st.inUse = Shards.InUse()
    st.low = st.inUse and st.count <= c.low or false
    st.over = c.cap and st.count > c.cap or false
    st.extra = st.over and (st.count - c.cap) or 0
    st.roomForShard = (st.soulFree + st.normalFree) > 0
    st.soulBagFull = #st.soulBags > 0 and st.soulFree == 0
    if st.soulFree == 0 then st.outside = 0 end -- nothing to move if the soul bag is full
    return st
end

-- Short text for the counter and tooltips.
function Shards.Summary(st)
    st = st or Shards.State()
    local s = ("%d Soul Shard%s"):format(st.count, st.count == 1 and "" or "s")
    if #st.soulBags > 0 then s = s .. (" (shard bag %d/%d)"):format(st.soulSlots - st.soulFree, st.soulSlots) end
    return s
end
