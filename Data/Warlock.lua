-- Warlock data for Ozzy's Addon v0.1.0, hand-written from research/NOTES.md.
-- Every row names its sources (keys of Data.Sources, the same numbers as
-- research/sources.md). `unconfirmed = true` marks a single-source claim.
-- tools/check-data.lua validates this file (ids, levels, sources, plain text).
--
-- Spell, item and quest ids were read from Wowhead's Forever tooltip data
-- (dataEnv=16) on 2026-12-12 [S6, S7, S8]. Spells are still also matched by
-- name at runtime. Amounts (health, mana) are never stored: Forever changed
-- them, and the addon reads tooltips or the game instead.
local _, ns = ...

local D = {}
ns.Data = D

D.CHECKED = "2026-12-12"

D.Sources = {
    S1 = "https://worldofwarcraft.blizzard.com/en-us/news/24315281/",
    S2 = "https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes/2360696",
    S4 = "https://news.blizzard.com/en-us/article/24310968/world-of-warcraft-forever-class-deep-dives-rogue-and-warlock",
    S5 = "https://news.blizzard.com/en-us/article/24304075/create-the-hero-you-want-to-be-in-world-of-warcraft-forever",
    S6 = "https://nether.wowhead.com/tooltip/spell/686?dataEnv=16",
    S7 = "https://nether.wowhead.com/tooltip/item/6265?dataEnv=16",
    S8 = "https://nether.wowhead.com/tooltip/quest/1471?dataEnv=16",
    S11 = "https://endgametools.com/en/wow-forever/spells/warlock",
    S12 = "https://static.icy-veins.com/r2/icydb/wowf/talents/71346-414c5d92/warlock.json",
    S13 = "https://www.icy-veins.com/wow-forever/warlock-class-quests",
    S14 = "https://www.icy-veins.com/wow-forever/affliction-warlock-leveling",
    S15 = "https://conquestcapped.com/guides/wow-forever/wow-forever-warlock-quests/",
    S16 = "https://www.warcrafttavern.com/forever/guides/warlock/",
    S17 = "https://www.warcrafttavern.com/forever/guides/warlock-leveling/",
    S18 = "https://www.method.gg/wow-forever/wow-forever-warlock-leveling-guide-and-talents",
    S19 = "https://www.warcrafttavern.com/forever/guides/affliction-warlock/",
}

D.SOUL_SHARD = 6265                       -- [S7]
D.SOULSTONE_AURA = "Soulstone Resurrection" -- spell 20707, the buff a Soulstone puts on someone [S6]
D.Armor = { "Demon Armor", "Demon Skin" }  -- best first [S6]

