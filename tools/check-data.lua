-- Data check for Ozzy's Addon. Run from the repo root:  lua5.1 tools/check-data.lua
-- Validates Data/Warlock.lua (shape, ids, levels, sources, cross references) and
-- scans every addon file in the TOC plus the TOC itself for em or en dashes and
-- emoji (player-facing text stays plain). Exits 1 on any problem.
local problems = {}
local function bad(msg) table.insert(problems, msg) end

local ns = {}
local chunk = assert(loadfile("Data/Warlock.lua"))
chunk("OzzysAddon", ns)
local D = ns.Data

local function isId(v) return type(v) == "number" and v > 0 and v == math.floor(v) end
local function isLevel(v) return type(v) == "number" and v >= 1 and v <= 60 end
local function checkSrc(where, src)
    if type(src) ~= "table" or #src == 0 then bad(where .. ": no sources") return end
    for _, k in ipairs(src) do
        if not D.Sources[k] then bad(where .. ": unknown source " .. tostring(k)) end
    end
end

-- Sources
for k, url in pairs(D.Sources) do
    if not tostring(k):match("^S%d+$") then bad("source key " .. tostring(k)) end
    if type(url) ~= "string" or not url:match("^https://") then bad("source " .. k .. " is not an https URL") end
end
if type(D.CHECKED) ~= "string" or not D.CHECKED:match("^%d%d%d%d%-%d%d%-%d%d$") then bad("CHECKED date") end
if not isId(D.SOUL_SHARD) then bad("SOUL_SHARD id") end
if type(D.SOULSTONE_AURA) ~= "string" then bad("SOULSTONE_AURA") end

-- Spells
local KINDS = { nuke = true, dot = true, drain = true, curse = true, demon = true, stone = true, armor = true, utility = true, mount = true }
-- Not on Forever's Warlock (research/NOTES.md): renamed to Banes or removed.
local FORBIDDEN = { ["Curse of Agony"] = true, ["Curse of Doom"] = true, ["Curse of Shadow"] = true, ["Enslave Demon"] = true, ["Summon Felguard"] = true }
local names, ids = {}, {}
for i, s in ipairs(D.Spells) do
    local where = "Spells[" .. i .. "] " .. tostring(s.name)
    if type(s.name) ~= "string" or s.name == "" then bad(where .. ": name") end
    if names[s.name] then bad(where .. ": duplicate name") end
    names[s.name] = true
    if FORBIDDEN[s.name] then bad(where .. ": not on Forever's Warlock (research/NOTES.md)") end
    if not isLevel(s.level) then bad(where .. ": level") end
    if type(s.ids) ~= "table" or #s.ids == 0 then bad(where .. ": ids") end
    for _, id in ipairs(s.ids or {}) do
        if not isId(id) then bad(where .. ": bad id " .. tostring(id)) end
        if ids[id] then bad(where .. ": id " .. id .. " also used by " .. ids[id]) end
        ids[id] = s.name
    end
    if not KINDS[s.kind] then bad(where .. ": kind " .. tostring(s.kind)) end
    if type(s.text) ~= "string" or #s.text < 10 then bad(where .. ": text") end
    checkSrc(where, s.src)
    if i > 1 and s.level < D.Spells[i - 1].level then bad(where .. ": not in level order") end
    if D.SpellByName[s.name] ~= s then bad(where .. ": SpellByName") end
end
for _, a in ipairs(D.Armor) do
    if not (D.SpellByName[a] and D.SpellByName[a].kind == "armor") then bad("Armor: " .. a .. " is not an armor spell") end
end
for _, d in ipairs(D.Dots) do if type(d.name) ~= "string" then bad("Dots: name") end end
checkSrc("Spells", D.SpellsSrc)

