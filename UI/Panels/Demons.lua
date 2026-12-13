-- Demon screen (feature "demons"): your demon now, the demons you have, and the
-- quest for the next one.
local _, ns = ...
local UI = ns.UI

UI.RegisterPanel({
    key = "demons", label = "Demons",
    enabled = function() return ns.Features.On("demons") end,
    badge = function()
        local d = ns.Demon.State()
        return (d.has and d.dead) and 1 or 0
    end,
    render = function(L, c)
        L:Title("Demons", "Your demon now, the ones you have, and where to get the next.")
        local d = ns.Demon.State()
        L:Label("Out now")
        if not d.has then
            local pick = ns.Demon.Pick()
            L:Row({ icon = ns.Demon.ICON, chip = { text = "None", kind = pick and "warn" or "neutral" }, title = "No demon out",
                sub = pick and ("Summon your " .. pick.name .. ": " .. pick.role) or "You learn Summon Imp from your trainer at the start." })
        else
            local rec = d.demon
            L:Row({ icon = rec and ns.Spells.Icon(rec.summon) or ns.Demon.ICON, chip = d.dead and { text = "Dead", kind = "bad" } or { text = "Out", kind = "good" },
                title = (rec and rec.name or "Your demon") .. (d.name and d.name ~= (rec and rec.name) and (" (" .. d.name .. ")") or ""),
                sub = rec and rec.role or "The game doesn't say which demon this is right now." })
            if d.healthPct then L:Progress("Health", d.health, d.healthMax, d.healthPct .. "%") else L:Text(UI.Hex(UI.C.dim) .. "Health: hidden right now|r", { size = 12 }) end
            if d.manaPct then L:Progress("Mana", d.mana, d.manaMax, d.manaPct .. "%") else L:Text(UI.Hex(UI.C.dim) .. "Mana: hidden right now|r", { size = 12 }) end
            if rec and rec.tips then
                for _, t in ipairs(rec.tips) do L:Text("·  " .. t, { size = 12 }) end
            end
        end

        L:Label("Your demons")
        local nxt = ns.Demon.Next(c.level)
        for _, rec in ipairs(ns.Data.Demons) do
            local known = rec.summon and ns.Spells.Known(rec.summon)
            local q = ns.Demon.QuestFor(rec, c.factionFile, c.raceFile)
            local chip
            if known then chip = { text = "Yours", kind = "good" }
            elseif nxt and nxt.demon == rec then chip = { text = nxt.ready and "Quest open" or ("Level " .. ((q and q.level) or rec.level)), kind = nxt.ready and "warn" or "info" }
            else chip = { text = "Level " .. ((q and q.level) or rec.level), kind = "neutral" } end
            local how = q and ("Quest: " .. q.name .. " (" .. q.where .. ")") or rec.how or ""
            L:Row({ icon = rec.summon and ns.Spells.Icon(rec.summon) or ns.Demon.ICON, chip = chip, title = rec.name,
                sub = rec.role .. (known and "" or ("  " .. how)) })
            if q and q.unconfirmed then L:Note(rec.name .. " quest: " .. (q.note or "from one guide only, not confirmed in game.")) end
        end
        if nxt and nxt.quest then
            L:Label("Next demon quest")
            local q = nxt.quest
            L:Row({ icon = ns.Demon.ICON, chip = { text = nxt.ready and "Ready" or ("Level " .. q.level), kind = nxt.ready and "warn" or "neutral" },
                title = q.name, sub = ("%s, %s. %s"):format(q.giver or "Your Warlock trainer", q.where, q.text or ""),
                button = { label = "Mark done", onClick = function() ns.db.char.quests.done[q.key] = true ns.Fire("SETTINGS_CHANGED") UI.Refresh() end } })
        end
        L:Note("Health and mana come from the game. WoW Forever can hide them from addons; then the screen says \"hidden\" instead of guessing.")
        L:Note("Which demon is out comes from the game when it tells, otherwise from the last demon you summoned yourself.")
        for _, k in ipairs(ns.Data.DemonGuideSrc or {}) do
            if ns.Data.Sources[k] then L:Source({ source_url = ns.Data.Sources[k], checked = ns.Data.CHECKED }) end
        end
    end,
})