----------------------------------------------------------------------------
-- Spells: level = rank 1 "Requires level" [S6]; ids = rank 1.
-- quest = true: learned from a class quest, not bought at the trainer.
-- kind: nuke, dot, drain, curse, demon, stone, armor, utility, mount
----------------------------------------------------------------------------
D.Spells = {
    { name = "Shadow Bolt", level = 1, ids = { 686 }, kind = "nuke", text = "Your main nuke while leveling: Shadow damage, a short cast.", src = { "S6" } },
    { name = "Immolate", level = 1, ids = { 348 }, kind = "dot", text = "Fire damage now and more over 15 seconds.", src = { "S6" } },
    { name = "Demon Skin", level = 1, ids = { 687 }, kind = "armor", text = "More armor and health regen for 30 minutes. Keep it on.", src = { "S6" } },
    { name = "Summon Imp", level = 1, ids = { 688 }, kind = "demon", quest = true, text = "Your first demon: ranged Fire damage. From your starting-zone class quest.", src = { "S6", "S8", "S15" } },
    { name = "Corruption", level = 4, ids = { 172 }, kind = "dot", text = "Shadow damage over 12 seconds. Put it on every mob.", src = { "S6" } },
    { name = "Curse of Weakness", level = 4, ids = { 702 }, kind = "curse", text = "The target deals less melee damage.", src = { "S6" } },
    { name = "Life Tap", level = 6, ids = { 1454 }, kind = "utility", text = "Turns health into mana. Scales with Spirit on Forever.", src = { "S6", "S4" } },
    { name = "Bane of Agony", level = 8, ids = { 980 }, kind = "dot", text = "Shadow damage that grows over 24 seconds. On Forever, Curse of Agony is a Bane: one Bane and one Curse of yours per target.", src = { "S6", "S4" } },
    { name = "Fear", level = 8, ids = { 5782 }, kind = "utility", text = "The target runs in fear. Damage can break it.", src = { "S6" } },
    { name = "Create Healthstone", level = 10, ids = { 6201 }, kind = "stone", text = "Makes a Healthstone: an instant heal. Uses a Soul Shard.", src = { "S6" } },
    { name = "Drain Soul", level = 10, ids = { 1120 }, kind = "drain", text = "Channel on a dying mob for a Soul Shard. On Forever every tick has a rising chance to give one.", src = { "S6", "S4" } },
    { name = "Summon Voidwalker", level = 10, ids = { 697 }, kind = "demon", quest = true, text = "Your tank demon. From a level 10 class quest. Uses a Soul Shard.", src = { "S6", "S8", "S15" } },
    { name = "Health Funnel", level = 12, ids = { 755 }, kind = "utility", text = "Channels your health into your demon.", src = { "S6" } },
    { name = "Drain Life", level = 14, ids = { 689 }, kind = "drain", text = "Takes health from the target and gives it to you.", src = { "S6" } },
    { name = "Curse of Recklessness", level = 14, ids = { 704 }, kind = "curse", text = "Ends Fear early, so never use it on a mob you mean to Fear.", src = { "S6", "S17" } },
    { name = "Unending Breath", level = 16, ids = { 5697 }, kind = "utility", text = "Breathe underwater.", src = { "S6" } },
    { name = "Create Soulstone", level = 18, ids = { 693 }, kind = "stone", text = "Makes a Soulstone: put it on someone so they can come back after dying. Uses a Soul Shard.", src = { "S6" } },
    { name = "Searing Pain", level = 18, ids = { 5676 }, kind = "nuke", text = "A fast Fire nuke with high threat.", src = { "S6" } },
    { name = "Curse of the Elements", level = 20, ids = { 440892 }, kind = "curse", text = "The target takes more damage from all magic. For groups.", src = { "S6", "S4" } },
    { name = "Demon Armor", level = 20, ids = { 706 }, kind = "armor", text = "Replaces Demon Skin: more armor, health regen and Shadow resistance.", src = { "S6" } },
    { name = "Rain of Fire", level = 20, ids = { 5740 }, kind = "nuke", text = "Fire damage over an area, channeled.", src = { "S6" } },
    { name = "Ritual of Summoning", level = 20, ids = { 698 }, kind = "utility", text = "Summons a group member to you with two helpers. Uses a Soul Shard.", src = { "S6", "S16" } },
    { name = "Summon Succubus", level = 20, ids = { 712 }, kind = "demon", quest = true, text = "The Succubus: the best damage demon. From a level 20 class quest. Uses a Soul Shard.", src = { "S6", "S8", "S15" } },
    { name = "Summon Incubus", level = 20, ids = { 713 }, kind = "demon", quest = true, text = "The Incubus: the same job as the Succubus. You choose one of the two quests. Uses a Soul Shard.", src = { "S6", "S8", "S15" } },
    { name = "Eye of Kilrogg", level = 22, ids = { 126 }, kind = "utility", text = "A demon eye you fly around to scout.", src = { "S6" } },
    { name = "Drain Mana", level = 24, ids = { 5138 }, kind = "drain", text = "Takes mana from the target and gives it to you.", src = { "S6" } },
    { name = "Sense Demons", level = 24, ids = { 5500 }, kind = "utility", text = "Shows demons on your minimap.", src = { "S6" } },
    { name = "Curse of Tongues", level = 26, ids = { 1714 }, kind = "curse", text = "Casters cast more slowly.", src = { "S6" } },
    { name = "Detect Invisibility", level = 26, ids = { 132 }, kind = "utility", text = "A friend can see invisible things.", src = { "S6" } },
    { name = "Banish", level = 28, ids = { 710 }, kind = "utility", text = "Holds a demon or elemental out of the fight.", src = { "S6" } },
    { name = "Create Firestone", level = 28, ids = { 6366 }, kind = "stone", text = "Makes a Firestone: a weapon imbue for Fire spells. Uses a Soul Shard.", src = { "S6", "S7" } },
    { name = "Hellfire", level = 30, ids = { 1949 }, kind = "nuke", text = "Burns everything near you, and you too.", src = { "S6" } },
    { name = "Subjugate Demon", level = 30, ids = { 1098 }, kind = "utility", text = "Takes control of a demon for a while. Uses a Soul Shard.", src = { "S6" } },
    { name = "Summon Felhunter", level = 30, ids = { 691 }, kind = "demon", quest = true, text = "The Felhunter: interrupts and dispels. From a level 30 class quest. Uses a Soul Shard.", src = { "S6", "S8", "S15" } },
    { name = "Shadow Ward", level = 32, ids = { 6229 }, kind = "utility", text = "Absorbs Shadow damage.", src = { "S6" } },
    { name = "Create Spellstone", level = 36, ids = { 2362 }, kind = "stone", text = "Makes a Spellstone: a weapon imbue for Shadow spells. Uses a Soul Shard.", src = { "S6", "S7" } },
    { name = "Howl of Terror", level = 40, ids = { 5484 }, kind = "utility", text = "Fears enemies near you.", src = { "S6" } },
    { name = "Summon Felsteed", level = 40, ids = { 5784 }, kind = "mount", quest = true, text = "Your first mount, with Apprentice Riding since the 9 Nov hotfix. From a short class quest.", src = { "S6", "S8", "S1" } },
    { name = "Death Coil", level = 42, ids = { 6789 }, kind = "utility", text = "The target flees and you heal.", src = { "S6" } },
    { name = "Soul Fire", level = 48, ids = { 6353 }, kind = "nuke", text = "A slow, big Fire nuke. Uses a Soul Shard.", src = { "S6" } },
    { name = "Inferno", level = 50, ids = { 1122 }, kind = "demon", text = "Calls an Infernal for a while. Needs an Infernal Stone. Quest or trainer: sources disagree.", src = { "S6", "S15", "S17" } },
    { name = "Bane of Doom", level = 60, ids = { 603 }, kind = "dot", text = "A big hit after one minute. For targets that live a long time.", src = { "S6" } },
    { name = "Ritual of Doom", level = 60, ids = { 18540 }, kind = "demon", text = "A group ritual that calls a Doomguard. Quest or trainer: sources disagree.", src = { "S6", "S15", "S17" } },
    { name = "Summon Dreadsteed", level = 60, ids = { 23161 }, kind = "mount", quest = true, text = "Your epic mount, with Journeyman Riding since the 25 Nov hotfix. A long group quest chain.", src = { "S6", "S8", "S1" } },
}
D.SpellByName = {}
for _, s in ipairs(D.Spells) do D.SpellByName[s.name] = s end
D.SpellsSrc = { "S6", "S11" }

