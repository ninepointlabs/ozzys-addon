# Sources: Warlock research for Ozzy's Addon

All sources were read for this note on **2026-12-12** unless the line says "reused". Reused sources were opened by the
My Azeroth Life (MAL) Warlock guide research on 2026-12-03 (recorded in
`~/Projects/mal-guides-work/guide-research/warlock/SOURCES.md` and `STATUS.md`) and their facts are taken from the guide
pages built from them (`~/Projects/mal-guides-work/pages/guides/warlock.md` and `pages/guides/warlock/*.md`, which also
carry a 9 December update from the hotfix notes). They were not re-opened on 2026-12-12 and are cited in NOTES.md as
"(via MAL guide research, checked 2026-12-03)".

Raw copies of everything fetched today are in `research/raw/` (gitignored): HTML pages, text conversions (`*.txt`),
Wowhead tooltip JSON (`raw/tt/`), Wowhead search JSON (`raw/search/`), and parsed tables (`tt-*.txt`,
`egt-spells-*.txt/tsv`).

## Blizzard (primary)

- **[S1]** WoW: Forever Hotfixes article, updated in place. Page header "December 12th", newest entry **December 11,
  2026**. Warlock entries: 6, 9, 10, 13, 20, 23, 25 Nov; 1, 3, 8, 11 Dec. Also 1 Dec stamina/food change, 8 Dec pet and
  Healthstone change, 9 Dec world buffs in capitals.
  https://worldofwarcraft.blizzard.com/en-us/news/24315281/ (accessed 2026-12-12; text copy raw/blizzard-hotfixes.txt)
