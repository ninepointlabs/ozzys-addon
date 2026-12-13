# Warlock research notes (Ozzy's Addon)

Checked 2026-12-12 for WoW Forever, client 1.60.1 (Endgame Tools shows build 1.60.1.71346), WOW_PROJECT_ID 18,
Interface 16001. Sources are numbered in `sources.md` and cited here as [S1] etc. Plain language first, data tables after.
"Forever" means World of Warcraft: Forever; "Classic" means Classic Era.

How to read the markers:

- **(unconfirmed, single source)**: only one source says it, and it has not been seen in game.
- **(via MAL, 2026-12-03)**: the fact comes from the My Azeroth Life Warlock guide research and was not re-opened today;
  the original source key is given with it.
- Spell levels, IDs, costs and reagents marked [S6], item data marked [S7] and quest data marked [S8][S9] come from
  Wowhead's Forever tooltip and search services read today. That is game data, the strongest evidence here short of
  logging in. Two caveats: server-side hotfixes (for example the 8 Dec "+25% Healthstone") are not always reflected in
  tooltip numbers, and quest rewards are not in the tooltip data (they come from guides).
- "Not verified" means no source opened today confirms it.

Big picture in six lines:

1. Every demon and both mounts come from class quests; the Imp is a level 1 to 4 quest, no longer known at start [S13][S15].
2. Curse of Agony and Curse of Doom are now **Banes** (one Bane plus one Curse per target) [S6][S4 via MAL].
3. Life Tap scales with **Spirit** [S6][S16]; Drain Soul can give a shard on a damage tick, always on a kill [S6].
4. Firestone and Spellstone are **weapon imbues** used from a conjured item, not off-hand items [S6][S7].
5. Talents start at 10 (points = level - 9, 51 at 60). No Warlock talent changes since 10 Nov [S12].
6. Shard bags can go in the **reagent bag slot** [S14][S17]. Soul bags on Forever have more slots than Classic [S7][S10].

---

## 1. What changed, and when (timeline)

### The "November 2" development notes (pre-launch class pass)

The Blizzard dev notes thread (title "Updated November 2", per the Gunnar's Addon research) has these Warlock entries [S2]:

- **Post #9, 4 Nov 2026** (the big pass, covering changes since 15 Oct): Spellstones now only increase Shadow damage (was
  Shadow and Fire); pets gain 2 health per point of the master's Stamina (was 7.5); Bane of Agony updates its damage
  dynamically; **Drain Soul's chance to give a shard on a damage tick (not a kill) "reduced significantly"**; Amplify Curse
  now affects Curse of Exhaustion and Bane of Agony; Improved Drains now boosts Drain Mana but no longer Wrack; Wrack
  coefficient doubled (base damage per second at 60 from 36 to 86); Shadow and Flame bonuses 4/8/12/16/20%. Also all
  classes: training 1 to 60 costs 206 to 207 gold, "Warlocks costs are reduced by the expected costs of buying Grimoires
  for their pets", and new spells are no longer auto-added to action bars.
- **Post #1, 3 Nov 2026** (launch build): Life Tap tooltip shows the life converted and says it scales with Spirit;
  Voidwalker Sacrifice scales with 10% of the Warlock's spell healing. Known issue: "Healthstone cooldown cannot be
  tracked" (Cooldown Manager).
- **27 Oct (racials)**: Orc Command re-added (+5% Warlock and Hunter pet damage), Blood Fury 2 min cooldown; Human
  Ruthless 1% crit (was 2%), Human Spirit +10% Spirit; Troll Berserking 15 s; Undead Touch of the Grave internal cooldown
  15 s.
- **16 Oct**: Incubus could be summoned with no Soul Shard via the Reagent Economy Legacy perk (fixed); Malediction
  replaced by Grim Reach (+10/20% Affliction range); Shadow Mastery 2 to 10%; Destructive Reach 10/20%.
- **8 Oct**: the current pet is stunned while summoning a new one; Shadow Bolt ranks 1 to 4 retuned.
- **2 Oct**: Drain Soul interrupted by casting another spell; Hellfire can crit.

### Hotfixes after launch [S1] (Warlock lines and the general ones that matter to a Warlock)

| Date | Change |
| --- | --- |
| 6 Nov | Voidwalker base health +40 at all levels. Soul Siphon no longer makes Wrack raise its own damage. Some Warlock pet abilities benefited too much from Orc Command (fixed). |
| 9 Nov | Completing "Summon Felsteed" grants the riding skill (Apprentice). Done before the fix: summon the Felsteed once. |
| 10 Nov | Imp Firebolt ranks 1 to 4 base damage up, Imp health +~15%; Voidwalker, Succubus, Incubus health +~15%. **Soul Siphon** now +4/8/12% to Drain Life, Drain Soul and Wrack per each of your Corruption, Siphon Life and Bane of Agony on the target, max 36% (was "any Affliction spell"). **Wrack damage -30%**, and it no longer raises your periodic damage; instead your Siphon Life, Corruption and Bane of Agony on the target tick 100% faster while you channel (the skipped time is kept). Bane of Havoc now triggers the global cooldown. |
| 13 Nov | Siphon Life rank 1 can no longer be cast while silenced. |
| 20 Nov | Demonic Aegis can no longer be snapshotted into Demon Armor/Skin and then untalented. |
| 23 Nov | Intensity now works on Incinerate. |
| 25 Nov | Pets had 0% melee crit (fixed). Succubus/Incubus had 5% too much crit (fixed). "Dreadsteed of Xoroth" grants **Journeyman Riding**; done before: Zevrost (Orgrimmar) or Ursula Deline (Stormwind) teach it free. |
| 1 Dec | Stamina gives 15 health per point above 20 (was 10). **Food, bandages and healing potions heal 25% more; drinks give 25% more mana.** Succubus/Incubus spell crit fixed. Wrack no longer pushed to action bars. Demonic Sacrifice no longer lost on login with a Demonic Pact pet. Bane of Havoc target-switch bug fixed. |
| 3 Dec | Demonic Aegis no longer makes Demon Skin/Armor fall off on entering or leaving instances. |
| 8 Dec | Fix for Warlocks who did not learn Apprentice Riding with the level 40 mount (try to mount the class mount). **All pets base health +25%, health scaling +25%, pet auto attack damage -20%** (bug fix). **Health Funnel +25%. All ranks of Healthstone +25%.** |
| 9 Dec | Warchief's Blessing, Might of Stormwind and Rallying Cry now affect players in **all capital cities including Undercity**, and no longer in Durotar, Barrens, Elwynn, Westfall or Redridge. |
| 11 Dec | **Drain Life** base points ranks 1 to 4 +20%, rank 5 +9%, rank 6 unchanged (leveling buff). |

- Talent data: Icy Veins' newest calculator data (71346-414c5d92, 11 Dec) differs from 71139 (26 Nov) only in three
  tooltip number formats; the Warlock trees have not changed since 70888 (10 Nov) [S12].
- Coming next week: Blizzard's "Class Tuning Incoming" post (12 Dec) lists Paladin, Priest, Shaman and Warrior changes and
  **no Warlock changes** [S3].

---

## 2. The three specs in plain words

Talent milestones: gold one-point talents sit at 10, 15, 20 and 30 points spent in a tree, so the earliest levels are
20, 25, 30 and 40 [S24][S6]. Respec at a city class trainer; dual spec at 40 (via MAL, 2026-12-03 [S4]).

### Affliction (the leveling pick)

- **Role:** damage over time. You put curses and DoTs on a monster, let your demon hold it, and finish it with a wand or a
  drain. Rarely stops to eat or drink because Life Tap turns health into mana and Drain Life/Siphon Life turn it back.
- **Leveling recommendation:** every source we have recommends it. Method: "We recommend leveling as Affliction" [S18];
  Warcraft Tavern calls its Affliction build the recommended leveling build, no respec [S17]; Icy Veins' Affliction build
  is 40/11/0, taking Demonic Sacrifice at 41 [S14].
