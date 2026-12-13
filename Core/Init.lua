-- Ozzy's Addon: namespace, client guard, tiny event bus.
local ADDON, ns = ...

ns.ADDON = ADDON
ns.TITLE = "Ozzy's Addon"
ns.VERSION = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON, "Version")) or "dev"
-- The Soul Shard icon.
ns.ICON = "Interface\\Icons\\INV_Misc_Gem_Amethyst_02"
-- Warlock class colour (RAID_CLASS_COLORS.WARLOCK), used as the window accent.
ns.ACCENT = { 0.529, 0.533, 0.933 }

-- Forever only. WOW_PROJECT_CAMELOT (= 18) is the Forever project id per the
-- wow-ui-source forever branch; refuse to run anywhere else.
ns.FOREVER_PROJECT_ID = WOW_PROJECT_CAMELOT or 18
ns.disabled = (WOW_PROJECT_ID ~= ns.FOREVER_PROJECT_ID)

local listeners = {}
function ns.On(event, fn)
    listeners[event] = listeners[event] or {}
    table.insert(listeners[event], fn)
end

function ns.Fire(event, ...)
    local list = listeners[event]
    if not list then return end
    for _, fn in ipairs(list) do
        local ok, err = pcall(fn, ...)
        if not ok and ns.Debug then ns.Debug("listener error for " .. event .. ": " .. tostring(err)) end
    end
end

function ns.Print(msg)
    print("|cff8788eeOzzy's Addon|r: " .. tostring(msg))
end

function ns.Debug(msg)
    if ns.db and ns.db.global and ns.db.global.debug then
        print("|cff888888[Ozzy debug]|r " .. tostring(msg))
    end
end

-- Forever's addon restrictions can hand back "secret" values in combat.
-- Anything secret is treated as unknown (nil), never compared.
function ns.IsSecret(v)
    return v ~= nil and issecretvalue ~= nil and issecretvalue(v) or false
end

function ns.Readable(v)
    if v == nil then return nil end
    if ns.IsSecret(v) then return nil end
    return v
end

-- pcall a function; nil on error.
function ns.Safe(fn, ...)
    if not fn then return nil end
    local ok, a, b, c, d, e = pcall(fn, ...)
    if ok then return a, b, c, d, e end
    return nil
end