- **[S2]** WoW Forever Beta Development Notes thread (Kaivax), read as raw Markdown. Posts: #1 dated 2026-11-03 03:20 UTC
  (launch build), #4 2 Oct, #5 8 Oct, #6 16 Oct, #7 and #8 27 Oct (racials), #9 2026-11-04 19:35 UTC ("Since the last
  full update to the Beta on October 15 ...", the big pre-launch class pass incl. training costs). The thread title
  "Updated November 2" is taken from the Gunnar's Addon research (reused); the raw view does not show the title.
  https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes/2360696 (raw:
  https://us.forums.blizzard.com/en/wow/raw/2360696) (accessed 2026-12-12; raw/devnotes-raw.txt)
- **[S3]** Blizzard forum post "WoW Forever Class Tuning Incoming" (Kaivax, 2026-12-12 05:55 UTC): changes for next
  week's maintenance to Paladin, Priest, Shaman healing and Warrior. **No Warlock changes.** Found via Warcraft Tavern's
  blue tracker (https://www.warcrafttavern.com/blue-tracker/forever/post/us/2447984/), read as raw:
  https://us.forums.blizzard.com/en/wow/raw/2447984 (accessed 2026-12-12)
- **[S4]** Blizzard "World of Warcraft: Forever Class Deep Dives - Rogue and Warlock" (no date on page): Banes, Curse of
  the Elements, Firestone/Spellstone imbues, Life Tap Spirit scaling, Drain Soul shard chance, pet scaling, talents.
  https://news.blizzard.com/en-us/article/24310968/world-of-warcraft-forever-class-deep-dives-rogue-and-warlock
  (reused, via MAL guide research, checked 2026-12-03)
- **[S5]** Blizzard "Create the Hero You Want to Be in World of Warcraft: Forever" (race/class tables; Troll Warlock new;
  Skyborne cannot be Warlocks).
  https://news.blizzard.com/en-us/article/24304075/create-the-hero-you-want-to-be-in-world-of-warcraft-forever
  (reused, via MAL guide research, checked 2026-12-03)

## Wowhead (game data)

- **[S6]** Wowhead Forever spell tooltips, `https://nether.wowhead.com/tooltip/spell/<id>?dataEnv=16`. Gave name, rank
  level ("Requires level N"), cost, reagents (Soul Shard etc.) and text for every spell ID in NOTES.md. IDs read: 686,
  348, 687, 688, 172, 702, 1454, 980, 5782, 6201, 1120, 697, 755, 704, 689, 5697, 693, 5676, 440892, 706, 5740, 698, 712,
  713, 126, 5138, 5500, 1714, 132, 2970, 11743, 710, 6366, 1949, 1098, 691, 6229, 2362, 5484, 6789, 6353, 1122, 603,
  18540, 437169, 5784, 23161, 17877, 1293817, 1293818, 18265, 412758, 1293812, 1293813, 1225228, 1316697, 18223, 18288,
  19028, 18788, 18708, 6202, 5699, 11729, 11730, 20752, 20755, 20756, 20757, 17951, 17952, 17953, 17727, 17728, 1311676,
  1311677, 1311680, 695, 1014, 6217, 11711, 11712, 11713, 18867, 11661, 25307, 11668, 25309, 11672, 25311, 11689, 11695,
  11700, 6215, pet spells 6307, 3110, 3716, 7812, 17767, 7814, 6358, 7870, 19505, 19244, stone effects 1054, 128, 17730,
  17942, 1326057, 20707, Create Soul Shard 23464/24827, racials 1259821, 1259718, 1299026, 1260189, 1260270, 20577, 7744,
  20572, 21563, 20554, 20591, 20589, 20555, 20557, 20573, riding 33388, 33391, Corruption variant 1223963, Reagent
  Economy 1225503, tailoring 26085-26087. "Entity not found" on Forever for 1490 (old Curse of the Elements), 17862
  (Curse of Shadow), 18220 (Dark Pact). (accessed 2026-12-12)
- **[S7]** Wowhead Forever item tooltips, `https://nether.wowhead.com/tooltip/item/<id>?dataEnv=16`. Soul Shard 6265;
  soul bags 21340, 21341, 21342, 22243, 22244 (21872 not found); patterns 21358, 21371; Healthstones 5512, 5511, 5509,
  5510, 9421, 19004-19013; Soulstones 5232, 16892, 16893, 16895, 16896; Spellstones 5522, 13602, 13603; Firestones 1254,
  13699, 13700, 13701; Infernal Stone 5565; Demonic Figurine 16583; quest rewards 15109, 6898, 18762, 18602, 20536, 20534,
  20530, 18467; every wand and staff ID in NOTES.md section 3; elixirs and oils 250342, 250340, 9155, 9264, 20007, 13454,
  20750, 20749; consumable spot checks 118, 929, 2455, 159, 4540, 1251. (accessed 2026-12-12)
- **[S8]** Wowhead Forever quest tooltips, `https://nether.wowhead.com/tooltip/quest/<id>?dataEnv=16` (objective text,
  sometimes level). IDs 792, 1470-1478, 1485, 1499, 1501-1515, 1598, 1599, 1685-1689, 1713-1717, 1738-1740, 1758, 1795,
  1798, 1801-1805, 2996, 3001, 3090, 3099, 3105, 3115, 3631, 4487-4490, 7562-7564, 7581-7583, 7601-7603, 7623-7631, 8422,
  65590-65615, 98570-98580. (accessed 2026-12-12)
- **[S9]** Wowhead Forever search suggestions, `https://www.wowhead.com/forever/search/suggestions-template?q=<name>`.
  Gave IDs by name for quests, items, NPCs and spells, and for quests the **side** (1 Alliance, 2 Horde, 3 both), the
  quest level ("Level: N"), the category breadcrumb (e.g. "Classes > Warlock") and the opening quest text. (accessed
  2026-12-12; raw/search/)
- **[S10]** Wowhead Classic tooltips (`dataEnv=4`) for the same spell and item IDs, used only for "what changed from
  Classic" comparisons (soul bag slots, Healthstone amounts, old Spellstone/Firestone). (accessed 2026-12-12)
- Not usable: `https://www.wowhead.com/forever/quest=7603` returned HTTP 403 to curl (quest reward data not available).
  Wowhead Forever guide pages were not retried (MAL found bodies did not load).

## Community databases and guides (Forever)

- **[S11]** Endgame Tools, WoW Forever Warlock spells (from client data; page shows client **1.60.1.71346**). Gave the
  list of spell IDs per rank (the page's list item keys are spell IDs), incl. Forever-only IDs (Curse of the Elements
  440892/1311676/1311677/1311680, Conflagrate 1293818, Incinerate 1293812/1293813, Portal of Summoning 437169).
  https://endgametools.com/en/wow-forever/spells/warlock (accessed 2026-12-12; parsed raw/egt-spells-table.tsv; its level
  grouping was not parsed reliably, so levels in NOTES.md come from [S6])
- **[S12]** Icy Veins WoW Forever talent calculator data. Index latest **71346-414c5d92** (2026-12-11). Warlock last
  "changed" in 71346-1fc992f7 (2026-12-10); a diff of 71346-414c5d92 against 71139-3690ff24 shows only three tooltip
  number formats changed (Shadowburn 65 to 74, Conflagrate 88 to 111, Incinerate 99 to 115 instead of fixed values); no
  talent, rank, position or effect change.
  https://static.icy-veins.com/r2/icydb/wowf/talents/index.json and
  https://static.icy-veins.com/r2/icydb/wowf/talents/71346-414c5d92/warlock.json (accessed 2026-12-12)
- **[S13]** Icy Veins, Warlock Class Quests (Abide, last updated 16 Nov 2026). **Opened fine today (HTTP 200)**, unlike
  on 3 Dec. Gives Inferno and Ritual of Doom as quest rewards, Trolls not discussed, Alliance Felhunter from Gakin.
  https://www.icy-veins.com/wow-forever/warlock-class-quests (accessed 2026-12-12)
- **[S14]** Icy Veins, Affliction, Demonology and Destruction Warlock leveling guides (Abide, all last updated 16 Nov
  2026). Builds (Affliction 40/11/0 with Demonic Sacrifice at 41; Demonology 20/31/0; Destruction 6/11/34), "Destruction
  is not a great choice for leveling", Soul Shards in the reagent bag slot, Imp needs no shard.
  https://www.icy-veins.com/wow-forever/affliction-warlock-leveling, .../demonology-warlock-leveling,
  .../destruction-warlock-leveling (accessed 2026-12-12). Also fetched, not used beyond the date: class overview (29 Oct)
  and Affliction PvE guide (5 Dec).
- **[S15]** Conquest Capped, WoW Forever Warlock Quests (Dmitro, updated 27 Nov 2026). Full chains with quest, item and
  NPC IDs, coordinates, Troll caveats, Felsteed/Dreadsteed as mount-journal mounts.
  https://conquestcapped.com/guides/wow-forever/wow-forever-warlock-quests/ (accessed 2026-12-12)
- **[S16]** Warcraft Tavern, WoW Forever Warlock class guide (Zephan, "Last updated November 11, 2026"): weapon types and
  trainers, Life Tap numbers, Soul Shards, stones as "weapon oil", Healthstone not sharing the potion cooldown.
  https://www.warcrafttavern.com/forever/guides/warlock/ (accessed 2026-12-12)
- **[S17]** Warcraft Tavern, WoW Forever Warlock leveling guide (Zephan, no date shown; text has changed since 3 Dec):
  spell table with Inferno and Ritual of Doom from "Class Trainers", wands with levels, demon trainers, trainers, Soul
  Shard bag in the reagent slot, Meeting Stones no longer summon.
  https://www.warcrafttavern.com/forever/guides/warlock-leveling/ (accessed 2026-12-12)
- **[S18]** Method, WoW Forever Warlock leveling guide and talents (Roguery, "Last Updated: 10th December 2026"):
  "We recommend leveling as Affliction", drain tanking, race notes with racial spell IDs, Corruption linked as 1223963.
  https://www.method.gg/wow-forever/wow-forever-warlock-leveling-guide-and-talents (accessed 2026-12-12)

## Reused from the MAL Warlock guide research (not re-opened today)

- **[S19]** Warcraft Tavern Forever Affliction (11 Nov), Demonology (1 Nov) and Destruction (3 Nov) Warlock guides:
  level 60 builds, rotations, stats, pets.
  https://www.warcrafttavern.com/forever/guides/affliction-warlock/, .../demonology-warlock/, .../destruction-warlock/
  (reused, via MAL guide research, checked 2026-12-03)
- **[S20]** Method Forever Warlock leveling guide as read on 3 Dec (wand and staff list by level, races ranked).
  Same URL as [S18] (reused, via MAL guide research, checked 2026-12-03). The 10 Dec version [S18] was re-read today for
  specs and races; the wand/staff list was not re-checked line by line.
- **[S21]** Warcraft Tavern racial abilities, leveling overview (zones by level) and dungeons guides.
  https://www.warcrafttavern.com/forever/guides/racial-abilities/, https://www.warcrafttavern.com/forever/guides/leveling/,
  https://www.warcrafttavern.com/forever/guides/dungeons/ (reused, via MAL guide research, checked 2026-12-03)
- **[S22]** Endgame Tools pre-raid BiS pages for the three specs (client 1.60.1.71139, changelog 26 Nov).
  https://endgametools.com/en/wow-forever/bis/warlock-affliction (and -demonology, -destruction)
  (reused, via MAL guide research, checked 2026-12-03)
- **[S23]** Skill Capped Forever Demonology Warlock PvP guide (19 Nov): PvP builds and race picks.
  https://www.skill-capped.com/wowarticles/forever/guides/demonology-warlock-pvp-guide/ (reused, via MAL guide research,
  checked 2026-12-03)