- **How it plays (leveling):** send the demon, Bane of Agony, Corruption (instant once Improved Corruption is 5/5, around
  18), Siphon Life from 30, then wand until about 29-30; from 30 use Drain Life as the filler ("drain tanking") [S17][S18].
  Life Tap when health is higher than mana, Drain Life when the other way round [S17]. Use Shadow Trance (Nightfall)
  procs for an instant Shadow Bolt [S14].
- **Key buttons (rank 1 IDs, [S6]):** Corruption 172, Bane of Agony 980, Drain Life 689, Life Tap 1454, Drain Soul 1120,
  Siphon Life 18265 (talent, 30), Wrack 1316697 (talent, 40), Shadow Bolt 686 (for procs), Fear 5782, wand (Shoot).
- **Demon:** Voidwalker 10-19, then Succubus or Incubus (drain tanking, highest damage) [S17][S18]. Icy Veins sacrifices
  the Felhunter at 41 for "3% of max health every 4 s" while soloing [S14]. At 60 Warcraft Tavern's Wrack raid build
  sacrifices the Imp and fights without a demon (via MAL, 2026-12-03 [S19]).
- **Defining Forever talents:** Wrack (31 points: 6 s channel; your Corruption, Siphon Life, Bane of Agony tick twice as
  fast while it channels), Soul Siphon (up to +36% drains), Pandemic (DoT crits +100% damage), Nightfall (also from Drain
  Soul and Wrack), Curse of Exhaustion (16 points) [S24][S1].

### Demonology

- **Role:** your demon does much of the work; you stack bonuses on one school (Fire or Shadow) [S19 via MAL].
- **The Forever twist:** Demonic Sacrifice (11 points) gives a 2 hour buff per demon: Imp +15% Shadow damage, Voidwalker
  2% of max mana every 4 s, Succubus/Incubus +15% Fire damage, Felhunter 3% of max health every 4 s [S6]. **Demonic Pact**
  (31 points) keeps that buff when you summon a different demon [S24]. Soul Link (21 points) moves 30% of damage you take
  to the demon and gives both +3% damage [S6].
- **Leveling recommendation:** split. Warcraft Tavern levels as Affliction until 27, then respecs (via MAL [S17]); Icy
  Veins levels Demonology from 10 with a tanky Voidwalker, Soul Link at 30, Demonic Pact at 40 (20/31/0 final) [S14].
  Method says Demonology "activates a little later" [S18].
- **How it plays:** send the demon, Searing Pain to brand the target (only after taking Demonic Brand, otherwise it pulls
  threat to you), Bane of Agony, Corruption, Immolate, Drain Life, Searing Pain again before the brand ends [S18][S17].
- **Key buttons:** Searing Pain 5676, Immolate 348, Bane of Agony 980, Corruption 172, Health Funnel 755, Demonic Sacrifice
  18788, Soul Link 19028, Fel Domination 18708, Soul Fire 6353 (with Decimation it is free under 35% health) [S6][S24].
- **Demon:** Voidwalker while leveling (Icy Veins) or Succubus/Incubus; at 60 Fire build sacrifices the Sayaad and keeps
  the Imp (Firestone), Shadow build sacrifices the Imp and keeps the Sayaad (Spellstone) (via MAL [S19]). PvP: Felhunter;
  Skill Capped calls Demonology the go-to PvP spec (via MAL [S23]).

### Destruction

- **Role:** burst Fire damage. Keep Immolate up, use Conflagrate and Shadowburn on cooldown, fill with Incinerate.
- **Leveling recommendation:** the weakest for solo. Icy Veins: "not a great choice for leveling ... at least waiting
  until Level 40" [S14]. Warcraft Tavern: mana costs make it weaker for solo sustain, best dungeon spec (via MAL [S17]).
- **How it plays (leveling):** send the demon, Immolate, Conflagrate (from 25) before Immolate ends, Shadow Bolt (Incinerate
  from 40), Shadowburn to finish (refunds the shard if the target dies within 8 s) [S18][S17].
- **Key buttons:** Immolate 348, Shadow Bolt 686, Conflagrate 1293817 (talent, 25), Shadowburn 17877 (talent, 20, costs a
  Soul Shard), Incinerate 412758 (talent, 40), Bane of Havoc 1225228 (talent, 30), Searing Pain 5676, Rain of Fire 5740,
  Hellfire 1949 [S6].
- **Defining talents:** Shadow and Flame (Conflagrate keeps Immolate and gives +20% Shadow; Shadowburn always refunds its
  shard and gives +20% Fire), Bane of Havoc (15% of your damage on other targets copied onto the target that has the Bane), Molten Skin
  (-10% damage taken) [S24].
- **Demon:** Succubus/Incubus in Warcraft Tavern's raid build; Imp for range and Blood Pact (via MAL [S19]).

---

## 3. Weapons

### What a Warlock can use on Forever

| Type | Skill | Trainer (Alliance / Horde) |
| --- | --- | --- |
| Daggers | known by default | - |
| One-handed swords | trainable | Woo Ping, Stormwind / Archibald, Undercity |
| Staves | trainable | Ilyenia Moonfire (Darnassus), Woo Ping (Stormwind) / Hanashi, Sayoc (Orgrimmar), Ansekhwa (Thunder Bluff) |
| Wands | known by default | - |