-- DoTs the tracker shows (talent DoTs included; only the ones you know show) [S6, S12].
D.Dots = {
    { name = "Corruption" }, { name = "Bane of Agony" }, { name = "Immolate" }, { name = "Siphon Life" }, { name = "Bane of Doom" },
}

----------------------------------------------------------------------------
-- Stones. create = every rank of the Create spell (id, level) [S6].
-- items = stone item id -> rank [S7] (Forever keeps two ids per Healthstone rank).
-- use: "self" (instant), "friend" (on a target), "weapon" (imbues your weapon).
----------------------------------------------------------------------------
D.Stones = {
    healthstone = {
        label = "Healthstone", icon = "Interface\\Icons\\INV_Stone_04", use = "self", shards = 1,
        text = "An instant heal with its own 2 minute cooldown, separate from potions. Learned at 10, new ranks at 22, 34, 46 and 58. Every rank heals 25% more since the 8 Dec hotfix.",
        create = { { name = "Create Healthstone", id = 6201, level = 10 }, { name = "Create Healthstone", id = 6202, level = 22 },
            { name = "Create Healthstone", id = 5699, level = 34 }, { name = "Create Healthstone", id = 11729, level = 46 },
            { name = "Create Healthstone", id = 11730, level = 58 } },
        items = { [5512] = 1, [19004] = 1, [19005] = 1, [5511] = 2, [19006] = 2, [19007] = 2, [5509] = 3, [19008] = 3, [19009] = 3,
            [5510] = 4, [19010] = 4, [19011] = 4, [9421] = 5, [19012] = 5, [19013] = 5 },
        src = { "S6", "S7", "S1", "S16" },
    },
    soulstone = {
        label = "Soulstone", icon = "Interface\\Icons\\Spell_Shadow_SoulGem", use = "friend", shards = 1,
        text = "Put it on yourself or a group member: if they die, they can come back where they fell. 30 minute cooldown. Learned at 18, new ranks at 30, 40, 50 and 60.",
        create = { { name = "Create Soulstone", id = 693, level = 18 }, { name = "Create Soulstone", id = 20752, level = 30 },
            { name = "Create Soulstone", id = 20755, level = 40 }, { name = "Create Soulstone", id = 20756, level = 50 },
            { name = "Create Soulstone", id = 20757, level = 60 } },
        items = { [5232] = 1, [16892] = 2, [16893] = 3, [16895] = 4, [16896] = 5 },
        src = { "S6", "S7" },
    },
    spellstone = {
        label = "Spellstone", icon = "Interface\\Icons\\INV_Misc_Gem_Sapphire_01", use = "weapon", shards = 1,
        text = "On Forever a weapon imbue: more Shadow damage and a little spell haste. It stacks with oils. For Shadow builds. Learned at 36, new ranks at 48 and 60.",
        create = { { name = "Create Spellstone", id = 2362, level = 36 }, { name = "Create Spellstone", id = 17727, level = 48 },
            { name = "Create Spellstone", id = 17728, level = 60 } },
        items = { [5522] = 1, [13602] = 2, [13603] = 3 },
        src = { "S6", "S7", "S4" },
    },
    firestone = {
        label = "Firestone", icon = "Interface\\Icons\\INV_Ammo_FireTar", use = "weapon", shards = 1,
        text = "On Forever a weapon imbue: more Fire damage and spell crit. It stacks with oils. For Fire builds. Learned at 28, new ranks at 36, 46 and 56.",
        create = { { name = "Create Firestone", id = 6366, level = 28 }, { name = "Create Firestone", id = 17951, level = 36 },
            { name = "Create Firestone", id = 17952, level = 46 }, { name = "Create Firestone", id = 17953, level = 56 } },
        items = { [1254] = 1, [13699] = 2, [13700] = 3, [13701] = 4 },
        src = { "S6", "S7", "S4" },
    },
}