- **[S24]** MAL talent data file `~/Projects/mal-guides-work/data/talents/warlock.json` (Icy Veins 71139-3690ff24,
  cross-checked against Blizzard client tables via wago.tools, trait tree 1116, checked 2026-12-04): talent spell IDs and
  rows. Still valid per [S12] diff. (reused)
- **[S25]** MAL guide pages themselves (`pages/guides/warlock*.md`), for wording of facts whose original source is named
  inline. (reused, local work copy)

## Sibling research consulted (read only)

- **[S26]** `~/Projects/gunnars-addon/research/NOTES.md` section 11 (consumable item IDs verified on Wowhead Forever and
  Classic tooltips on 2026-12-12). Reused for the food, water, bandage and potion tables; six of those IDs were
  spot-checked again today on [S7] and matched (118, 929, 2455, 159, 4540, 1251).
- Format models: `~/Projects/gunnars-addon/research/NOTES.md` and `sources.md`,
  `~/Projects/moonhoofs-addon/research/NOTES.md`.

## Not available or not used

- Wowhead Forever quest pages (403). Quest rewards (which spell a quest teaches) therefore come from [S13][S15], not
  from Wowhead.
- No source states a Soul Shard cap or a shard carrying limit on Forever.
- Skill Capped, Warcraft Tavern spec guides, Method enchanting and Endgame Tools BiS were not re-opened (reused only).
