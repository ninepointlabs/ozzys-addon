-- Consumables bar (feature "consumables"): Healthstone first, then food, drink,
-- bandage, healing and mana potion.
--
-- Each cell shows the best item you carry for that job and uses exactly that
-- stack ("/use bag slot"). Out of combat the cells re-aim; in combat only
-- counts change (Blizzard rule).
local _, ns = ...
local UI = ns.UI
local Cons = ns.Consumables

local CB = {}
ns.ConsumablesBar = CB

CB.bar = UI.SecureBar.New({
    name = "OzzysConsumablesBar",
    cfg = function() return ns.db.char.consumables end,
    defaultPoint = { "BOTTOM", 0, 232 },
    afterClick = function() pcall(CB.Refresh) end,
})
local pending = false

-- Pure: the cells the bar should show now (tests read it).
function CB.Specs()
    local out = {}
    if not ns.Features.On("consumables") or not ns.isWarlock then return out end
    local show = ns.db.char.consumables.show
    local scan = Cons.Scan()
    for _, kind in ipairs(Cons.BAR) do
        local k = scan[kind]
        if show[kind] and k.best then
            local b = k.best
            table.insert(out, { key = kind, icon = b.icon or Cons.ICON[kind], count = k.count,
                tipTitle = Cons.LABEL[kind], tipLines = { "Uses: " .. (b.name or "?") .. ((b.amount or 0) > 0 and (" (" .. b.amount .. ")") or ""),
                    ("%d in your bags"):format(k.count) },
                macros = { [""] = Cons.UseMacro(b) } })
        end
    end
    return out
end

function CB.Refresh()
    if not ns.db then return end
    if InCombatLockdown() then
        pending = true
        CB.Counts()
        return
    end
    pending = false
    if not ns.Features.On("consumables") then
        if CB.bar.holder then CB.bar:Clear() end
        return
    end
    CB.bar:Apply(CB.Specs())
end

-- In combat: counts only (bag scan, no attribute changes).
function CB.Counts()
    if not ns.Features.On("consumables") or not CB.bar.holder then return end
    local scan = Cons.Scan()
    CB.bar:Counts(function(key)
        if scan[key] then return scan[key].count end
        return nil
    end)
end

function CB.AfterCombat()
    if pending then CB.Refresh() end
end

function CB.Shown() return CB.bar:Shown() end