-- Your spec's weapon stone, first choice first.
D.WeaponStonePick = {
    affliction = { "spellstone", "firestone" },
    demonology = { "firestone", "spellstone" },
    destruction = { "firestone", "spellstone" },
}

-- Soul bags on Forever [S7]. Slot counts are Forever's (some differ from Classic).
D.ShardBags = {
    [22243] = { name = "Small Soul Pouch", slots = 14, how = "Succubus or Incubus quest reward (level 20)." },
    [22244] = { name = "Box of Souls", slots = 16, how = "Felhunter quest reward (level 30)." },
    [21340] = { name = "Soul Pouch", slots = 24, how = "Tailoring, or the Auction House." },
    [21342] = { name = "Core Felcloth Bag", slots = 28, how = "Tailoring (Molten Core materials)." },
    [21341] = { name = "Felcloth Bag", slots = 32, how = "Tailoring." },
}

----------------------------------------------------------------------------
-- Demons and their class quests [S8 ids, S15 chains, S13].
-- quests: per faction (and races when only some may take it). ids = the
-- quest that teaches the demon (The Binding), read as "done" from the game.
----------------------------------------------------------------------------
D.Demons = {
    { key = "imp", name = "Imp", summon = "Summon Imp", level = 1,
        role = "Ranged Fire damage, and Blood Pact gives your group Stamina.",
        when = "Your demon from level 1 to 9, and the Fire Demonology demon later.",
        tips = { "It stays back and casts, so it rarely pulls extra mobs.", "Turn off its Fire Shield and Phase Shift if they get in the way." },
        quests = {
            { key = "imp_undead", faction = "Horde", races = { "Scourge" }, level = 1, name = "Tainted Scroll, then Piercing the Veil", giver = "Venya Marthand", where = "Deathknell, Tirisfal Glades", text = "Bring 3 Rattlecage Skulls.", ids = { 1470 }, src = { "S8", "S15" } },
            { key = "imp_orc", faction = "Horde", level = 1, name = "Tainted Parchment, then Vile Familiars", giver = "Ruzan", where = "Valley of Trials, Durotar", text = "Bring 6 Vile Familiar Heads. Trolls get the new Tainted Tablet letter.", ids = { 1485 }, src = { "S8", "S15" } },
            { key = "imp_human", faction = "Alliance", races = { "Human" }, level = 1, name = "Tainted Letter, then The Stolen Tome", giver = "Drusilla La Salle", where = "Northshire, Elwynn Forest", text = "Take the Powers of the Void from a Defias tent.", ids = { 1598 }, src = { "S8", "S15" } },
            { key = "imp_gnome", faction = "Alliance", level = 1, name = "Tainted Memorandum, then Beginnings", giver = "Alamar Grimm", where = "Anvilmar, Dun Morogh", text = "Bring 3 Feather Charms.", ids = { 1599 }, src = { "S8", "S15" } },
        } },
    { key = "voidwalker", name = "Voidwalker", summon = "Summon Voidwalker", level = 10, shard = true,
        role = "Your tank: it holds the mobs while you cast.",
        when = "Level 10 to 19, and any time you want to play safe.",
        tips = { "Send it in first so the mob turns on it.", "Sacrifice it in an emergency for a shield." },
        quests = {
            { key = "vw_uc", faction = "Horde", races = { "Scourge", "Orc" }, level = 10, name = "Halgar's Summons, Creature of the Void, The Binding", giver = "Carendin Halgar", where = "Undercity (start: Ageron Kargal in Brill)", text = "Get Egalin's Grimoire from Perrine's chest in Tirisfal, then bind the Voidwalker at Carendin's circle. The easier Horde version.", ids = { 1471 }, src = { "S8", "S15" } },
            { key = "vw_org", faction = "Horde", level = 10, name = "Gan'rul's Summons, Creature of the Void, The Binding", giver = "Gan'rul Bloodeye", where = "Orgrimmar (start: Ophek in Razor Hill)", text = "Get the Tablet of Verga from Skull Rock, then bind the Voidwalker at Neeru Fireblade's circle.", ids = { 1504 }, src = { "S8", "S15" },
                unconfirmed = true, note = "Trolls take the Orgrimmar chain per Conquest Capped's reading of the Forever data; not confirmed in game." },
            { key = "vw_sw", faction = "Alliance", level = 10, name = "Gakin's Summons, Surena Caledon, The Binding", giver = "Gakin the Darkbinder", where = "Stormwind (start: Remen Marcot in Goldshire)", text = "Kill Surena Caledon for her choker, then bind the Voidwalker below Gakin's room.", ids = { 1689 }, src = { "S8", "S15" } },
        } },
    { key = "succubus", group = "sayaad", name = "Succubus", summon = "Summon Succubus", level = 20, shard = true,
        role = "The best damage demon. Seduction holds a humanoid.",
        when = "From 20, once you can handle the mobs yourself. The demon for drain tanking.",
        tips = { "Choose the Succubus or the Incubus quest: they do the same job.", "Its grimoires don't work for the Incubus." },
        quests = {
            { key = "succ_uc", faction = "Horde", races = { "Scourge", "Orc" }, level = 20, name = "Devourer of Souls, Hearts of the Pure, The Binding", giver = "Godrick Farsan", where = "Undercity", text = "Dalin's heart at the Greymane Wall in Silverpine, Corma's heart in the Wetlands. Reward: Small Soul Pouch.", ids = { 1474 }, src = { "S8", "S15" } },
            { key = "succ_org", faction = "Horde", level = 20, name = "Devourer of Souls, News of Dogran, Love's Gift, The Binding", giver = "Cazul", where = "Orgrimmar", text = "Ken'zigla in Stonetalon, Grunt Dogran in the Barrens. Reward: Small Soul Pouch.", ids = { 1513 }, src = { "S8", "S15" } },
            { key = "succ_sw", faction = "Alliance", level = 20, name = "Devourer of Souls, Heartswood, The Binding", giver = "Gakin the Darkbinder", where = "Stormwind", text = "Takar the Seer in the Barrens, the Heartswood in Ashenvale. Reward: Small Soul Pouch.", ids = { 1739 }, src = { "S8", "S15" } },
        } },
    { key = "incubus", group = "sayaad", name = "Incubus", summon = "Summon Incubus", level = 20, shard = true,
        role = "The same job as the Succubus, new on Forever.",
        when = "Instead of the Succubus, if you prefer him.",
        tips = { "Choose the Succubus or the Incubus quest: they do the same job." },
        quests = {
            { key = "inc_uc", faction = "Horde", races = { "Scourge", "Orc" }, level = 20, name = "Devourer of Souls, Hearts of the Lovers, The Binding", giver = "Godrick Farsan", where = "Undercity", text = "Avelina's heart at Ambermill in Silverpine and Isaac's heart in Ratchet (level 22 party loot).", ids = { 65597 }, src = { "S8", "S15" } },
            { key = "inc_org", faction = "Horde", level = 20, name = "Love Hurts, Wish You Were Here, The Binding", giver = "Magar", where = "Orgrimmar", text = "The Withered Scarf from Fallen Sky Lake in Ashenvale.", ids = { 65604 }, src = { "S8", "S15" } },
            { key = "inc_sw", faction = "Alliance", level = 20, name = "Devourer of Souls, What Is Love?, The Binding", giver = "Gakin the Darkbinder", where = "Stormwind", text = "The Wooden Figurine from a house in Ashenvale.", ids = { 65603 }, src = { "S8", "S15" } },
        } },
    { key = "felhunter", name = "Felhunter", summon = "Summon Felhunter", level = 30, shard = true,
        role = "Spell Lock interrupts a caster, Devour Magic dispels.",
        when = "Against casters, in dungeons with dangerous casters, and in PvP.",
        tips = { "Spell Lock is your interrupt: save it for a heal or a big cast." },
        quests = {
            { key = "fh_horde", faction = "Horde", level = 30, name = "Seeking Strahad, Tome of the Cabal, The Binding", giver = "Strahad Farsan", where = "Ratchet (part 1: Jorah Annison in the Undercity)", text = "Pieces in Hillsbrad, Thousand Needles and the Wetlands. Reward: Box of Souls.", ids = { 1795 }, src = { "S8", "S15" } },
            { key = "fh_alliance", faction = "Alliance", level = 30, name = "Seeking Strahad, Tome of the Cabal, The Binding", giver = "Strahad Farsan", where = "Ratchet (part 1: Krom Stoutarm in Ironforge)", text = "Pieces in Hillsbrad, Thousand Needles and the Wetlands. Reward: Box of Souls.", ids = { 1795 }, src = { "S8", "S15" } },
        } },
    { key = "infernal", name = "Infernal", summon = "Inferno", level = 50, temporary = true,
        role = "A big temporary demon that crashes down and fights for a while.",
        when = "Hard fights. Needs an Infernal Stone.",
        quests = {
            { key = "inferno_h", faction = "Horde", level = 50, name = "What Niby Commands, Kroshius' Infernal Core", giver = "Niby the Almighty", where = "Felwood", text = "Three Flawless Fel Essences, then a level 55 elite.", ids = { 7603 }, src = { "S8", "S15", "S17" },
                unconfirmed = true, note = "Conquest Capped gives this quest chain; Warcraft Tavern lists Inferno as a level 50 trainer spell. Check your trainer first." },
            { key = "inferno_a", faction = "Alliance", level = 50, name = "What Niby Commands, Kroshius' Infernal Core", giver = "Niby the Almighty", where = "Felwood", text = "Three Flawless Fel Essences, then a level 55 elite.", ids = { 7603 }, src = { "S8", "S15", "S17" },
                unconfirmed = true, note = "Conquest Capped gives this quest chain; Warcraft Tavern lists Inferno as a level 50 trainer spell. Check your trainer first." },
        } },
    { key = "doomguard", name = "Doomguard", summon = "Ritual of Doom", level = 60, temporary = true,
        role = "A group ritual that calls a Doomguard.",
        when = "Rarely needed. Needs a Demonic Figurine and helpers.",
        quests = {
            { key = "doom_h", faction = "Horde", level = 60, name = "The Prison's Bindings, The Prison's Casing, Suppression", giver = "Daio the Decrepit", where = "Blasted Lands", text = "Dire Maul, Winterspring, then capture a Doomguard Commander.", ids = { 7583 }, src = { "S8", "S15", "S17" },
                unconfirmed = true, note = "Conquest Capped gives this quest chain; Warcraft Tavern lists Ritual of Doom as a trainer spell." },
            { key = "doom_a", faction = "Alliance", level = 60, name = "The Prison's Bindings, The Prison's Casing, Suppression", giver = "Daio the Decrepit", where = "Blasted Lands", text = "Dire Maul, Winterspring, then capture a Doomguard Commander.", ids = { 7583 }, src = { "S8", "S15", "S17" },
                unconfirmed = true, note = "Conquest Capped gives this quest chain; Warcraft Tavern lists Ritual of Doom as a trainer spell." },
        } },
}
D.DemonByKey = {}
for _, d in ipairs(D.Demons) do D.DemonByKey[d.key] = d end