-- Stones
local stoneItems = {}
for _, kind in ipairs({ "healthstone", "soulstone", "spellstone", "firestone" }) do
    local s = D.Stones[kind]
    local where = "Stones." .. kind
    if not s then bad(where .. ": missing") else
        if type(s.label) ~= "string" or type(s.icon) ~= "string" then bad(where .. ": label/icon") end
        if s.use ~= "self" and s.use ~= "friend" and s.use ~= "weapon" then bad(where .. ": use") end
        if type(s.text) ~= "string" or #s.text < 20 then bad(where .. ": text") end
        local prev = 0
        for i, r in ipairs(s.create or {}) do
            if not isId(r.id) or not isLevel(r.level) or type(r.name) ~= "string" then bad(where .. ".create[" .. i .. "]") end
            if r.level <= prev then bad(where .. ".create: levels must rise") end
            prev = r.level
            if i == 1 and not (D.SpellByName[r.name] and D.SpellByName[r.name].ids[1] == r.id and D.SpellByName[r.name].level == r.level) then
                bad(where .. ": rank 1 disagrees with Spells")
            end
        end
        if #(s.create or {}) == 0 then bad(where .. ": no ranks") end
        local maxRank = #(s.create or {})
        for id, rank in pairs(s.items or {}) do
            if not isId(id) then bad(where .. ": item id " .. tostring(id)) end
            if type(rank) ~= "number" or rank < 1 or rank > maxRank then bad(where .. ": item " .. id .. " rank") end
            if stoneItems[id] then bad(where .. ": item " .. id .. " also in " .. stoneItems[id]) end
            stoneItems[id] = kind
        end
        checkSrc(where, s.src)
    end
end
for spec, list in pairs(D.WeaponStonePick) do
    for _, k in ipairs(list) do if not (D.Stones[k] and D.Stones[k].use == "weapon") then bad("WeaponStonePick." .. spec .. ": " .. k) end end
end

-- Shard bags
for id, b in pairs(D.ShardBags) do
    local where = "ShardBags[" .. tostring(id) .. "]"
    if not isId(id) then bad(where .. ": id") end
    if type(b.slots) ~= "number" or b.slots < 10 or b.slots > 36 then bad(where .. ": slots") end
    if type(b.name) ~= "string" or type(b.how) ~= "string" then bad(where .. ": name/how") end
end

