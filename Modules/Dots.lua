-- DoTs on your current target (feature "dots").
--
-- Forever hides other units' auras from addons in combat (secret values), and
-- there is no combat log. So, per DoT you know:
--   * readable: time left from the aura (or "not on" when it's missing);
--   * hidden: the word "hidden", plus how long ago you cast it on this target
--     when that's known from your own cast event and the target's GUID is
--     readable. That is a fact about your cast, not a guess at time left
--     (it may have been resisted or dispelled).
local _, ns = ...
local Spells = ns.Spells

local Dots = {}
ns.Dots = Dots

Dots.casts = {} -- spell name -> { time, guid }

local function targetGUID()
    return ns.Readable(ns.Safe(UnitGUID, "target"))
end

-- Your own cast (UNIT_SPELLCAST_SUCCEEDED, player).
function Dots.OnOwnCast(spellID)
    spellID = ns.Readable(spellID)
    if not spellID then return nil end
    local name = C_Spell and C_Spell.GetSpellName and ns.Readable(ns.Safe(C_Spell.GetSpellName, spellID))
    if not name then return nil end
    for _, d in ipairs(ns.Data.Dots) do
        if d.name == name then
            Dots.casts[name] = { time = GetTime(), guid = targetGUID() }
            return name
        end
    end
    return nil
end

function Dots.Tracked()
    local out = {}
    for _, d in ipairs(ns.Data.Dots) do
        if Spells.Known(d.name) then table.insert(out, d) end
    end
    return out
end

-- Should the tracker show? A living enemy target and at least one DoT known.
function Dots.Active()
    if not UnitExists("target") then return false end
    local dead = ns.Readable(ns.Safe(UnitIsDead, "target"))
    if dead then return false end
    local can = ns.Readable(ns.Safe(UnitCanAttack, "player", "target"))
    if can == false then return false end
    return #Dots.Tracked() > 0
end

-- One row per DoT: { name, state = "on"|"off"|"hidden", left, ago }
function Dots.Rows()
    local rows = {}
    local guid = targetGUID()
    for _, d in ipairs(Dots.Tracked()) do
        local row = { name = d.name, icon = Spells.Icon(d.name) }
        local ok, data = pcall(C_UnitAuras.GetAuraDataBySpellName, "target", d.name, "HARMFUL|PLAYER")
        if not ok or ns.IsSecret(data) or (type(data) == "table" and ns.IsSecret(data.expirationTime)) then
            row.state = "hidden"
        elseif type(data) == "table" then
            row.state = "on"
            local exp = ns.Readable(data.expirationTime)
            if exp and exp > 0 then row.left = math.max(0, exp - GetTime()) end
        else
            row.state = "off"
        end
        local c = Dots.casts[d.name]
        if row.state == "hidden" and c and guid and c.guid == guid then row.ago = GetTime() - c.time end
        table.insert(rows, row)
    end
    return rows
end

function Dots.RowText(r)
    if r.state == "on" then
        return r.left and ("%s  %ds"):format(r.name, math.ceil(r.left)) or (r.name .. "  on")
    elseif r.state == "off" then
        return r.name .. "  not on"
    end
    return r.name .. "  hidden" .. (r.ago and ("  (cast %ds ago)"):format(math.floor(r.ago)) or "")
end

function Dots.Reset() Dots.casts = {} end