-- The demon to summon per spec, first choice first ("sayaad" = Succubus or Incubus).
-- Leveling table [S17, S18 via MAL]: Imp 1-9, Voidwalker 10-19, Sayaad from 20.
-- Destruction keeps the Imp ahead of the Voidwalker (ranged; our reading of [S19]).
D.DemonPick = {
    affliction = { "sayaad", "voidwalker", "imp" },
    demonology = { "sayaad", "voidwalker", "imp" },
    destruction = { "sayaad", "imp", "voidwalker" },
}

D.DemonGuide = {
    { title = "One demon at a time", text = "Summoning a new demon sends the old one away. Every demon after the Imp costs a Soul Shard to summon." },
    { title = "Demons grow with you", text = "On Forever your demon scales with your own stats, so gear that helps you helps it. Since 8 Dec demons have 25% more health." },
    { title = "Send it in first", text = "Let your demon reach the mob before you cast, so the mob turns on it and not on you." },
    { title = "New skills", text = "Demon trainers sell grimoires that teach your demons new skills and ranks. Starting-zone trainers only teach the Imp and Voidwalker." },
    { title = "Health Funnel", text = "Channel your health into your demon to keep it alive. Life Tap and a bandage or food get it back." },
    { title = "Which one", text = "Imp until 10, Voidwalker until 20, then the Succubus or Incubus. The Felhunter for casters and PvP." },
}
D.DemonGuideSrc = { "S4", "S1", "S16", "S17", "S18" }
D.DemonNotes = {
    "Health Funnel heals 25% more and demons have 25% more health since the 8 Dec hotfix; demon melee damage was cut by 20% the same day.",
    "Conquest Capped says Warlocks have no Felguard on Forever.",
}