-- Demons and quests
local questKeys, groups = {}, {}
for _, d in ipairs(D.Demons) do
    local where = "Demons." .. tostring(d.key)
    if D.DemonByKey[d.key] ~= d then bad(where .. ": DemonByKey") end
    if not isLevel(d.level) then bad(where .. ": level") end
    if type(d.role) ~= "string" or type(d.when) ~= "string" then bad(where .. ": role/when") end
    local spell = D.SpellByName[d.summon]
    if not spell or spell.kind ~= "demon" then bad(where .. ": summon " .. tostring(d.summon) .. " is not a demon spell") end
    if d.group then groups[d.group] = true end
    for _, q in ipairs(d.quests or {}) do
        local qw = where .. "." .. tostring(q.key)
        if type(q.key) ~= "string" or questKeys[q.key] then bad(qw .. ": key missing or reused") end
        questKeys[q.key] = true
        if q.faction ~= "Horde" and q.faction ~= "Alliance" then bad(qw .. ": faction") end
        if not isLevel(q.level) then bad(qw .. ": level") end
        if type(q.name) ~= "string" or type(q.where) ~= "string" then bad(qw .. ": name/where") end
        for _, id in ipairs(q.ids or {}) do if not isId(id) then bad(qw .. ": quest id") end end
        if (not q.ids or #q.ids == 0) and not q.unconfirmed then bad(qw .. ": a quest without an id must be marked unconfirmed") end
        if q.unconfirmed and type(q.note) ~= "string" then bad(qw .. ": unconfirmed needs a note") end
        checkSrc(qw, q.src)
    end
end
for spec, list in pairs(D.DemonPick) do
    if not D.SpecByKey[spec] then bad("DemonPick: unknown spec " .. spec) end
    for _, k in ipairs(list) do
        if not D.DemonByKey[k] and not groups[k] then bad("DemonPick." .. spec .. ": " .. k) end
    end
end
checkSrc("DemonGuide", D.DemonGuideSrc)
checkSrc("ShardGuide", D.ShardGuideSrc)

-- Consumables
local seen = {}
for kind, list in pairs(D.Consumables) do
    for id, lvl in pairs(list) do
        if not isId(id) then bad("Consumables." .. kind .. ": id " .. tostring(id)) end
        if seen[id] then bad("Consumables: " .. id .. " in both " .. seen[id] .. " and " .. kind) end
        if stoneItems[id] then bad("Consumables: " .. id .. " is a stone") end
        seen[id] = kind
        if type(lvl) ~= "number" or lvl < 1 or lvl > 300 then bad("Consumables." .. kind .. ": level " .. tostring(lvl)) end
        if D.ConsumableSkip[id] then bad("Consumables: " .. id .. " is also in ConsumableSkip") end
    end
end
for _, k in ipairs({ "food", "drink", "bandage", "health", "mana" }) do
    if not D.Consumables[k] then bad("Consumables: no " .. k) end
end
checkSrc("Consumables", D.ConsumablesSrc)

-- Guides
if #D.Specs ~= 3 then bad("Specs: three expected") end
for _, s in ipairs(D.Specs) do
    if D.SpecByKey[s.key] ~= s then bad("Specs." .. s.key .. ": SpecByKey") end
    for _, b in ipairs(s.buttons) do
        if not D.SpellByName[b] then bad("Specs." .. s.key .. ": button " .. b .. " is not a trainer spell") end
    end
    if #s.how < 2 then bad("Specs." .. s.key .. ": how") end
    if type(s.demon) ~= "string" then bad("Specs." .. s.key .. ": demon") end
    checkSrc("Specs." .. s.key, s.src)
    if not D.DemonPick[s.key] or not D.WeaponStonePick[s.key] then bad("Specs." .. s.key .. ": no DemonPick or WeaponStonePick") end
end
checkSrc("Weapons", D.WeaponsSrc)
for _, q in ipairs(D.ClassQuests) do checkSrc("ClassQuests." .. q.name, q.src) end
if not (D.WhatsNew[1] and D.WhatsNew[1].version) then bad("WhatsNew: empty") end

-- Plain text: no em/en dashes or emoji anywhere in the shipped addon.
local function scan(path)
    local f = io.open(path, "rb")
    if not f then bad("missing file " .. path) return end
    local src = f:read("*a")
    f:close()
    local n = 0
    for line in (src .. "\n"):gmatch("(.-)\n") do
        n = n + 1
        if line:find("\226\128\148", 1, true) then bad(path .. ":" .. n .. ": em dash") end
        if line:find("\226\128\147", 1, true) then bad(path .. ":" .. n .. ": en dash") end
        if line:find("[\240-\244]") then bad(path .. ":" .. n .. ": emoji or 4-byte character") end
    end
end
for _, toc in ipairs({ "OzzysAddon.toc", "OzzysAddon_Forever.toc" }) do
    scan(toc)
    for line in io.lines(toc) do
        if not line:match("^##") and line:match("%S") then scan((line:gsub("\\", "/"):gsub("%s+$", ""))) end
    end
end
scan("README.md")

local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
local nq = 0
for _, d in ipairs(D.Demons) do nq = nq + #(d.quests or {}) end
local counts = ("%d spells, %d demons, %d demon quests, %d stone items, %d shard bags, %d specs"):format(
    #D.Spells, #D.Demons, nq, count(stoneItems), count(D.ShardBags), #D.Specs)
if #problems > 0 then
    for _, p in ipairs(problems) do io.stderr:write("DATA " .. p .. "\n") end
    io.write(("check-data: %d problem(s) (%s)\n"):format(#problems, counts))
    os.exit(1)
end
io.write(("check-data: OK (%s)\n"):format(counts))