Source: Warcraft Tavern class and leveling guides [S16][S17]. So yes, **Warlocks can use one-hand swords on Forever**
(unconfirmed, single source; it matches Classic). Warcraft Tavern adds: train a skill only when you find a weapon you want,
and Humans no longer need a sword because Ruthless now gives 1% crit with any weapon [S17]. Cloth armor only, no shields
[S16]. Off-hand "held in off-hand" items are usable (e.g. Orb of Soran'ruk) [S7].

### Why wands matter

A wand costs no mana, and your DoTs and demon keep ticking while you shoot. It is the finisher until about 30, then Drain
Life takes over for most builds and the wand finishes low monsters [S17][S14]. "Don't shoot your wand when your mana is
full" [S17]. Spell power does not raise wand damage; you must stand still briefly before shooting [S14].

### Wands by level (IDs and DPS from [S7]; where-from from the named guide)

| Req. level | Wand | Item ID | DPS (school) | Where from |
| --- | --- | --- | --- | --- |
| 5 | Lesser Magic Wand | 11287 | 11.3 Arcane | Enchanting, BoE [S17][S20] |
| 13 | Greater Magic Wand | 11288 | 17.5 Arcane | Enchanting, BoE [S17][S20] |
| ~13 (ilvl 18) | Deepblaze (Alliance) | 279896 | 18.5 Fire | Quest "Old Ironforge Incursion", Hall of Thanes (via MAL [S20]) |
| ~13 (ilvl 27) | Branding Rod | 5356 | 21.6 Fire | Barrens quest "Isha Awak" (via MAL [S20]) |
| 17 | Cookie's Stirring Rod | 5198 | 22.3 Arcane | Cookie, The Deadmines (via MAL [S20]) |
| ~22 (ilvl 29) | Gravestone Scepter | 7001 | 29.0 Shadow | Quest "Blackfathom Villainy" (starts 18), Blackfathom Deeps [S17] |
| 26 | Lesser Mystic Wand | 11289 | 25.4 Arcane | Enchanting (ID found; not in a Warlock guide) |
| ~26 (ilvl 38) | Dancing Flame (Horde) | 6806 | 31.1 Fire | Horde quest reward at 26, quest not named [S17] |
| 27 | Wand of Mana Concentration | 273043 | 31.2 Arcane | Arcanic Enigma, City of Dalaran (via MAL [S20]) |
| 30 | Necrotic Wand | 7708 | 33.2 Shadow | Azshuir the Sleepless, Scarlet Monastery (via MAL [S20]) |
| 37 | Twisted Nether Wand | 249144 | 34.0 Shadow | Enchanting, BoE (via MAL [S20]) |
| 39 | White Obsidian Wand | 274425 | 41.5 Arcane | Source not named [S17] |
| 43 | Dreambough Wand | 249234 | 39.2 Nature | Enchanting, BoE (via MAL [S20]) |
| 43 | Peacekeeper Wand | 274655 | 45.5 Shadow | Source not named [S17] |
| 49 | Lesser Eternal Wand | 249232 | 45.8 Arcane | Enchanting, BoE (via MAL [S20]) |
| ~51 (ilvl 63) | Wand of Biting Cold | 19108 | 64.0 Frost | Quest reward at 51 [S17] |
| 55 | Greater Eternal Wand | 249237 | 53.3 Arcane | Enchanting, BoE (via MAL [S20]) |
| 57 | Bonecreeper Stylus | 13938 | 62.6 Arcane | Pre-raid alternative (via MAL [S22]) |
| 58 | Ritssyn's Wand of Bad Mojo | 22408 | 63.9 Shadow | Baron Rivendare, Stratholme; pre-raid BiS (via MAL [S22]) |
| 60 | Torch of Light | 279246 | 76.8 Arcane | Enchanting, BoE (via MAL [S20]) |

Rows with "~" have no "Requires Level" in the tooltip; the level is the guide's. Many Forever-new items have IDs above
240000.

### Staves and other weapons by level (IDs and stats from [S7])

| Req. level | Item | Item ID | Key stats (Forever tooltip) | Where from |
| --- | --- | --- | --- | --- |
| ~7 | Makeshift Stormcaller (Horde) | 281274 | +4 spell power | Quest "Stormy Potential" (via MAL [S20]) |
| ~7 | Apprentice's Spellstaff (Alliance) | 248008 | +4 spell power | Quest "Rare Books" (via MAL [S20]) |
| ~13 | Darkwood Staff (Horde) | 3446 | +6 spell power | Quest "The Family Crypt" (via MAL [S20]) |
| ~13 | Oakthrush Staff (Alliance) | 15397 | +6 spell power | Quest "The Fragments Within" (via MAL [S20]) |
| ~16 | Staff of Orgrimmar (Horde) | 15444 | +18 spell power | Quest "Hidden Enemies", Ragefire Chasm (via MAL [S20]) |
| 17 | Emberstone Staff | 5201 | +24 spell power, +8 Sta | Captain Greenskin, Deadmines (via MAL [S20]) |
| 20-25 | **Staff of Soran'ruk** (Warlock only) | 15109 | +34 Fire and +34 Shadow damage, +14 Sta | Quest "The Orb of Soran'ruk" (1740) [S15][S13] |
| 20-25 | Orb of Soran'ruk (off-hand, Warlock only) | 6898 | +9 Fire/+9 Shadow, use: heal over 30 s | Same quest, alternative reward [S15] |
| 22 | Staff of the Shade | 2549 | +37 Shadow damage, +15 Sta | Very rare drop, Razorfen Kraul [S17] |
| 24 | Rod of the Sleepwalker | 1155 | +32 spell power | Twilight Lord Kelris, BFD (via MAL [S20]) |
| 27 | Hydrocane | 9452 | +36 spell power | Vicious Fallout, Gnomeregan (via MAL [S20]) |
| 28 | Spine of the Devourer | 273040 | +36 spell power, +14 Sta | Mana Devourer, City of Dalaran (via MAL [S20]) |
| 34 | Illusionary Rod | 7713 | +44 spell power, 1% crit | Arcanist Doan, Scarlet Monastery (via MAL [S20]) |
| 35 | Staff of Jordan | 873 | +60 spell power, 1.5% hit | Random world drop; "best leveling staff until 60" per Method (via MAL [S20]) |
| 35 | Greatstaff of the Necrokhans | 271803 | +48 spell power | Khan Jehn, Desolace (via MAL [S20]) |
| 43 | Zum'rah's Vexing Cane | 18082 | +54 spell power | Witch Doctor Zum'rah, Zul'Farrak (via MAL [S20]) |
| ~52 | Soul Harvester | 20536 | +73 Shadow damage, 1% hit | Quest "Trolls of a Feather" (8422), a Warlock class quest per [S9]; in Forever you get all three rewards [S13] |
| 57 | Blade of the New Moon (main-hand dagger) | 18372 | +88 Shadow damage | Immol'thar, Dire Maul; pre-raid BiS main hand (via MAL [S22]) |
| 57 | Headmaster's Charge | 13937 | +90 spell power | Darkmaster Gandling, Scholomance; pre-raid two-hander (via MAL [S22]) |
| 58 | Nanaya's Control Spire | 280023 | +72 spell power | Nanaya, Shaper's Terrace (via MAL [S20]) |

Warlock off-hands from class quests: Shard of the Green Flame 18762 (Inferno quest; **an off-hand on Forever**, +16 Fire,
+12 Sta [S7]), Tome of Sacrifice 18602 (Ritual of Doom quest; Warlock-only off-hand) [S7][S15].

---

## 4. Demons

| Demon | Level | Summon spell (ID) | Cost | How obtained | What it is for |
| --- | --- | --- | --- | --- | --- |
| Imp | 1 | Summon Imp (688) | mana only, **no Soul Shard** [S6] | Starting-zone quest at 1-4 [S13][S15] | Ranged Fire damage; Blood Pact (6307) gives the party Stamina. Falls behind after 10; Fire Demonology demon |
| Voidwalker | 10 | Summon Voidwalker (697) | Soul Shard [S6] | Class quest at 10 (three versions) [S13][S15] | Tank: Torment (3716) taunt, Sacrifice (7812, at 16) shield, Consume Shadows (17767) out-of-combat heal |
| Succubus | 20 | Summon Succubus (712) | Soul Shard [S6] | Class quest at 20, choose one [S13][S15] | Highest damage demon (Lash of Pain 7814), Seduction (6358, 26) controls a Humanoid; drain tanking demon |
| Incubus | 20 | **Summon Incubus (713), a separate spell** | Soul Shard [S6] | Its own class quest at 20 [S13][S15] | Same job as the Succubus; grimoires for one do not work on the other [S15] |
| Felhunter | 30 | Summon Felhunter (691) | Soul Shard [S6] | Class quest at 30 [S13][S15] | Devour Magic (19505) dispel, Spell Lock (19244, grimoire at 36) interrupt; PvP and caster dungeons |
| Infernal | 50 | Inferno (1122) | Infernal Stone (5565), 1 h cooldown, outdoors only [S6] | Quest per [S13][S15]; trainer per [S17] (conflict) | 5 min temporary demon with a 2 s stun on landing; must be Subjugated after control ends. Not needed for leveling |
| Doomguard | 60 | Ritual of Doom (18540) | Demonic Figurine (16583), caster + 4 party members, sacrifices a random participant, 1 h cooldown [S6] | Quest per [S13][S15]; trainer per [S17] (conflict) | Group ritual; the Doomguard must be subjugated at once. Bane of Doom kills may also summon one [S6] |
| Felguard | - | none | - | **Not in Forever** [S15] | - |

When to use which (beginner version): Imp until 10; Voidwalker 10 to 19 and for dangerous pulls; Succubus or Incubus from
20 for faster kills once you can handle threat, and for drain tanking; Felhunter against casters and in PvP [S17][S18][S14].
Bind pet Attack and Follow to easy keys; send the demon before you cast [S17].

Forever demon notes:

- Demons scale with your stats (via MAL [S4]); boss area damage hits demons for half (via MAL [S19]); "Stay" is replaced
  by "Move To" [S16].
- Demon trainers sell **Grimoires** (teach the demon that is out); starting-area demon trainers teach only Imp and
  Voidwalker abilities [S17][S15]. Undercity demon trainer: Martha Strain (Magic Quarter 85.8, 15.8); Brill: Gina Lang
  (61.6, 52.5); Deathknell: Kayla Smithe (30.9, 66.3) [S17].
- Pet spell first levels on [S6]: Blood Pact 4, Firebolt 1, Torment 10, Sacrifice 16, Consume Shadows 18, Lash of Pain 20,
  Seduction 26, Devour Magic 30, Lesser Invisibility 32, Spell Lock 36.
- Subjugate Demon (1098, level 30, Soul Shard) controls a demon up to level 45 at rank 1 [S6].

---

## 5. Soul Shards and shard bags

- **Item:** Soul Shard, item **6265**, binds on pickup [S7]. Shards do not stack [S14].
- **How to get them:** Drain Soul (1120, level 10). Forever tooltip: "Non-trivial targets damaged by Drain Soul have a
  chance to grant you a Soul Shard. Non-trivial targets killed by Drain Soul will always grant you a Soul shard" [S6]. The
  tick chance was "reduced significantly" before launch [S2] and grows after unsuccessful ticks [S14] (the deep dive said
  it grows until guaranteed, via MAL [S4]). Practical advice from all guides: start rank 1 Drain Soul as the monster is
  about to die [S16][S17][S18]. Shadowburn (talent) gives a shard if the target dies within 8 s; with Shadow and Flame 5/5
  it always refunds its shard [S6][S24].
- **What consumes a shard on Forever** (all from [S6] reagent lines): Summon Voidwalker, Summon Succubus, Summon Incubus,
  Summon Felhunter, Create Healthstone, Create Soulstone, Create Firestone, Create Spellstone, Ritual of Summoning,
  Shadowburn, Subjugate Demon, Soul Fire, and **Portal of Summoning (5 shards)**. Not: Summon Imp, Inferno (Infernal
  Stone), Ritual of Doom (Demonic Figurine), the two mounts. Decimation makes Soul Fire free under 35% health [S24]. The
  Dreadsteed ritual's Black Lodestone repairs cost 1 shard each; bring at least 25 [S15].
- **How many to carry:** guides say keep 2 to 3 spare [S16][S17] (single-guide-family advice); Destruction keeps at least
  2 before a pull (via MAL [S19]). No Forever source mentions a shard cap.
- **Reagent bag slot:** a soul bag can go in the dedicated reagent bag slot on Forever [S14][S17].
- **Reagent Economy** Legacy perk: "Your class abilities no longer require reagents purchaseable from vendors" [S6]
  (spell 1225503). Soul Shards are not vendor items, so they are not covered; whether it covers Infernal Stone and
  Demonic Figurine is not verified.

### Shard bags (Forever data [S7], Classic comparison [S10])

| Bag | Item ID | Slots on Forever (Classic) | How obtained |
| --- | --- | --- | --- |
| Small Soul Pouch | **22243** | **14** (12) | Reward of the level 20 Succubus/Incubus quests [S13][S15] |
| Box of Souls | **22244** | 16 (16) | Reward of the level 30 Felhunter quest (1795) [S13][S15] |
| Soul Pouch | **21340** | **24** (20) | Tailoring 215, Pattern: Soul Pouch 21358 [S7] |
| Felcloth Bag | **21341** | **32** (24) | Tailoring recipe 26086 (Felcloth x12, Enchanted Leather x6, Dark Rune x2, Ironweb Spider Silk x4) [S6]; where the pattern comes from on Forever is not verified |
| Core Felcloth Bag | **21342** | 28 (28) | Tailoring 300, Pattern: Core Felcloth Bag 21371 (needs Core Leather) [S7] |

Note the brief's IDs were shifted: 21340 is Soul Pouch (not Small Soul Pouch), 21341 Felcloth Bag, 21342 Core Felcloth Bag,
22243 Small Soul Pouch, 22244 Box of Souls; **21872 does not exist on Forever** [S7]. On Forever the Felcloth Bag (32) has
more slots than the Core Felcloth Bag (28) [S7].

---

## 6. Stones

All are conjured items that "disappear if logged out for more than 15 minutes" and cost one Soul Shard to create [S6].

### Healthstone (Create Healthstone, instant heal, 2 min item cooldown)

| Create spell rank (ID) | Level | Stone | Item ID | Heal on Forever tooltip | Item req. level | Variant item IDs (heal) |
| --- | --- | --- | --- | --- | --- | --- |
| 1 (6201) | 10 | Minor Healthstone | 5512 | 150 | - | 19004 (138), 19005 (150) |
| 2 (6202) | 22 | Lesser Healthstone | 5511 | 375 | 12 | 19006 (344), 19007 (375) |
| 3 (5699) | 34 | Healthstone | 5509 | 750 | 24 | 19008 (688), 19009 (750) |
| 4 (11729) | 46 | Greater Healthstone | 5510 | 1200 | 36 | 19010 (1100), 19011 (1200) |
| 5 (11730) | 58 | Major Healthstone | 9421 | 1800 | 48 | 19012 (1650), 19013 (1800) |

Sources: [S6][S7]. Classic Minor was 100 and Major 1200 [S10], so Forever already heals 50% more, and the 8 Dec hotfix adds
another 25% to all ranks [S1]; the tooltip numbers above do not yet show that (expect about 188 to 2250 in game, not
verified). The 19004-19013 "improved" items still exist; on Forever the odd-numbered one equals the base stone and the
even one is about 8% lower [S7]; there is no Improved Healthstone talent in the Forever trees [S24], so how those variants
are created is not verified. A Forever-only spell "Healthstone" (1326057, 2 min cooldown) exists [S6]. **Shared cooldown
with potions:** Warcraft Tavern says a Healthstone "doesn't share a cooldown with potions" [S16][S17] (unconfirmed, single
source family). Both show "(2 Min Cooldown)" [S7].

### Soulstone (Create Soulstone; item use has a 30 min cooldown)

| Create spell rank (ID) | Level | Stone | Item ID | Resurrect with |
| --- | --- | --- | --- | --- |
| 1 (693) | 18 | Minor Soulstone | 5232 | 400 health, 700 mana |
| 2 (20752) | 30 | Lesser Soulstone | 16892 | 750 / 1200 |
| 3 (20755) | 40 | Soulstone | 16893 | 1100 / 1700 |
| 4 (20756) | 50 | Greater Soulstone | 16895 | 1600 / 2200 |
| 5 (20757) | 60 | Major Soulstone | 16896 | 2200 / 2800 |

Sources: [S6][S7]. The buff spell is Soulstone Resurrection (20707, 3 s cast, 30 yd) [S6]. Buff duration on Forever is not
shown in the tooltip (Classic: 30 min; not verified on Forever). 1 Dec fix: Soulstone now works after a Priest's Spirit of
Redemption [S1].

### Firestone and Spellstone (weapon imbues)

How they work now: you create a conjured stone (BoP, Unique), then **use it**: "Use: Imbues your weapon with Fire/Shadow"
[S7]. That makes it a temporary weapon enchant (Blizzard: stacks with oils such as Wizard Oil, via MAL [S4]), not an
off-hand item and not a self-buff. Warcraft Tavern calls them "weapon oil, no longer an off-hand" [S16]. Cost: one Soul
Shard plus mana [S6]. Imbue duration is not shown in any source (gap).

| Create spell rank (ID) | Level | Stone | Item ID | Effect on weapon (Forever) |
| --- | --- | --- | --- | --- |
| Firestone 1 (6366) | 28 | Lesser Firestone | 1254 | +1% spell crit, Fire spells up to +10 |
| Firestone 2 (17951) | 36 | Firestone | 13699 | +1% spell crit, Fire up to +14 |
| Firestone 3 (17952) | 46 | Greater Firestone | 13700 | +2% spell crit, Fire up to +17 |
| Firestone 4 (17953) | 56 | Major Firestone | 13701 | +2% spell crit, Fire up to +21 |
| Spellstone 1 (2362) | 36 | Spellstone | 5522 | +1% spell haste, Shadow spells up to +14 |
| Spellstone 2 (17727) | 48 | Greater Spellstone | 13602 | +2% spell haste, Shadow up to +17 |
| Spellstone 3 (17728) | 60 | Major Spellstone | 13603 | +2% spell haste, Shadow up to +21 |

Sources: [S6][S7]. Classic Lesser Firestone was a held-in-off-hand item with a melee fire proc, and Classic Spellstone an
off-hand with an absorb [S10]. Leftover Classic spells 128 and 17730 (Spellstone absorb) still exist in the Forever data
[S6] but are not what the Forever stones do. Use: Firestone for Fire builds (Destruction, Fire Demonology), Spellstone for
Shadow builds (Affliction, Shadow Demonology) [S17][S19 via MAL].

---

## 7. Core spells, mana and DoTs

### Life Tap and mana

- Life Tap (1454, level 6, instant): rank 1 tooltip "Converts (30 + Spirit) Health into [(30 + Spirit) * 1] Mana"; top
  rank (11689, level 56) uses 430 + Spirit [S6]. Spirit raises it; Improved Life Tap +10/20% mana [S24].
- Warcraft Tavern gives slightly different numbers: "20 + your Spirit" at rank 1 and 424 + 1 per Spirit (1.2 with 2/2
  Improved Life Tap) at max rank, and says Life Tap does not count as spending mana, so Spirit regen is not paused [S16]
  (numbers conflict with [S6]; the regen note is single source).
- Mana tools: Life Tap between pulls and while moving; Drain Life (689) heals back (ranks 1 to 5 buffed 11 Dec [S1]);
  Siphon Life heals over time; Voidwalker Demonic Sacrifice (2% mana per 4 s) [S6]; Demonic Energies gives the demon the
  mana you Life Tap [S24]. Spirit sources: Human Spirit, Tailoring's camp Faction Banner [S16].
- **Dark Pact does not exist on Forever** (18220 not found [S6]; not in the talent trees [S24]).

### DoTs, curses and banes on Forever

- **Bane of Agony** (980, level 8; was Curse of Agony): damage builds up over 24 s; "Only one Bane per Warlock" [S6].
- **Bane of Doom** (603, level 60): 1742 Shadow after 1 min, 1 min cooldown, chance to summon a Doomguard if it kills,
  cannot be cast on players [S6].
- **Bane of Havoc** (1225228, Destruction 21-point talent, level 30 earliest): 15% of your damage on other targets also
  hits the target with the Bane; 5 min; one target [S6].
- **Corruption** (172, level 4): 2 s cast at rank 1, instant with Improved Corruption 5/5 [S6][S24]. A Forever spell ID
  1223963 ("Corruption", instant, level 60) exists and Method links Corruption to it [S6][S18]: possibly a talent override
  ID, not verified.
- **Immolate** (348, level 1) [S6]. **Siphon Life** (18265, talent, level 30) [S6].
- **Curse of the Elements** has new Forever IDs: 440892 (20), 1311676 (30), 1311677 (40), 1311680 (50); it reduces
  **all Magic** resistances and raises Magic damage taken 4/6/8/10% [S6][S11]. The Classic ID 1490 is gone [S6].
- **Curse of Shadow is removed** (17862 not found) [S6].
- Curse of Weakness (702, 4), Curse of Recklessness (704, 14; cursed enemies ignore Fear), Curse of Tongues (1714, 26),
  Curse of Exhaustion (18223, Affliction 16-point talent, 30% slow) [S6].
- **Wrack** (1316697, Affliction 31-point talent, level 40): 6 s channel, 60 Shadow per second at rank 1 tooltip; while
  channeling, your Siphon Life, Corruption and Bane of Agony on the target tick 100% faster [S6][S1].

### Other key spells (one line each)

Fear (5782, 8, 20 yd, one target), Drain Life (689, 14), Drain Soul (1120, 10), Drain Mana (5138, 24), Shadow Bolt (686, 1),
Health Funnel (755, 12; +25% on 8 Dec), Demon Skin (687, 1) then Demon Armor (706, 20), Soul Link (19028, Demonology
21-point talent, level 30), Ritual of Summoning (698, 20, Soul Shard, caster + 2 party members, out of combat) [S6].
Meeting Stones no longer summon, so Ritual of Summoning is the only player summon [S17][S18]. Portal of Summoning
(437169, 60, 5 shards, 2 min channel, 1 h cooldown, needs caster + 2; the portal then lets 2 members summon a target)
[S6] (this answers the MAL open question about what it does).

### Spells by level (rank 1; level and ID from [S6] unless noted)

| Level | Spell | Rank 1 ID | Note |
| --- | --- | --- | --- |
| 1 | Shadow Bolt | 686 | |
| 1 | Immolate | 348 | |
| 1 | Demon Skin | 687 | |
| 1 | Summon Imp | 688 | quest; no shard |
| 4 | Corruption | 172 | |
| 4 | Curse of Weakness | 702 | |
| 6 | Life Tap | 1454 | |
| 8 | Bane of Agony | 980 | was Curse of Agony |
| 8 | Fear | 5782 | |
| 10 | Create Healthstone | 6201 | shard |
| 10 | Drain Soul | 1120 | |
| 10 | Summon Voidwalker | 697 | quest; shard |
| 12 | Health Funnel | 755 | |
| 14 | Curse of Recklessness | 704 | |
| 14 | Drain Life | 689 | |
| 16 | Unending Breath | 5697 | |
| 18 | Create Soulstone | 693 | shard |
| 18 | Searing Pain | 5676 | |
| 20 | Curse of the Elements | 440892 | Forever ID |
| 20 | Demon Armor | 706 | |
| 20 | Rain of Fire | 5740 | |
| 20 | Ritual of Summoning | 698 | shard |
| 20 | Summon Succubus / Summon Incubus | 712 / 713 | quest; shard |
| 20 | Shadowburn | 17877 | Destruction talent (11 points); shard |
| 20 | Amplify Curse | 18288 | Affliction talent (11 points) |
| 20 | Demonic Sacrifice | 18788 | Demonology talent (11 points) |
| 22 | Eye of Kilrogg | 126 | |
| 24 | Drain Mana | 5138 | |
| 24 | Sense Demons | 5500 | |
| 25 | Conflagrate | 1293817 | Destruction talent (16 points); Forever ID |
| 25 | Curse of Exhaustion | 18223 | Affliction talent (16 points) |
| 25 | Fel Domination | 18708 | Demonology talent (16 points) |
| 26 | Curse of Tongues | 1714 | |
| 26 | Detect Invisibility | 132 | ranks 2970 (38), 11743 (50) |
| 28 | Banish | 710 | |
| 28 | Create Firestone | 6366 | shard; imbue |
| 30 | Hellfire | 1949 | |
| 30 | Subjugate Demon | 1098 | shard |
| 30 | Summon Felhunter | 691 | quest; shard |
| 30 | Siphon Life | 18265 | Affliction talent (21 points) |
| 30 | Soul Link | 19028 | Demonology talent (21 points) |
| 30 | Bane of Havoc | 1225228 | Destruction talent (21 points) |
| 32 | Shadow Ward | 6229 | |
| 36 | Create Spellstone | 2362 | shard; imbue |
| 40 | Howl of Terror | 5484 | |
| 40 | Summon Felsteed | 5784 | quest; mount |
| 40 | Wrack | 1316697 | Affliction talent (31 points) |
| 40 | Demonic Pact | 425464 | Demonology talent (31 points); ID from [S24] |
| 40 | Incinerate | 412758 | Destruction talent (31 points) |
| 42 | Death Coil | 6789 | |
| 48 | Soul Fire | 6353 | shard |
| 50 | Inferno | 1122 | Infernal Stone; quest or trainer (conflict) |
| 60 | Bane of Doom | 603 | |
| 60 | Ritual of Doom | 18540 | Demonic Figurine; quest or trainer (conflict) |
| 60 | Portal of Summoning | 437169 | 5 shards; new in Forever |
| 60 | Summon Dreadsteed | 23161 | quest; mount |

Talent levels are the earliest possible (points spent in that tree + 9) [S24]. Later-rank levels are in the MAL leveling
page (Endgame Tools data, via MAL [S11]); spot checks today match [S6] (e.g. Bane of Agony ranks 18/28/38/48/58,
Conflagrate rank 2 32, Incinerate ranks 50/60, Curse of the Elements 30/40/50). Endgame Tools also lists more ranks per
spell with their IDs in `raw/egt-spells-table.tsv` [S11].

---

## 8. Class quests (with quest IDs)

Quest IDs, side (A/H/both) and level are from Wowhead Forever [S8][S9]; givers, places and rewards from Conquest Capped
[S15] and Icy Veins [S13]. For `C_QuestLog.IsQuestFlaggedCompleted`, check the **final** quest of each chain (marked
**final**). "Org" = Orgrimmar version, "UC" = Undercity version.

### Level 1 to 4: Imp (reward Summon Imp)

| Race | Letter quest (ID) | Imp quest (ID, final) | Where |
| --- | --- | --- | --- |
| Human | Tainted Letter (3105), from Marshal McBride | The Stolen Tome (**1598**), Drusilla La Salle | Powers of the Void, Defias tent, Northshire 56.7, 44.0 |
| Gnome | Tainted Memorandum (3115), Sten Stoutarm | Beginnings (**1599**), Alamar Grimm, Anvilmar | 3 Feather Charms, Frostmane Novices |
| Orc | Tainted Parchment (3090), Gornek | Vile Familiars (**1485**), Ruzan | 6 Vile Familiar Heads, cave NE of Valley of Trials |
| Troll | Tainted Tablet (**98575**, new), Gornek | Vile Familiars (**1485**), Ruzan | Same as Orc |
| Undead | Tainted Scroll (3099), Shadow Priest Sarvis; tooltip says "speak to Maximillion in Deathknell" | Piercing the Veil (**1470**), Venya Marthand | 3 Rattlecage Skulls near Deathknell |

### Level 10: Voidwalker (reward Summon Voidwalker)

| Version | Quests (IDs) | Who can take it |
| --- | --- | --- |
| Stormwind | Gakin's Summons (1685, Remen Marcot, Goldshire) or The Slaughtered Lamb (1715, Lago Blackwrench, Ironforge, for Gnomes) > Surena Caledon (1688) > The Binding (**1689**, final) | Alliance |
| **Undercity** | Halgar's Summons (1478, Ageron Kargal, Brill 61.6, 52.6) > Creature of the Void (1473, Egalin's Grimoire, Perrine's Chest, Tirisfal 51.1, 67.6) > The Binding (**1471**, final, circle below Carendin Halgar, UC 86.4, 27.3) | Horde; Forever data lists it for **Orc and Undead only** [S15] |
| Orgrimmar | Gan'rul's Summons (1506, Ophek, Razor Hill) > Creature of the Void (1501, Tablet of Verga, Skull Rock) > The Binding (**1504**, final) | Horde, incl. Trolls; the hardest version at 10 [S15] |

### Level 20: Succubus or Incubus (reward the summon plus Small Soul Pouch)

| Version | Quests (IDs) |
| --- | --- |
| Alliance Succubus | Gakin's Summons (1717, level 20) > Devourer of Souls (1716, to Takar the Seer, Barrens) > Heartswood (1738, Ordil'Aran, Ashenvale) > The Binding (**1739**, final) |
| Alliance Incubus | (Devourer of Souls from Gakin, per [S15]) > What Is Love? (65602, Wooden Figurine, NW Ashenvale) > The Binding (**65603**, final) |
| **UC Succubus** | Devourer of Souls (1472, Carendin Halgar > Godrick Farsan, UC 85.0, 14.8) > Hearts of the Pure (1476: Dalin's Heart, Greymane Wall, Silverpine 46.0, 83.4; Corma's Heart, Wetlands 50.0, 12.0) > The Binding (**1474**, final). Orc and Undead only [S15] |
| **UC Incubus** | Devourer of Souls (1472) > Hearts of the Lovers (65593: Avelina Lilly, Ambermill, Silverpine 63.4, 65.4; Isaac Pearson, Ratchet 61.8, 38.4; both level 22, party loot) > The Binding (**65597**, final). **Open to all three Horde races incl. Trolls** [S15] |
| Org Succubus | Devourer of Souls (1507) > Blind Cazul (1508) > News of Dogran (1509, 1510) > Ken'zigla's Draught (1511) > Dogran's Captivity (1515) > Love's Gift (1512) > The Binding (**1513**, final). Orc and Undead only [S15] |
| Org Incubus | Love Hurts (65601, Cazul > Magar) > Wish You Were Here (65610, **level 27**, Withered Scarf, Fallen Sky Lake, Ashenvale) > The Binding (**65604**, final) |