D.ShardGuide = {
    { title = "What uses them", text = "Every demon after the Imp, Healthstones, Soulstones, Spellstones, Firestones, Soul Fire, Shadowburn, Subjugate Demon and Ritual of Summoning." },
    { title = "How to get them", text = "Cast Drain Soul on a mob that is about to die. On Forever each tick has a rising chance to give a shard until it is certain, and a kill during the channel always gives one." },
    { title = "How many to carry", text = "Keep a few spare: enough for a Healthstone, a Soulstone and a resummon. Guides say two or three while leveling; more for dungeons." },
    { title = "Bag space", text = "A new shard needs a free slot. A shard bag holds only shards: 14 slots from the Succubus or Incubus quest, 16 from the Felhunter quest." },
    { title = "Too many?", text = "Delete the extra yourself (drag it out of your bag). The addon only tells you; it never deletes anything." },
}
D.ShardGuideSrc = { "S4", "S16", "S18", "S7" }
D.ShardNotes = {
    "Drain Soul's rising chance per tick is from Blizzard's class deep dive; the always-a-shard-on-a-kill rule is from Warcraft Tavern.",
    "The Healthstone's 2 minute cooldown is separate from potions (Warcraft Tavern).",
    "On Forever the Spellstone and Firestone are weapon imbues, not off-hand items (Blizzard's deep dive and the Forever item tooltips).",
}

