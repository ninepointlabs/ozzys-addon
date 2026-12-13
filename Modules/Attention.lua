-- "Needs attention": one list for the panel, the Home screen and the minimap badge.
-- Each entry: { id, kind ("bad"|"warn"|"info"), title, detail, icon, open = { screen, sub } }
local _, ns = ...

local Attention = {}
ns.Attention = Attention

-- Shard warnings (feature "shards"). Suggestions only: nothing is deleted.
function Attention.ShardEntries(st)
    local out = {}
    if not ns.Features.On("shards") or not ns.isWarlock then return out end
    st = st or ns.Shards.State()
    local icon = ns.Shards.ICON
    local open = ns.Features.On("guides") and { "learn", "Shards and stones" } or nil
    if st.inUse and st.count == 0 then
        table.insert(out, { id = "noShards", kind = "bad", icon = icon, open = open, title = "No Soul Shards",
            detail = "Drain Soul a mob as it dies to get one. Your Voidwalker, Healthstones and Soulstones need them." })
    elseif st.low then
        table.insert(out, { id = "lowShards", kind = "warn", icon = icon, open = open, title = ("Low on Soul Shards: %d left"):format(st.count),
            detail = "Finish a few mobs with Drain Soul to get more." })
    end
    if not st.roomForShard then
        table.insert(out, { id = "bagsFull", kind = "bad", icon = icon, open = open, title = "Your bags are full",
            detail = "Drain Soul gives no shard without a free slot. Sell or delete something." })
    elseif st.soulBagFull then
        table.insert(out, { id = "soulBagFull", kind = "warn", icon = icon, open = open, title = "Your shard bag is full",
            detail = ("New shards go into your other bags. You carry %d."):format(st.count) })
    end
    if st.over then
        table.insert(out, { id = "overCap", kind = "info", icon = icon, open = { "settings", "General" },
            title = ("More shards than you need: %d (you chose %d)"):format(st.count, st.cap),
            detail = ("You could delete %d to free bag space. The addon never deletes them for you."):format(st.extra) })
    end
    if st.outside > 0 then
        table.insert(out, { id = "shardsOutside", kind = "info", icon = icon, title = ("%d shard%s outside your shard bag"):format(st.outside, st.outside == 1 and "" or "s"),
            detail = "Drag them into your shard bag to free normal bag space." })
    end
    return out
end

function Attention.List(noReminders)
    local out = {}
    if not ns.db then return out end
    for _, e in ipairs(Attention.ShardEntries()) do table.insert(out, e) end
    if ns.Features.On("demons") and ns.isWarlock then
        local d = ns.Demon.State()
        if d.has and d.dead then
            table.insert(out, { id = "demonDead", kind = "bad", icon = ns.Demon.ICON, open = { "demons" },
                title = "Your demon is dead", detail = "Summon it again." })
        end
    end
    if not noReminders then for _, e in ipairs(ns.Warlock.Reminders()) do table.insert(out, e) end end
    return out
end

function Attention.Count()
    local n = 0
    for _, e in ipairs(Attention.List()) do if e.kind ~= "info" then n = n + 1 end end
    return n
end
