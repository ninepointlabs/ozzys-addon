-- Home: shards, demon and stones at a glance, then "Needs attention".
local _, ns = ...
local UI = ns.UI

local function shardCard(st)
    local c = ns.db.char.shards
    return { label = "Soul Shards", title = tostring(st.count) .. (c.cap and (" of " .. c.cap) or ""),
        body = (#st.soulBags > 0 and ("Shard bag %d/%d"):format(st.soulSlots - st.soulFree, st.soulSlots)) or "No shard bag yet",
        tint = ((st.count == 0 and st.inUse) or not st.roomForShard) and UI.C.bad or (st.low and UI.C.warn or nil),
        progress = c.cap and { value = math.min(st.count, c.cap), max = c.cap } or nil,
        button = ns.Features.On("guides") and { label = "Shards", onClick = function() UI.Select("learn", "Shards and stones") end } or nil }
end

local function demonCard(d)
    local open = ns.Features.On("demons") and { label = "Demon", onClick = function() UI.Select("demons") end } or nil
    if not d.has then
        local pick = ns.Demon.Pick()
        return { label = "Demon", title = "None out", body = pick and ("Summon: " .. pick.name) or "Your Imp comes at level 1 or 2.",
            tint = pick and UI.C.warn or nil, button = open }
    end
    return { label = "Demon", title = d.dead and "Dead" or ((d.demon and d.demon.name) or d.name or "Out"),
        body = ns.Demon.Text(d.healthPct, "Health") .. " · " .. ns.Demon.Text(d.manaPct, "Mana"),
        tint = d.dead and UI.C.bad or nil, button = open }
end

local function stonesCard()
    local parts, warn = {}, false
    for _, kind in ipairs({ "healthstone", "soulstone" }) do
        local p = ns.Stones.Plan(kind)
        if p.mode then
            table.insert(parts, p.label .. ": " .. (p.count > 0 and p.count or "none"))
            if p.mode ~= "use" then warn = true end
        end
    end
    if #parts == 0 then return nil end
    return { label = "Stones", title = warn and "Make your stones" or "Ready", body = table.concat(parts, " · "), tint = warn and UI.C.warn or nil }
end

UI.RegisterPanel({
    key = "home", label = "Home",
    badge = function() return ns.Attention.Count() end,
    render = function(L, c)
        L:Title(("Welcome back, %s"):format(c.name or "Warlock"),
            ("Level %d %s %s"):format(c.level, c.race or "", c.class == "WARLOCK" and "Warlock" or (c.class or "")))
        if c.class ~= "WARLOCK" then
            L:Flag("This addon is made for Warlocks. The bars and warnings stay quiet for other classes.")
        end
        local F = ns.Features
        local cards = {}
        local st = ns.Shards.State()
        if F.On("shards") then table.insert(cards, shardCard(st)) end
        if F.On("demons") then table.insert(cards, demonCard(ns.Demon.State())) end
        if F.AnyOn("warlockBar", "reminders", "consumables") then
            local sc = stonesCard()
            if sc then table.insert(cards, sc) end
        end
        if #cards > 0 then L:CardRow(cards) end
        local anyOn = false
        for _, d in ipairs(F.LIST) do if F.On(d.key) then anyOn = true end end
        if not anyOn then
            L:Row({ chip = { text = "Off", kind = "neutral" }, title = "Every feature is switched off",
                sub = "Turn on what you want in Settings > Features.", button = { label = "Features", onClick = function() UI.Select("settings", "Features") end } })
        end
        local spec = ns.Data.SpecByKey[ns.db.char.spec]
        if spec then
            L:Row({ icon = spec.icon, title = "Your spec: " .. spec.name, sub = spec.role .. " Change it in Settings > General.",
                button = F.On("guides") and { label = "Guide", onClick = function() UI.Select("learn", "Your specs") end } or nil })
        end

        L:Label("Needs attention")
        local list = ns.Attention.List()
        for _, e in ipairs(list) do
            L:Row({ icon = e.icon, chip = { text = e.kind == "bad" and "Now" or (e.kind == "warn" and "Soon" or "Tip"), kind = e.kind == "info" and "info" or e.kind },
                title = e.title, sub = e.detail,
                button = e.open and { label = "Open", onClick = function() UI.Select(e.open[1], e.open[2]) end } or nil })
        end
        if #list == 0 then L:Row({ chip = { text = "All set", kind = "good" }, title = "Nothing needs your attention", sub = "Go make something regret it." }) end
        L:Note("The same list shows in the small on-screen panel (Settings > General). Drag it to move it.")
        L:Note("Reminders run out of combat only: WoW Forever hides your auras from addons in combat.")
    end,
})