----------------------------------------------------------------------------
-- Specs (plain language) [S4, S12, S16, S17, S18, S19 via MAL].
----------------------------------------------------------------------------
D.SpecIntro = "Three ways to play a Warlock. You pick with your talents from level 10 (one point per level). All three put DoTs on, nuke, and let a demon help."
D.Specs = {
    {
        key = "affliction", name = "Affliction", icon = "Interface\\Icons\\Spell_Shadow_DeathCoil",
        role = "Damage over time: you curse, drain and outlast.",
        best = "Leveling. Most Forever leveling guides recommend it.",
        how = {
            "Send your demon in, then Corruption and Bane of Agony on the mob. Shadow Bolt or your wand while they tick.",
            "Low on mana: Life Tap. Low on health: Drain Life. Finish with Drain Soul for a shard.",
            "From 20 you can drain tank: DoTs on everything, the Succubus does damage, Drain Life keeps you up.",
            "Siphon Life (30) and Wrack (40) come from talents. Wrack makes your DoTs tick faster while you channel it.",
        },
        buttons = { "Corruption", "Bane of Agony", "Shadow Bolt", "Life Tap", "Drain Life", "Drain Soul" },
        demon = "Voidwalker until 20, then the Succubus or Incubus.",
        talents = "Improved Corruption, Improved Life Tap, Siphon Life, Soul Siphon, Wrack.",
        src = { "S12", "S17", "S18", "S19" },
    },
    {
        key = "demonology", name = "Demonology", icon = "Interface\\Icons\\Spell_Shadow_Metamorphosis",
        role = "Your demon is stronger, and so are you while it is out.",
        best = "Safe, steady leveling and the strongest demons. Demonic Sacrifice (11 points) lasts 2 hours on Forever.",
        how = {
            "Your demon does a big part of the damage: keep it alive with Health Funnel.",
            "Master Demonologist gives a bonus for each demon: Fire damage with the Imp, less damage taken with the Voidwalker.",
            "Soul Link (from 20 points) shares damage between you and your demon.",
            "At 60 there is a Fire build (Searing Pain, Firestone) and a Shadow build (Shadow Bolt, Spellstone).",
        },
        buttons = { "Corruption", "Bane of Agony", "Shadow Bolt", "Searing Pain", "Health Funnel", "Life Tap" },
        demon = "Voidwalker while leveling, then the Succubus or Incubus; the Imp for the Shadow build at 60.",
        talents = "Fel Vitality, Unholy Power, Demonic Sacrifice, Soul Link, Master Demonologist.",
        src = { "S4", "S12", "S17" },
    },
    {
        key = "destruction", name = "Destruction", icon = "Interface\\Icons\\Spell_Shadow_RainOfFire",
        role = "Big direct hits with Fire and Shadow.",
        best = "Groups and dungeons. The weakest of the three for solo leveling (heavy mana use); Icy Veins suggests waiting until 40.",
        how = {
            "Immolate, then Shadow Bolt. Conflagrate (25) and Incinerate (40) come from talents.",
            "Shadowburn finishes a mob and can give a shard back.",
            "Bane of Havoc copies some of your damage onto the cursed target.",
            "Keep your demon on the mob and stand back: the Imp attacks from range.",
        },
        buttons = { "Immolate", "Shadow Bolt", "Searing Pain", "Life Tap", "Drain Soul" },
        demon = "The Imp or the Voidwalker while leveling, then the Succubus or Incubus.",
        talents = "Improved Shadow Bolt, Bane, Ruin, Conflagrate, Shadow and Flame, Incinerate.",
        src = { "S4", "S12", "S14", "S17", "S19" },
    },
}
D.SpecByKey = {}
for _, s in ipairs(D.Specs) do D.SpecByKey[s.key] = s end
D.SpecNotes = {
    "Talents come from Icy Veins' Forever calculator data (11 Dec 2026). Your talent window is the final word.",
    "Talent points start at 10, and dual spec opens at 40 (Blizzard's deep dives).",
}