### Level 20 to 25: The Orb of Soran'ruk (both factions)

The Orb of Soran'ruk (**1740**, level 25, from Doan Karhan, Barrens 49.2, 57.2): 3 Soran'ruk Fragments (Twilight Acolytes,
Blackfathom Deeps) and 1 Large Soran'ruk Fragment (Shadowfang Darksoul, Shadowfang Keep; immune to Shadow). Choose Staff of
Soran'ruk 15109 or Orb of Soran'ruk 6898 [S8][S15][S7].

### Level 30: Felhunter (reward Summon Felhunter plus Box of Souls)

| Faction | Quests (IDs) |
| --- | --- |
| Alliance | Seeking Strahad (1798, from Gakin) > Tome of the Cabal (1758, to Krom Stoutarm, Ironforge 74.2, 9.8) > Tome of the Cabal (1802, Moldy Tome + Tattered Manuscript) > Tome of the Cabal (1804, Reconstructed Tome + 3 Rods of Channeling) > The Binding (**1795**, final, both factions) |
| **Horde** | Seeking Strahad (**3001** from Carendin Halgar, UC; or 2996 from Gan'rul, Org) > Tome of the Cabal (1801, to Jorah Annison, UC 76.0, 37.6) > Tome of the Cabal (1803) > Tome of the Cabal (1805) > The Binding (**1795**, final) |

Pieces: Moldy Tome at a murloc camp, Hillsbrad 27.7, 72.8; Tattered Manuscript in a Damaged Chest, Splithoof Hold,
Thousand Needles 43.4, 32.7; 3 Rods of Channeling from Dragonmaw Shadowwarders/Bonewarders, Angerfang Encampment, Wetlands
(only while on the quest); binding at Strahad Farsan's tower, Ratchet 62.6, 35.2 [S15]. Horde Felhunter quests listed for
Orc and Undead only in the Forever data [S15] (unconfirmed for Trolls).

### Level 40: Felsteed (reward Summon Felsteed 5784 plus Apprentice Riding 33388)

Starter by city (from [S15]; IDs and sides agree with [S9]): Stormwind, Demisette Cloyce (4488, A); Ironforge, Briarthorn
(4487, A); Orgrimmar, Zevrost (3631, H); **Undercity, Kaal Soulreaper (4489, H)**. Then Summon Felsteed (**4490**, both,
final): talk to Strahad Farsan above Ratchet, no fight. Apprentice Riding is granted since 9 Nov; fixes on 8 Dec [S1].
Conquest Capped says the Felsteed and Dreadsteed are mounts with their own mount ID in the Mounts collection [S15]
(unconfirmed, single source).

### Level 50 to 55: Inferno (reward Inferno 1122 plus Shard of the Green Flame 18762)

What Niby Commands (7601, level 50, Niby the Almighty, Felwood 41.4, 44.8) > Flawless Fel Essence (7602, level 55, three
essences: Jaedenar Legionnaires, Legashi satyrs in Azshara, Felguard Sentries at the Dark Portal) > Kroshius' Infernal Core
(**7603**, level 55, final; level 55 elite, can be feared) [S8][S9][S15][S13]. **Conflict:** Warcraft Tavern's leveling
spell table still lists Inferno from "Class Trainers" at 50 [S17].

### Level 60: Ritual of Doom (reward Ritual of Doom 18540 plus Tome of Sacrifice 18602)

The Prison's Bindings (7581, 15 Satyr Blood, Dire Maul Warpwood Quarter) and The Prison's Casing (7582, 5 Tears of the
Hederine, Darkwhisper Gorge, Winterspring), both from Daio the Decrepit, Tainted Scar, Blasted Lands > Suppression
(**7583**, final; capture a Doomguard Commander with the Glowing Crystal Prison) [S8][S15][S13]. **Conflict:** Warcraft
Tavern lists Ritual of Doom from "Class Trainers" at 60 [S17].

### Level 60: Dreadsteed (reward Summon Dreadsteed 23161 plus Journeyman Riding 33391)

Mor'zul Bloodbringer (7562, level 58; starters Spackle Thornberry SW, Jubahl Corpseseeker IF, Kurgul Org, **Martha Strain
UC** per [S15]) > Rage of Blood (7563, 30 Raging Beast's Blood, Winterspring) > Wildeyes (7564) > Gorzeeki's materials: Bell
of Dethmoora (7626, 10 Elixir of Shadow Power), Wheel of the Black March (7627, 6 Large Brilliant Shard + 25 Dark Iron
Ore), Doomsday Candle (7628, 35 Black Dragonscale), Arcanite (7630, 3 Arcanite Bar) > Lord Banehollow (7623) > Ulathek the
Traitor (7624) > Xorothian Stardust (7625) > Imp Delivery (7629, Scholomance) > Dreadsteed of Xoroth (**7631**, final, five
players, Dire Maul West) [S8][S9][S15][S13]. Journeyman Riding granted since 25 Nov; earlier finishers ask Zevrost or Ursula
Deline [S1].

### Optional Warlock quests (from [S13])

A Noble Brew (Alliance, 25, Dread Mage Hat), Enchanted Gold Bloodrobe chain (31, Menara Voidrender, Ratchet; 1796 is a
step), The Orb of Orahil (35), An Imp's Request > The Wrong Stuff > Trolls of a Feather (8422, level 52, Sunken Temple;
reward Soul Harvester 20536, Abyss Shard 20534, Robes of Servitude 20530, all three in Forever), Harnessing Shadows (54,
Royal Seal of Eldre'Thalas 18467). Quest IDs other than 1796 and 8422 not verified.

### Forsaken (Undercity / Tirisfal) route, in order

Tainted Scroll 3099 > Piercing the Veil 1470 (Imp, Deathknell) > at 10 Halgar's Summons 1478 (Brill) > Creature of the Void
1473 > The Binding 1471 (Voidwalker) > at 20 Devourer of Souls 1472 > either Hearts of the Pure 1476 > The Binding 1474
(Succubus) or Hearts of the Lovers 65593 > The Binding 65597 (Incubus) > The Orb of Soran'ruk 1740 (BFD + SFK) > at 30
Seeking Strahad 3001 > Tome of the Cabal 1801 > 1803 > 1805 > The Binding 1795 (Felhunter) > at 40 Summon Felsteed 4489 >
4490 > 50 Inferno chain 7601-7603 > 60 Ritual of Doom 7581/7582/7583 and Dreadsteed 7562...7631.

### Troll caveats

Trolls get Tainted Tablet (98575) and share the Orc Imp quest. Per Conquest Capped, the Forever data offers Trolls only the
**Orgrimmar Voidwalker** chain and the **Undercity Incubus** chain; the Undercity Voidwalker, both Horde Succubus chains and
the Horde Felhunter chain are listed for Orc and Undead only [S15] (unconfirmed in game; Icy Veins does not mention it
[S13]). If true, a Troll would have no Felhunter quest; treat as an open question.

---

## 9. Races and leveling

| Faction | Warlock races | Starting area | First Warlock trainer (coords) |
| --- | --- | --- | --- |
| Alliance | Human | Northshire, Elwynn Forest | Drusilla La Salle (49.9, 42.7) |
| Alliance | Gnome | Coldridge Valley, Dun Morogh | Alamar Grimm (28.6, 66.2) |
| Horde | Orc | Valley of Trials, Durotar | Nartok (40.6, 68.4) |
| Horde | Troll (new for Warlock) | Valley of Trials, Durotar | Nartok |
| Horde | Undead (Forsaken) | Deathknell, Tirisfal Glades | Maximillion (31.0, 66.2) |

Trainers from Warcraft Tavern (via MAL [S17]); Trolls start in the Valley of Trials [S15]. Skyborne and Dwarves cannot be
Warlocks (via MAL [S5]). Other Horde Warlock trainers: Brill (Rupert Boch 61.6, 52.5; also Ageron Kargal, quest giver),
Undercity Magic Quarter (Kaal Soulreaper 86.0, 15.6, Luther Pickman, Richard Kerwin), Orgrimmar Cleft of Shadow (Grol'dar,
Mirket, Zevrost), Razor Hill (Dhugru Gorelust), Stonard (Kartosh) (via MAL [S17]).

### Racials that matter to a Warlock (Forever tooltips [S6])

| Race | Racial (spell ID) | Effect |
| --- | --- | --- |
| Undead | Will of the Forsaken (7744) | Removes Charm, Fear, Sleep; 2 min cooldown |
| Undead | Cannibalize (20577) | 7% health and **7% mana** every 2 s for 10 s from a Humanoid/Undead corpse; 2 min |
| Undead | Touch of the Grave (1260189) | 20% chance on spells/attacks to drain health, up to 4% of max health; 15 s internal cooldown |
| Human | Will to Survive (1259718) | Removes stuns; 3 min. Also Ruthless 1% crit and The Human Spirit +10% Spirit [S2] |
| Gnome | Eureka! (1259821, Warlock version) | Non-periodic damage -10% mana cost, +10% damage for 8 s; 2 min. Does nothing for DoTs |
| Gnome | Expansive Mind (20591), Escape Artist (20589) | +5% max mana; escape snares |
| Orc | Blood Fury (20572) | +10% attack and spell power 15 s; 2 min |
| Orc | Command (21563) | Warlock and Hunter pet damage +5% |
| Orc | Shatter Curse (1299026) | Removes Curses and Banes, -5% Magic damage taken 8 s; 3 min. Hardiness (20573) -20% stun duration |
| Troll | Berserking (20554) | +10% casting and attack speed 15 s; 3 min |
| Troll | Rapid Regeneration (1260270) | Channel: 50% of max health over 6 s; 3 min |
| Troll | Regeneration (20555), Beast Slaying (20557) | +20% health regen, 20% in combat; +5% vs Beasts |

Guide views: all races are close; Method ranks Human first, Orc next, Undead and Gnome, then Troll, and calls Undead "a
great leveling choice" (Cannibalize mana, Touch of the Grave) [S18]; Orc best for Demonology (Command), Undead the Horde
PvP pick (via MAL [S19][S23]).

### Leveling as a Forsaken (zones and dungeons)

Zones by recommended minimum level (Warcraft Tavern, no faction split; Horde labels for the first zones are MAL's own, via
MAL [S21]): 1 Tirisfal Glades; 10 Silverpine Forest, The Barrens; 15 Stonetalon Mountains; 18 Ashenvale; 20 Hillsbrad
Foothills, Wetlands; 25 Thousand Needles; 30 Alterac, Arathi, Desolace, Stranglethorn; 35 Badlands, Dustwallow, Feralas,
Riverglades, Swamp of Sorrows; 40 Shen'dralas, Tanaris, Hinterlands; 43 Searing Gorge; 45 Azshara, Felwood, Blasted Lands;
48 Un'Goro; 50 Burning Steppes, Western Plaguelands; 53 Winterspring, Eastern Plaguelands; 55 Silithus, Deadwind Pass; 60
Mount Hyjal. Tirisfal dungeons: Ruins of Lordaeron 15-22 (new), Scarlet Graveyard 30-38, Library 33-41, Armory 36-44,
Cathedral 38-46; Shadowfang Keep 20-30 (Silverpine) (via MAL [S21]).

The class quests set much of the Forsaken route: Silverpine (Dalin's Heart or Avelina's Heart), Wetlands (Corma's Heart,
Rods of Channeling), Ratchet (Isaac's Heart, Strahad), Hillsbrad (Moldy Tome), Thousand Needles (Tattered Manuscript),
Blackfathom Deeps and Shadowfang Keep (Soran'ruk) [S15]. Since 9 Dec the Warchief's Blessing world buff reaches players in
Undercity too [S1].

---

## 10. Consumables for a Warlock

1. **Healthstone first.** Make one as soon as you have a shard and keep it; it is a free emergency heal (2 min) [S17][S7],
   and per Warcraft Tavern separate from the potion cooldown [S16] (single source). Hand them out in groups.
2. **Food over drink while leveling:** Life Tap turns health into mana, so eat after a Life Tap rather than drinking
   (via MAL [S17]); Method: drain tanking means "you only need food in your bags" [S18]. Undead can Cannibalize for both.
3. **Well Fed** from cooked food gives +5% XP from kills on Forever [S17].
4. **Potions:** healing and mana potions share a 2 min cooldown [S7]. Bandages after Life Tap [S14].
5. **Forever change (1 Dec):** food, bandages and healing potions heal 25% more; drinks restore 25% more mana [S1]. Tooltip
   amounts below are Forever values read on 2026-12-12 [S26][S7].

| Type | Req. level: item (ID) |
| --- | --- |
| Water | 1 Refreshing Spring Water (159, 191 mana); 5 Ice Cold Milk (1179); 15 Melon Juice (1205); 25 Sweet Nectar (1708); 35 Moonberry Juice (1645); 45 Morning Glory Dew (8766) |
| Bread | 1 Tough Hunk of Bread (4540, 73 health); 5 Freshly Baked Bread (4541); 15 Moist Cornbread (4542); 25 Mulgore Spice Bread (4544); 35 Soft Banana Bread (4601); 45 Homemade Cherry Pie (8950) |
| Bandages (First Aid) | 1 Linen (1251, 84); 20 Heavy Linen (2581); 50 Wool (3530); 75 Heavy Wool (3531); 100 Silk (6450); 125 Heavy Silk (6451); 150 Mageweave (8544); 175 Heavy Mageweave (8545); 200 Runecloth (14529); 225 Heavy Runecloth (14530) |
| Healing potion | 1 Minor (118); 3 Lesser (858); 12 Healing (929); 21 Greater (1710); 35 Superior (3928); 45 Major (13446) |
| Mana potion | 5 Minor (2455); 14 Lesser (3385); 22 Mana (3827); 31 Greater (6149); 41 Superior (13443); 49 Major (13444) |
| Elixirs [S17 names; S7 data] | 25 Lesser Arcane Elixir (250342, +15 spell damage 30 min); 25 Lesser Mageblood Elixir (250340, 6 mp5); 37 Arcane Elixir (9155, +20); 40 Elixir of Shadow Power (9264, +40 Shadow); 40 Mageblood Elixir (20007, 12 mp5, 1 h); 47 Greater Arcane Elixir (13454, +35, 1 h) |
| Weapon oil | 40 Wizard Oil (20750, +24 spell power, 30 min); 45 Brilliant Wizard Oil (20749, +36 and 1% crit). Stacks with Firestone/Spellstone per Blizzard (via MAL [S4]) |

Item 4596 is "Minor Discolored Healing Potion" with a backlash on Forever; do not rank it as a normal potion [S26].
Vendor food also exists in meat, cheese, fruit, fungus and fish lines at the same levels [S26].

---

## 11. Notes for the addon (facts that affect code)

- Spell IDs change per rank (e.g. Bane of Agony 980, 1014, 6217, 11711, 11712, 11713) [S6]. Match by spell name or keep
  full rank lists; `raw/egt-spells-table.tsv` has the rank IDs [S11]. Talents may use override IDs (Corruption 1223963
  seen) [S6][S18].
- Final quest IDs to test with `C_QuestLog.IsQuestFlaggedCompleted`: Imp 1598/1599/1485/1470; Voidwalker 1689/1471/1504;
  Succubus 1739/1474/1513; Incubus 65603/65597/65604; Orb 1740; Felhunter 1795; Felsteed 4490; Inferno 7603; Ritual of
  Doom 7583; Dreadsteed 7631. Spell knowledge is the stronger check for demons (IsSpellKnown 688/697/712/713/691/1122/
  18540). Mounts may live in the mount journal rather than the spellbook [S15] (not verified).
- Soul Shard count: item 6265 across bags including the reagent bag slot [S7][S14][S17].
- Stones: Healthstone item IDs 5512, 5511, 5509, 5510, 9421 plus 19004-19013; Soulstone 5232, 16892, 16893, 16895, 16896;
  Firestone 1254, 13699, 13700, 13701; Spellstone 5522, 13602, 13603 [S7].
- Known Cooldown Manager issues at launch: Healthstone cooldown and Bane/Curse tracking after retargeting [S2].

---

## Conflicts (kept, not decided)

1. **Inferno and Ritual of Doom: quest or trainer?** Conquest Capped [S15] and Icy Veins [S13] give quest chains whose
   final quests teach them (7603, 7583); Wowhead Forever has those quests filed under Classes > Warlock [S9]. Warcraft
   Tavern's leveling spell table lists both from "Class Trainers" [S17]. Now two guides plus game data against one;
   still not seen in game.
2. **Life Tap numbers:** Wowhead tooltip says (30 + Spirit) at rank 1 and (430 + Spirit) at rank 6 [S6]; Warcraft Tavern
   says 20 + Spirit and 424 + Spirit [S16].
3. **Shard of the Green Flame:** an off-hand item on Forever [S7]; Conquest Capped calls it a trinket [S15].
4. **Touch of the Grave:** 20% chance on the Forever tooltip [S6]; Warcraft Tavern says 30% [S16].
5. **Firestone/Spellstone wording:** "Imbues your weapon" [S7] and imbue per Blizzard (via MAL [S4]); Warcraft Tavern calls
   them "weapon oil" [S16]. Same mechanic, different word.
6. **Wrack text in guides:** Icy Veins' leveling guide (16 Nov) still says Wrack adds 10% to your DoTs [S14]; the 10 Nov
   hotfix and the Forever tooltip say DoTs tick 100% faster instead [S1][S6].
7. **Healthstone heal:** tooltips show 150 to 1800 [S7], but the 8 Dec hotfix added 25% to all ranks [S1]; in-game values
   should be higher than the tooltip data.
8. **Troll access** to the Undercity Voidwalker, Horde Succubus and Felhunter chains: Conquest Capped says Orc and Undead
   only [S15]; Icy Veins and Warcraft Tavern do not restrict by race [S13][S17].
9. **Alliance Felhunter starter:** Wowhead lists Seeking Strahad 1798 as Alliance [S9] and Icy Veins says Gakin gives it
   [S13]; Conquest Capped's step 1 says 1798 is from "your capital trainer" for everyone, with 2996/3001 for Horde [S15]
   (minor).
10. **Grim Reach:** removed per the deep dive (via MAL [S4]) but present in all talent data [S24][S12] and in the 16 Oct dev
    notes as Malediction's replacement [S2]. Treat as in the game.
11. **Brief vs data:** the brief's bag IDs (21340 Small Soul Pouch, 21341 Soul Pouch, 21342 Felcloth Bag, 21872 Core
    Felcloth Bag, 22243 Box of Souls) do not match Forever data; correct mapping in section 5 [S7].

## Gaps (not verified)

1. Firestone and Spellstone **imbue duration**, and whether the imbue can be applied to an off-hand or only the main hand.
2. **Soulstone buff duration** on Forever (tooltip silent).
3. Whether **Healthstone shares a cooldown with potions** (only Warcraft Tavern says no).
4. In-game Healthstone values after the 8 Dec +25%; how the 19004-19013 variant stones are created without an Improved
   Healthstone talent.
5. **Soul Shard cap** or limit: no source mentions one.
6. Where the **Felcloth Bag** pattern comes from on Forever; whether Core Felcloth Bag is obtainable (Core Leather source).
7. Vendors for **Infernal Stone** (5565) and **Demonic Figurine** (16583), and whether Reagent Economy removes them.
8. Quest IDs for A Noble Brew, The Orb of Orahil, An Imp's Request, The Wrong Stuff, Harnessing Shadows; whether the
   Alliance Incubus chain starts with Devourer of Souls 1716 or another quest.
9. Whether Trolls really cannot take the Horde Felhunter chain (would leave Trolls without a Felhunter).
10. Felsteed/Dreadsteed as mount journal entries vs spells (affects IsSpellKnown checks).
11. Corruption 1223963: what triggers this ID.
12. Total training cost for a Warlock (206 to 207 gold minus "expected Grimoire costs"; no figure) [S2].
13. Wand and staff "where from" lines tagged (via MAL [S20]) were not re-checked against Method's 10 Dec version.