-- Weapons by level (the same for every spec) [S16, S18, S20 via MAL].
D.Weapons = {
    { when = "What you can use", text = "Staves, daggers and one-handed swords, plus a wand. Cloth armor only." },
    { when = "Why a wand", text = "It costs no mana. Shoot while your DoTs tick and to finish a mob, so you rest less. Your main finisher until about 30." },
    { when = "Level 5 and 13", text = "Lesser Magic Wand (5) and Greater Magic Wand (13): enchanters make them, or try the Auction House." },
    { when = "Level 13 to 20", text = "A quest staff with spell damage: Darkwood Staff (Horde) or Oakthrush Staff (Alliance), then the Gravestone Scepter wand from Blackfathom Deeps." },
    { when = "Level 20 to 25", text = "The Staff of Soran'ruk from the Warlock quest The Orb of Soran'ruk (Doan Karhan, the Barrens). One of the best Warlock weapons until 30." },
    { when = "Level 25 to 60", text = "Pick spell damage (Shadow or Fire for your spec), then Stamina and Intellect. Replace your wand every 10 levels or so." },
}
D.WeaponsSrc = { "S16", "S18", "S7" }
D.WeaponNotes = { "Two-handed swords are not Warlock weapons; some quest rewards show them anyway." }

-- Other class quests (the demon quests are in D.Demons).
D.ClassQuests = {
    { level = 20, name = "The Orb of Soran'ruk", text = "Doan Karhan in the Barrens: fragments from Blackfathom Deeps and Shadowfang Keep. Choose the Staff of Soran'ruk.", src = { "S8", "S15" } },
    { level = 40, name = "Summon Felsteed", text = "From your city trainer, then Strahad Farsan in Ratchet teaches Summon Felsteed. It also gives Apprentice Riding since the 9 Nov hotfix.", src = { "S8", "S1", "S15" } },
    { level = 60, name = "Dreadsteed of Xoroth", text = "Mor'zul Bloodbringer in the Burning Steppes. A long chain ending in Dire Maul with a group. It gives Journeyman Riding since the 25 Nov hotfix.", src = { "S8", "S1", "S15" } },
}

----------------------------------------------------------------------------
-- Consumables: known vendor items by kind and level (Forever item tooltips,
-- reused from the Gunnar's Addon research [S7]). Amounts are read from the
-- tooltip at runtime, never stored.
----------------------------------------------------------------------------
D.Consumables = {
    drink = { [159] = 1, [1179] = 5, [1205] = 15, [1708] = 25, [1645] = 35, [8766] = 45 },
    food = {
        [4540] = 1, [4541] = 5, [4542] = 15, [4544] = 25, [4601] = 35, [8950] = 45,
        [117] = 1, [2287] = 5, [3770] = 15, [3771] = 25, [4599] = 35, [8952] = 45,
        [2070] = 1, [414] = 5, [422] = 15, [1707] = 25, [3927] = 35, [8932] = 45,
        [4536] = 1, [4537] = 5, [4538] = 15, [4539] = 25, [4602] = 35, [8953] = 45,
        [4604] = 1, [4605] = 5, [4606] = 15, [4607] = 25, [4608] = 35, [8948] = 45,
        [787] = 1, [4592] = 5, [4593] = 15, [4594] = 25, [21552] = 35, [8957] = 45,
    },
    bandage = { [1251] = 1, [2581] = 20, [3530] = 50, [3531] = 75, [6450] = 100, [6451] = 125, [8544] = 150, [8545] = 175, [14529] = 200, [14530] = 225 },
    health = { [118] = 1, [858] = 3, [929] = 12, [1710] = 21, [3928] = 35, [13446] = 45 },
    mana = { [2455] = 5, [3385] = 14, [3827] = 22, [6149] = 31, [13443] = 41, [13444] = 49 },
}
-- Never treat these as the kind their name suggests (Forever changed them).
D.ConsumableSkip = { [4596] = "Minor Discolored Healing Potion: on Forever it hurts you back for 75% of the heal" }
D.ConsumablesSrc = { "S7", "S1" }

----------------------------------------------------------------------------
-- What's new (newest first). Shown in Settings > What's new.
----------------------------------------------------------------------------
D.WhatsNew = {
    { version = "0.1.0", date = "2026-12-12", lines = {
        "First version. Every feature has its own switch in Settings > Features.",
        "Warlock bar: your demon, Healthstone and Soulstone (use one, or create one), Spellstone or Firestone, Life Tap.",
        "Soul Shard counter with warnings for low shards, full bags and more shards than you want.",
        "Demon screen: your demon's health and mana where the game shows them, your demons, and the next demon quest.",
        "DoT tracker on your target (off by default: WoW Forever hides target auras in combat).",
        "Consumables bar with your Healthstone first, reminders, a trainer note, and Learn the Warlock.",
    } },
}
