# Ozzy's Addon v0.1.0: survey of other Warlock addons

Survey done 2026-12-12 (CT) before any Ozzy's Addon code exists. Target client: WoW Forever 1.60.1.71346, Interface
16001, `WOW_PROJECT_ID` 18 (`omaforge clients` on this machine reports 1.60.1.71346 / 16001). Ideas only. No code was
copied from any addon. Where we read another addon's source, it was only to see which game API it calls.

Method:

- `omaforge search -c forever --json -n 30` for: warlock, shard, "soul shard", demon, soulstone, healthstone, dot,
  pet, necrosis, "life tap", summoning, imp, voidwalker, curse. That gave 582 unique results across CurseForge,
  WoWInterface and GitHub; about 230 are Warlock-related. GitHub search inside omaforge hit its rate limit for curse,
  imp, summoning and voidwalker (reset 20:49 CST), so GitHub coverage is partial. omaforge gives provider, id, name,
  author, summary, URL, downloads, last file date, categories and a Forever-compatible flag. Most WoWInterface hits are
  old retail addons that only matched by name.
- The CurseForge pages of about 45 addons (features, License field, last update), read through
  `https://www.curseforge.com/projects/<id>`, which redirects to the slug.
- GitHub source or docs of 13 addons (SoulShardForever, Warlock HUD, Dyre's Debuff Tracker, Warlock Tools Forever,
  CKNOEP Necrosis, Necrosis OG, Lockeye, Does It Die, EverAuras, WicksDemonsAndThings, warlock-forever,
  fortexorcist_forever, ShadowCount). We only grepped READMEs and docs, and listed which API names they call.
- Blizzard's own API docs for Forever: `Gethe/wow-ui-source`, branch `forever`, commit `733304d` "1.60.1 (71346)"
  (2026-12-09), folder `Interface/AddOns/Blizzard_APIDocumentationGenerated/` (sparse clone, read 2026-12-12).
- Blizzard's Forever Warlock deep dive (S1) for what changed in the class.
- Family notes: Gunnar's `research/ADDON-SURVEY.md` and `docs/API-CHECK.md`, Moonhoof's `research/ADDON-SURVEY.md`.

Nothing here was tested in game. "Verify" marks what needs a test in the live client. "n/v" = not verified.

## 0. Forever Warlock changes that matter for an addon

From Blizzard's deep dive (S1, dated October 7, beta; may have changed since):

- **Drain Soul: each tick has a chance to give a Soul Shard**, and the chance rises after each failed tick until it is
  certain. Shards no longer come only from the killing blow. So a "shard gained" notice works from the bag count during
  a Drain Soul channel, with no combat log.
- **Banes:** Curse of Agony and Curse of Doom are now Banes (Bane of Agony, Bane of Doom). One Bane per Warlock per
  target, and a Bane and a Curse can sit on the same target. Bane of Havoc is a new Destruction talent. Curse of
  Shadows is gone; Curse of the Elements covers all magic.
- **Wrack:** new 31-point Affliction talent, a channel. Nightfall now also procs from Drain Soul and Wrack.
- **Firestone and Spellstone** are now weapon imbues that stack with oils.
- **Life Tap** scales with Spirit.
- **Shards saved or refunded:** Decimation can make Soul Fire free; Shadow and Flame lets Shadowburn refund a shard.
- **Demons** scale with the Warlock's stats. Demonic Sacrifice lasts 2 hours. Grimoires (demon spell books bought from
  the demon trainer) exist on Forever; at least eight addons track them.

## 1. Forever results (omaforge)

All CurseForge rows below are marked Forever-compatible by omaforge. Downloads are totals as omaforge shows them.
"Updated" is the last file date. Licence is the CurseForge sidebar value, or the GitHub LICENSE file, as read on
2026-12-12. "ARR" = All Rights Reserved (ideas only, never code).

### Soul Shard managers and counters

| Addon | Source | Downloads | Updated | What it is | Licence |
|---|---|---|---|---|---|
| SoulSort - Easy Soul Shard Management | curseforge:336356 | 159k | 2026-11-27 | Sorts shards to the end of your bags, max shard count, counter on the bag bar. Deletes "1 Soul Shard per execution" from a slash command you put in a macro (S10) | GPLv3 |
| Soul Shards Forever (SSF) | curseforge:1715240, github msromike/SoulShardForever | 76k | 2026-11-20 | Shard cap; count on the bag bar with colour states and a low mark; moves loose shards into the soul bag; makes Life Tap / Drain Soul / Bane of Agony macros; waits until you learn Drain Soul. "The game lets an addon destroy one item per keypress." Delete key, `/ssf delete` macro line, `/click SSFDelete`, or a button. Works in combat since v1.16 (S11) | MIT |
| SoulShard Auto Deleter | curseforge:1737296 | 19k | 2026-12-08 | Set a cap; extra shards "are deleted as you press keys or click the game world", one per input, never in combat, never with an item on the cursor (S12) | ARR |
| Shard Grid | curseforge:1706399 | 10k | 2026-11-18 | Bag-style grid of shards (orange in normal bags, red over the keep amount), low-shard alert, summon queue from whispers, soulstone tracker, healthstone to trade. Deletes one at a time "as you play or when you click the grid" (S13) | MIT |
| Delete Soul Shard | curseforge:626561 | 9k | 2026-12-09 | `/dss`, one shard per run. Lists Forever, Era, TBC (S14) | unclear: sidebar ARR, text "No License" |
| ShardSource | curseforge:1702078 | 6k | 2026-12-07 | Records where each shard came from, kill history (S15) | CC BY-NC-SA 4.0 |
| SoulWarden | curseforge (slug soulwarden) | under 1k | 2026-10-14 | Cap 0 to 40 (default 10); hotkey or macro deletes one shard per press "because the game only lets addons delete items when you press a key or click"; never from the soul bag; minimap badge (S16) | ARR |
| WarlockQoL | curseforge:1794038 | under 1k | 2026-11-29 | Shard cap with colours and a sound; keeps extras when you have no Healthstone; never deletes in combat; best-Healthstone button; demon bar when the pet is gone; Ritual of Summoning announce. Button changes wait until after combat (S17) | MIT |
| Soul Journal | curseforge:1754433 | under 1k | 2026-10-20 | Ledger of each trapped soul (name, level, type, zone, spell). No combat log, so it reads the target before and after, and falls back to the XP message; gets "Lost Soul" with level "??" in instances (S18) | MIT |
| Soul Shard Tracker, ShardYou, EzShards, IncoreShards, SoulShardCapper, XNShards, ShardKeeper, ShardTrimmer, Shard Limit, Mali Shards, Meio Shards, Soul Shard Cap, Soul Shard Harvester, Shard Deleter, ShardEater, S.H.A.R.T., PBS: SoulShardBroker, LauShards & Ammo Counter, and about 10 more | various | under 3k each | Sep to Dec 2026 | Counters and cappers. Every deleter that explains itself deletes one shard per key press or click | n/v |

### Stones: Healthstone, Soulstone, Spellstone, Firestone

| Addon | Source | Downloads | Updated | What it is | Licence |
|---|---|---|---|---|---|
| Auto Potion | curseforge:312940 | 1.3M | 2026-12-09 | Generic: one macro uses your best Healthstone or potion (all classes) | n/v |
| Soulstone Reminder | curseforge:1447972 | 21k | 2026-12-09 | Soulstone reminder on ready check, banner or alarm, priority healer, tank, DPS (S19) | ARR |
| Sentinel Hunter Tools | curseforge:1448237 | 157k | 2026-12-11 | "Smart Soulstone" targets healers or priority members; demon missing, dead, passive, low health alerts (S20). Doesn't say how it retargets a secure button | ARR |
| Water Dispenser | curseforge:1531217 | 12k | 2026-12-11 | Fills an open trade with water, food or Healthstones by rank for the other player's level; one click conjures and places; trades also fill with no press; never touches bags in combat (S21) | MIT |
| SSUp! | curseforge:1715915 | 3k | 2026-12-10 | Soulstone button (click to create or apply, modifiers, recipient menu), raid priority list and warlock order, timers, "last seen" during boss fights because "Forever restricts access to player buffs during encounters"; sync between users (S22) | ARR |
| Simple SoulStone Tracker Forever | curseforge:1827854 | under 1k | 2026-12-01 | Timer for your active Soulstone buff, bag count, cooldown swipe, click to craft or apply (S23) | "Creative Commons 4.0" (variant not given) |
| Soulstone Tracker | curseforge:1849391 | under 1k | 2026-12-04 | Bar per active soulstone, alerts at 5 min, 1 min and expiry; reminder when your stone is ready and unused (S24) | MIT |
| Healthstone Auto | curseforge:1737343 | under 1k | 2026-10-10 | Same key creates a stone, opens trade, places it, accepts. Page headline says one press; details say "Each step still needs another button press" (S25) | ARR |
| ForeverStones | curseforge:1712736 | under 1k | 2026-10-16 | Healthstone queue; opens trade and places the stone; player confirms (S26) | ARR |
| StoneWatch, Need Healthstone | curseforge:1742647 / 1862851 | under 1k | Oct / Dec 2026 | After combat, lists who used a Healthstone (tanks for Need Healthstone), from Blizzard's Damage Meter; click opens trade (S27) | MIT / ARR |
| Soulwright, Warlock Bar, Compact Shards & Stones, Big Soulstone Reminder, Glowing Soulstone Reminder, Party Buff Tracker, Forever Healthstone, Stone Dispenser, Auto Healthstone Trader | various | under 1k each | Oct to Dec 2026 | Stone buttons, reminders and trade helpers | n/v |

### Warlock all-in-ones and Necrosis-style spheres

| Addon | Source | Downloads | Updated | What it is | Licence |
|---|---|---|---|---|---|
| Necrosis all version | curseforge:482612, github CKNOEP/Necrosis | 855k | 2026-11-23 | The classic Necrosis sphere for Retail, Forever, MoP, Classic. Right-click the sphere deletes shards over a limit. Author says the Forever port still has "remaining problems". Source uses `issecretvalue`, Blizzard AuraContainer, duration objects, and still contains combat-log and `UnitAura` code paths (S28) | unclear: CurseForge MIT, repo has no LICENSE and GPL-style copyright text (original Necrosis is GPLv2) |
| Warlock Kit | curseforge:1743709 | 83k | 2026-12-12 | Shard orb with counter and optional deletion "one per key press, cast or click, in combat too"; buttons for stones, curses, demons, armor, buffs; layout editor; DoT and proc timers; cast bar ticks; raid assignments with sync; summon queue; trade Healthstone button (S29) | ARR |
| Warlock HUD | curseforge:1727219, github data-lock/warlock_hud | 74k | 2026-12-08 | Target DoT row, cooldowns, procs, shards, multi-target DoT window (16 view-only rows from nameplates), lethal-DoT estimate, ready check, summon queue, healthstone trade log. "Do not scan target auras in Lua during combat" (S30) | Apache-2.0 |
| Warlock Tools Forever | curseforge:1747892, github Dyres-Addons/WarlockToolsForever | 37k | 2026-12-11 | Shard deletion and counter, stone bar, macros, trade helpers, announcements; DoTs come from Dyre's Debuff Tracker (S31) | MIT |
| Foreverything Warlock | curseforge:1746199 | 30k | 2026-12-11 | Shard cap, missing-buff bar, summon queue from chat keywords, wand and CC timers, macros, Grimoire filter. States: items can't be destroyed from timers; "addon chat sends need a player keypress", so announces go through a macro (S32) | ARR |
| Warlock All-in-One | curseforge:1749853 | 19k | 2026-12-12 | 11 modules: DoTs via the game's own aura widgets, procs, mana and 5 s rule, channel ticks, secure action kit with best-rank buttons, shards, Grimoire. Bundles Apache code from Warlock HUD and MIT code from Does It Die (S33) | MIT |
| Necrosis OG: Warlock Sphere | curseforge:1818680, github reckhou/Necrosis-OG | 11k | 2026-12-12 | Necrosis remake: 1-click stones, shard auto-delete, clickable DoT timers built on Blizzard AuraContainer, "Smart Rotation" (Forever only) (S34) | GPLv2 |
| Necrosis Reforged | curseforge:1799011 | 6k | 2026-12-09 | Necrosis for Forever: shards, spell and demon menus, DoTs on up to 3 enemies via nameplates, Soulstone alerts, summon tools (S35) | GPLv2 |
| DemoForever | curseforge:1714666 | 7k | 2026-12-11 | Macros, shards, Nightfall, DoTs, levelling guide. FR/EN | n/v |
| Ellipsis - Warlock Utility | curseforge:1814026 | 2k | 2026-12-07 | Necrosis-style ring: shard count (click deletes one), Healthstone (right-click offers it), soulstone with a pinned target, stone, demon, curse menus by best rank; who needs Unending Breath; Nightfall and Decimation alerts; summon queue ("1" in whisper); raid curse, Banish, Spell Lock assignment (S36) | MIT |
| Felbound, Lockbox, Warlock Desk, BV Addon Suite, FelKit, MyGrimoire, Zalamander Grimoire, Warlock Forever, Emberwell Forever, Warlock Twilight, xeR's Forever Warlock, Pentacle, Dark Ledger, Forever Lock, Warlock Suite, Warlock Upkeep!, Warlockin', and more | various | under 2k each | Oct to Dec 2026 | Smaller all-in-ones with the same parts: shard orb, stone buttons, demon buttons, reminders, DoT timers, summon queue | n/v |
| WicksDemonsAndThings | github Wicks-mods/WicksDemonsAndThings (curseforge 1724608) | n/v | 2026-11-21 | Soul bar, pet bar, shard counter. Nothing in combat by design: "aura queries throw. So this is a loadout kit, not a combat tracker" (S37) | MIT, but name and branding excluded (TRADEMARK.md) |
| warlock-forever | github tripleninemediastudios/warlock-forever | n/v | 2026-12-12 | Shard trim on a Drain Soul press, one-button stones, pet buttons that follow your demon, Nightfall alert (S38) | MIT |
| fortexorcist_forever | github Gevil/fortexorcist_forever | n/v | 2026-12-08 | ForteXorcist rebuild: cooldown bar, spell timers, splash alerts. "COMBAT_LOG_EVENT_UNFILTERED is not used anywhere"; predicts from own casts, corrects when values become readable; "a secret read never overwrites state the addon already" has (S39) | GPL-3.0 |
| MaxDps Warlock, Forever WarlockDPS, Warlock One Button, Outplayed Combat: Warlock, ForeverRotation | various | 7.4M (MaxDps) / small | Nov to Dec 2026 | Rotation advice or one-button rotations | n/v |

### DoT trackers

| Addon | Source | Downloads | Updated | What it is | Licence |
|---|---|---|---|---|---|
| Does It Die | curseforge:1709161, github swirllyman/DoesItDie | 1.16M | 2026-12-09 | Marks the damage your DoTs still have left on the target's health bar; skull when they'll kill. "Never computes 'will it die' itself. It feeds secret values straight into StatusBar widgets." DoT damage from spell descriptions plus `UNIT_COMBAT` ticks, whose amounts became secret in combat in 2026-11 (S40) | MIT |
| Dyre's Debuff Tracker | curseforge:1777574, github Dyres-Addons/DyresDebuffTracker | 72k | 2026-12-11 | DoT and CC timers per mob, "damage to come" (an estimate on Forever, "the combat log is closed to AddOns"), DIES skull, nameplate dots and arcs. Needs Dyre's Toolkit (S41) | MIT |
| EverAuras | curseforge:1710578, github Hackblarvest/EverAuras | 40k | 2026-12-11 | WeakAuras-style fork: "It never reads the secret data; it hands the display to the game engine." Own auras on player, target, focus, pet work in combat (e.g. "Corruption: 12 s"); can't compare secret values like mana (S42) | GPLv2 |
| DoTimer Forever | curseforge:1727189 | 23k | 2026-11-17 | Multi-target DoT bars; durations "read from your own spell tooltips when you cast"; can't tell resists or immunes; health via "native graphic status bars"; pauses in instances because enemy names are hidden (S43) | ARR |
| Cursive Forever | curseforge:1722463 | 15k | 2026-12-12 | Up to 40 enemies from nameplates, click-cast on target and focus rows, summon queue, raid curse plans (S44) | ARR |
| Warlock Click Tools | curseforge:1784372 | 10k | 2026-12-12 | Clickable DoT and curse icons; "uses the game's own timers, so it works in combat"; needs nameplates (S45) | ARR |
| Lockeye | curseforge:1820221, github CakeRepository/Lockeye | 8k | 2026-12-06 | Target DoT rows with Missing flags, orange under 3 s; nameplate list with a check when fully dotted; Nightfall alert; wand bar. Times DoTs from your cast and the rank's duration, reads your debuffs "whenever the game allows"; "a cast whose debuff never shows up was resisted" (S46) | MIT |
| DoT Lethal, Glas | curseforge:1782801 / 1848674 | 8k / under 1k | Nov to Dec 2026 | "Will DoTs kill it" markers like Does It Die | n/v |
| The Lazy Warlock Tracker, Teredots, ForeverCursive, Entropy, Dot and CC Watch, HotsNDots, Deno Dots, Castborn, Intel Combat Core 2 | various | under 15k each | Oct to Dec 2026 | Smaller DoT, curse and bane trackers | n/v |
| WarlockTicks | curseforge:1717520 | under 1k | 2026-10-04 | Tick marks on the cast bar for Drain Life, Drain Soul, Drain Mana (5), Wrack (6), Rain of Fire (4), Hellfire (15) (S47) | MIT |
| ShadowCount | github masterred92/ShadowCount | n/v | 2026-12-12 | Nightfall counter; Shadow Bolt damage share after combat from Blizzard's Damage Meter (`C_DamageMeter`), because "every single hit's damage reaches addons as a hidden value" (S48) | MIT |

### Demons and pets

| Addon | Source | Downloads | Updated | What it is | Licence |
|---|---|---|---|---|---|
| Missing Pet (Class Pet Watcher) | curseforge:1414865 | 42k | 2026-12-11 | Missing or passive pet icon; "WRONG PET" for Felguard; hidden mounted, on taxi, dead (S49) | ARR |
| PetStatusAlert | curseforge:1500392 | 22k | 2026-12-04 | Missing, dead, passive or defensive pet; wrong-demon alert (off by default); stance tracking falls back to your own casts when aura data is hidden (S50) | ARR |
| Warlock Grimoire Helper | curseforge:1680334 | 13k | 2026-12-10 | Demon trainer: which grimoires each demon needs or knows; "summon each demon once to record its known abilities" (S51) | GPLv3 |
| Grimoire Keeper Forever, Warlock Library Forever, Demon Trainer Forever, EzDemonTrainer, ForeverDemonCodex, Stormy Pets, Zul's DemonGrimoire, Grimoires (Daylight UI) | various | under 6k each | Oct to Dec 2026 | More grimoire trackers | n/v |
| OneDemon, Warlock Flyout, Warlock Tools (trinitas1), Summoning Circle, ForeverDemonBar | various | under 1k each | Nov to Dec 2026 | One button to summon your demon; right-click flyout for the others | n/v |
| PetAssist | curseforge:1719459 | 2k | 2026-11-30 | "Pet attacks on cast"; pulls pet back on Fear or Banish | n/v |
| Sacc | curseforge:1813610 | under 1k | 2026-11-18 | Reminder to sacrifice a low-health Voidwalker | n/v |
| Pet Taunt Toggle | curseforge:1836511 | under 1k | 2026-11-28 | Turns off Torment autocast when the group has a tank | n/v |
| Forever Pet Info, PetEmoteV2, DemonBuddy, Mute Pets, PetNickname, Sleek RP Voices, Demon Face | various | small | | Pet stats, cosmetics, voices, sound muting | n/v |

### Summoning, Life Tap, procs

| Addon | Source | Downloads | Updated | What it is | Licence |
|---|---|---|---|---|---|
| Wuber, Voidtaxi, The Warlock Union, Azeroth Taxi Forever, Demon Dash, IHearTheSummons, Summon Circle, Ark Summons, Bag Lady | various | 1k to 22k | Nov to Dec 2026 | Summon marketplaces and booking services between players | n/v |
| SteaSummonForever, XorothCircle, Fel Covenant | various | under 1k | Nov to Dec 2026 | Raid summon queue, one button summons the next | n/v |
| Warlock Announce, TapFire | curseforge:1804596 / 1830369 | under 1k | Nov to Dec 2026 | Announce Ritual of Summoning, Soulstone, Life Tap and Hellfire casts to the group | n/v |
| Tapline | curseforge:1709586 | under 1k | 2026-10-10 | "Know when it is safe to Life Tap": bars for heals over time on you, drawn by the game itself. Aura reads in combat "come back as a value an addon may hold but never look inside" (S52) | MIT |
| ManaCostPop | curseforge:1865639 | under 1k | 2026-12-12 | Mana spent per spell, low-mana alerts, Life Tap tracking | n/v |
| Shot Window | curseforge:1725610 | 5k | 2026-10-17 | Stand-still zone on the game's own ranged swing timer, also for wands | n/v |
| Warlock Buff Check, Demon Skin Reminder, Warlock Alerts, Kimbuff, Perfect Buffs | various | under 2k each | Nov to Dec 2026 | Missing Demon Skin or Armor, Soul Link, weapon stone, Demonic Sacrifice | n/v |

### Old WoWInterface hits (not Forever, matched by name)

DoTimer (2010), LifeTapper (2010), LifetapPoke (2010), Life Tap Spam (2009), EasyShards (2010), Broker_SoulShards
(2010), SoulShardPurge (2010), ShardWatch (2010), ShardCount (2012), ShardBroker (2010), How Many Shards? (2010),
Demonomicon (2011), DemonDaemon (2019), Necrosis Classic (2019), LockDots (2012). These are 2009 to 2019 retail or
Classic uploads. omaforge lists them, but they predate Forever's API and none was checked further. Licences n/v.

## 2. Classic Era, Classic and retail Warlock addons

| Addon | Link | Updated | Forever | What it does | API it relies on | Licence |
|---|---|---|---|---|---|---|
| Necrosis LdC (original) | github.com/Lomig/necrosisldc, curseforge necrosis-ld-c | 2010 (inactive) | no | The sphere: shard count in the centre, spell, curse and demon menus, stone buttons, DoT and cooldown timers, sounds, summon and ritual chat messages ("Speech"), keybinds (S60) | Wrath-era API; combat log for timers | GPLv2 |
| Necrosis Classic | curseforge necrosis-classic | 2022-03-27 | no | Shard count and management, buff, curse and demon menus, Soulstone, Healthstone, Firestone, Spellstone create and use, DoT timers, icons for unfearable targets, Banish, Shadow Trance (S61) | Classic combat log, target debuffs | GPLv2 |
| Shard Tracker (simple-shard-tracker) | curseforge simple-shard-tracker | 2026-01-25 | no (TBC 2.5.5) | Count frame; click the icon or `/sstdelete` deletes one shard; minimum floor; scans bags from the last slot (S62) | bag scan, delete on click | MIT |
| DemonKeys | curseforge demonkeys | 2026-05-22 | no (TBC) | Bar for the active demon: Attack, Follow, Dismiss, plus that demon's spells; per-button order; doesn't replace Blizzard's pet bar (S63) | pet action API | ARR |
| DoTimer | curseforge do-timer, wowinterface 5302 | 2012 (abandoned) | no | The classic multi-target DoT timer bars (S64) | combat log and own casts | n/v |
| ClassicAuraDurations | curseforge classicauradurations | 2024-12-03 | no | Cooldown swipes on target and raid frame auras, needs OmniCC for numbers (S65) | LibClassicDurations, built on the combat log | ARR |
| Cursive (vanilla) | github.com/pepopo978/Cursive | archived 2026-10-24 | no | Multi-target curse and DoT tracker, unit scanning, priority targeting, auto-curse, public API (S66) | needs the Nampower client extension; GUID keyed | MIT |
| NeedToKnow (Era) / NeedToKnow Forever | curseforge need-to-know / needtoknow-forever | 2025-10 / 2026-12-11 | Forever version yes | Fixed timer bars for buffs, debuffs, cooldowns; blinking bar when missing. Forever version "falls back to what the client displays" (S67) | own auras | Era n/v / Forever GPLv3 |
| Forever Aura Durations | curseforge forever-aura-durations | 2026-12-13 | yes | Countdowns on the target's buffs and debuffs, own debuffs first, in combat (S68) | game aura frames | ARR |
| TapTime | curseforge taptime | 2026-01-28 | no (TBC) | "Shadow Bolt casts remaining" before you need to Life Tap; fades in at 5 left (S69) | own mana | ARR |
| Soul Sucker | curseforge soul-sucker | 2011-07-19 | no | Life Tap alert at a mana %, Drain Soul tick and execute monitor, curse, Nightfall, soulstone tracking (S70) | retail 4.x combat log | GPLv3 |
| SteaSummon | curseforge steasummon | 2020-10-21 | no | One button "summon next" from a shared, synced list; raiders join by typing "123"; priority (warlocks, world buffs); whispers people far down the list (S71) | addon messages, chat triggers, secure button | MIT |
| ForteXorcist (TBC Anniversary) | curseforge fortexorcist-tbc-classic-anniversary | 2026-01-26 | no (fork above is) | Spell and cooldown timers, Soulstone tracker, Summon Assistant, Healthstone Spy (S72) | combat log | GPLv3 |
| WeakAuras Warlock packs (Luxthos Era, Carbz TBC, wago.io/IpseShards) | wago.io | n/v | not checked | DoT uptime icons, shard bar, Nightfall, cooldowns, Life Tap cue, pet status (general description; Wago pages need JavaScript, not read) (S73) | mostly target auras and the combat log | GPL-2.0 (WeakAuras itself); packs n/v |

Not found under the brief's exact names: ShardTracker as a separate Classic project, Soul Shard Manager, RaidSoulstone,
SoulstoneBroadcast, HSTrader, a Drain Soul shard-gain notifier (ShardGain, DrainSoulAlert), WarlockDoTs, DotMaster.
Nearest real equivalents are listed above instead. No addon was invented to fill a name.

## 3. What Forever's API allows for a Warlock

Flags from `Blizzard_APIDocumentationGenerated` (commit 733304d), meaning as in Gunnar's survey section 3.1:
`SecretWhen...Restricted` = the value goes secret while that restriction is on; `SecretReturns` = can be secret any time;
`HasRestrictions` = restricted for addons (in practice: needs a hardware event, or not allowed at all).

| API | File | Flags | What it means for Ozzy |
|---|---|---|---|
| `COMBAT_LOG_EVENT_UNFILTERED` | `CombatLogDocumentation.lua` | `HasRestrictions` | No combat log (Gunnar S14, S29; every Forever DoT addon says so) |
| `C_Container.GetContainerItemInfo`, `GetContainerNumSlots`, `GetContainerNumFreeSlots` (returns `bagFamily`), `C_Item.GetItemCount`, `C_Item.GetItemFamily` | `ContainerDocumentation.lua`, `ItemDocumentation.lua` | no secret returns | Shard count, soul bag size and fill, stone counts: always readable |
| `BAG_UPDATE`, `ITEM_PUSH`, `ITEM_COUNT_CHANGED` | `ContainerDocumentation.lua`, `LootDocumentation.lua`, `ItemDocumentation.lua` | none | A shard arriving is visible at once, in or out of combat |
| `DeleteCursorItem`, `C_Item.DeleteItem` | `GameCursorDocumentation.lua` (54), `ItemDocumentation.lua` (103) | `HasRestrictions` | Addon pages agree: one item per real key press or click. SSF and Warlock Kit say it works in combat too. Verify |
| `C_Container.PickupContainerItem` | `ContainerDocumentation.lua` (420) | `AllowedWhenUntainted` args only | Picking a shard up for deletion, from a press |
| `UNIT_SPELLCAST_SENT`, `_SUCCEEDED`, `_CHANNEL_START` | `UnitDocumentation.lua` (4847, 4615) | `SecretWhenUnitSpellCastRestricted`, `castBarID` `NeverSecret` | Own casts are plain in practice (Gunnar S14); check `issecretvalue(spellID)` |
| `C_UnitAuras.GetPlayerAuraBySpellID`, `GetAuraDataByIndex`, `UNIT_AURA` | `UnitAuraDocumentation.lua` (397, 208) | `SecretWhenUnitAuraRestricted` | Own buffs (Demon Armor, Soulstone on you, Shadow Trance) readable out of combat; secret in combat unless Blizzard marks the spell non-secret. ShadowCount checks Shadow Trance (17941) at runtime |
| Blizzard `CustomAuraContainerTemplate` (Blizzard_AuraContainer) | widget, not in the generated docs | frame becomes protected | Game-drawn aura timers that keep working in combat; used by Warlock HUD, EverAuras, Dyre's, Necrosis OG, Does It Die. Can't move or toggle it in combat |
| `UnitHealth`, `UnitHealthMissing` | `UnitDocumentation.lua` (1526, 1488) | `SecretReturns` | Health can be secret at any time. Pass it to a StatusBar, never compare it. Whether "player" health is plain out of combat: verify |
| `UnitHealthPercent(unit, usePredicted, curve)` | `UnitDocumentation.lua` (1506) | `SecretReturns`, `SecretWhenCurveSecret` | Fixed-threshold colour (for example "below 35%" for Decimation) via a curve; Does It Die says `curve:Evaluate(secret)` from addon code errors |
| `UnitPower`, `UnitPowerPercent` | `UnitDocumentation.lua` (2732, 2838) | `SecretWhenUnitPowerRestricted` | Mana for a Life Tap cue: plain out of combat, secret in combat |
| `UnitHealthMax` | `UnitDocumentation.lua` (1472) | `SecretWhenUnitHealthMaxRestricted` | Same pattern |
| `UnitGUID`, `UnitCreatureType`, `UnitCreatureFamily` | `UnitDocumentation.lua` (1241, 1030, 996) | `SecretWhenUnitIdentityRestricted` | Mob identity hidden in instances; per-mob memory fails there (DoTimer Forever pauses, Soul Journal logs "Lost Soul") |
| `UNIT_PET`, `UnitExists("pet")`, `UnitIsDead` | `UnitDocumentation.lua` (4451, 1192, 1916) | none | Missing or dead demon: always readable |
| `C_Spell.GetSpellCooldown` | `SpellDocumentation.lua` (309) | `SecretWhenCooldownsRestricted`, `isActive` `NeverSecret` | Soulstone 30-minute cooldown readable out of combat; in combat show it via `GetSpellCooldownDuration` on a Cooldown widget |
| `SendChatMessage` | `ChatInfoDocumentation.lua` (564) | `HasRestrictions`, `RestrictedForMacroChatMessages` | Summon and soulstone announces need a key press (Foreverything Warlock says so) |
| `C_ChatInfo.SendAddonMessage`, `CHAT_MSG_ADDON` | `ChatInfoDocumentation.lua` (516, 803) | Chat restriction type exists | Sync between addon users; Does It Die says it is refused during boss encounters |
| `AcceptTrade` | `SecureTransferDocumentation.lua` (11) | `HasRestrictions` | The player accepts trades; an addon can only place items |
| `InitiateTrade`, `C_Item.DropItemOnUnit` | `PlayerScriptDocumentation.lua` (1242), `ItemDocumentation.lua` (221) | `AllowedWhenUntainted` args | Open trade and place a stone from a click, out of combat |
| `C_DamageMeter` | (ShadowCount, StoneWatch use it) | after combat | Damage and Healthstone use visible after a fight if the player turns on the Damage Meter |

### 3.1 Patterns that work (seen across the Forever addons)

1. **Let the game draw it.** Pass secret values to StatusBars, duration objects (`C_DurationUtil.CreateDuration`,
   `SetCooldownFromDurationObject`, `SetTimerDuration`) and Blizzard AuraContainers. The addon shows the value without
   reading it (EverAuras, Tapline, Does It Die, Warlock HUD).
2. **Own casts plus known durations** for timers, corrected out of combat when the real value is readable
   (fortexorcist_forever, Lockeye, DoTimer Forever). Resists and immunes can't be seen; the timer is an estimate.
3. **Never let a secret read overwrite known state** (fortexorcist_forever). Check `issecretvalue` and the
   `C_Secrets.Should...BeSecret` predicates first (Warlock HUD has about 220 `issecretvalue` checks).
4. **After combat, use the Damage Meter** for anything about damage or who used a Healthstone (ShadowCount,
   StoneWatch, Need Healthstone).
5. **One deletion per real press.** Every Forever deleter does this. They differ only in which press they use.

## 4. Can each idea work on Forever?

| Idea (seen in) | Works on Forever? | How, or why not |
|---|---|---|
| Shard counter, soul bag fill "18/24" (SSF, SoulSort, PBS SoulShardBroker) | **yes** | Bag scan on `BAG_UPDATE`; plain values |
| Low-shard warning, "enough shards for a Soulstone, a Healthstone and a summon?" (SSF, Shard Grid, WarlockQoL) | **yes** | Bag count |
| Shard gained during Drain Soul (Necrosis sound, Soul Journal) | **yes** | Count goes up while you channel Drain Soul (own `UNIT_SPELLCAST_CHANNEL_*`). Fits the new per-tick chance |
| Move loose shards into the soul bag (SSF, SoulSort) | **yes, out of combat, from a press** | Pickup and place are two item actions; do one move per press, or only out of combat. SSF waits until the fight ends. Verify whether a move needs a hardware event |
| Delete over the cap with a dedicated key, button or `/ozzy trim` macro line (SSF, SoulWarden, SoulSort) | **yes** | One shard per press; never from the soul bag |
| Delete "as you play", on any key or world click (SoulShard Auto Deleter, Shard Grid, SSUp!, Warlock Kit) | technically yes | One press then does two things (your action plus a hidden delete). Rejected, see section 6 |
| One-click stone buttons: create if none, else use or apply (Necrosis, Ellipsis, Felbound, Soulwright) | **yes** | Secure button with macro conditions; macro text rebuilt out of combat only (ranks change only on level up) |
| Soulstone given: who and time left (Simple SoulStone Tracker, Soulstone Tracker, SSUp!) | **partly** | Own cast with the target name from `UNIT_SPELLCAST_SENT` plus 30 min; confirm from the target's buff out of combat. A Soulstone used during a fight is only seen after it |
| Soulstone cooldown ready reminder (Glowing Soulstone Reminder) | **yes** | Cooldown out of combat; Cooldown widget in combat |
| Smart Soulstone retarget in combat (Sentinel) | **no** | Secure attributes can't change in combat |
| Raid soulstone list and assignments with sync (SSUp!, Warlock HUD) | partly | Addon messages, out of combat; "last seen" in boss fights |
| Healthstone into an open trade with one click (Water Dispenser, Ellipsis) | **yes** | One click = place one item; the player accepts |
| Create + open trade + place + accept on one press (Healthstone Auto) | **no** | `AcceptTrade` is restricted, and it's several actions |
| Who used a Healthstone (StoneWatch, Need Healthstone) | after combat only | Damage Meter must be on |
| Demon missing, dead or passive (Missing Pet, PetStatusAlert, Sentinel) | **yes** | `UNIT_PET`, `UnitIsDead("pet")`; pet action autocast state: verify |
| Demon summon flyout (OneDemon, Warlock Flyout) | **yes** | Secure buttons built out of combat |
| Pet attacks on your cast (PetAssist) | no for Ozzy | One press = two actions |
| Target DoT timers in combat (EverAuras, Warlock HUD, Lockeye, Warlock Click Tools) | **yes** | Blizzard AuraContainer filtered to your debuffs on the target; the game draws timers. Frame locked in combat |
| Multi-target DoT list (Warlock HUD, Cursive Forever, Dyre's) | partly | Nameplates must be on; identity hidden in instances; view only |
| DoT timers from the combat log, resist detection (DoTimer classic, ClassicAuraDurations, Cursive vanilla) | **no** | No combat log |
| "Will DoTs kill it" (Does It Die, DoT Lethal, Glas) | partly, estimate | `UNIT_COMBAT` amounts secret since 2026-11; StatusBar tricks only. Does It Die already does this well and has a public API |
| Channel tick marks for Drain Life, Drain Soul, Wrack (WarlockTicks) | **yes** | Own channel events and the cast bar; tick counts are fixed per spell |
| Nightfall / Shadow Trance alert (Lockeye, ShadowCount, Ellipsis) | **yes, verify** | `SPELL_ACTIVATION_OVERLAY_GLOW_SHOW`, or the aura if `C_Secrets` says Shadow Trance is readable |
| Demon Armor / Skin, weapon stone, Soul Link reminder (Warlock Buff Check, Demon Skin Reminder) | **yes, out of combat** | Own auras out of combat; `GetWeaponEnchantInfo` for the imbue (verify on Forever) |
| Life Tap cue: mana low and health high (Soul Sucker, TapTime) | out of combat yes; in combat game-drawn only | Mana and maybe health are secret in combat; draw both as bars and let the player decide (Tapline's approach) |
| Summon queue from whispers ("123"), click to target and cast (SteaSummon, Ellipsis, Shard Grid) | **yes** | Click targets the next name (secure, out of combat) and casts Ritual of Summoning |
| Summon or Soulstone announce (Warlock Announce, WarlockQoL) | from a key press only | `SendChatMessage` is restricted; a `/say` line in the player's own cast macro |
| Rotation advice, one-button rotation (MaxDps, Warlock One Button) | partly / no | Needs secret state; automation |
| Grimoire tracker at the demon trainer (Warlock Grimoire Helper and eight more) | **yes** | Data plus out-of-combat reads; well covered already |
| Summon marketplaces (Wuber, Voidtaxi) | yes | Out of scope |

## 5. Ideas worth taking for v0.1.0

Ranked by everyday value for a levelling Warlock times how cleanly it fits Forever's rules. Assumed: Ozzy is a new or
low-level Warlock, so shards, stones and the demon come before raid tools. **Decision for Tim:** if Ozzy is already
raiding, the summon queue (idea 8) moves up.

1. **Soul Shard panel** (SSF, SoulSort, Shard Grid, PBS SoulShardBroker). Count, soul bag fill ("18/24"), shards
   outside the soul bag, and a low warning tied to what you need ("enough for Healthstone + Soulstone + summon").
   Pure bag reads on `BAG_UPDATE`, always plain. Low risk, used every session.
2. **Shard trim, one shard per press, from a press you mean** (SSF, SoulWarden, SoulSort). A keybind, a button, and a
   `/ozzy trim` line players can put above `/cast Drain Soul` or `/cast Life Tap` in their own macro. Deletes the newest
   shard outside the soul bag, never inside it, only above the cap, never with an item on the cursor. Off until a cap is
   set. Out of combat by default; in combat optional after an in-game check. Fits "deleting items needs the player".
3. **Drain Soul shard notice** (Necrosis sound; new for Forever's per-tick rule). While you channel Drain Soul, a
   shard count increase plays a short sound and shows "+1 shard (17)". Also warns "soul bag full" when a new shard
   lands in a normal bag. No combat log needed.
4. **Stone bar** (Necrosis, Ellipsis, Felbound, Soulwright). Healthstone, Soulstone, Spellstone, Firestone buttons:
   create if you have none, else use or apply; best known rank; count on each button; Soulstone cooldown swipe. Secure
   buttons, macro text rebuilt out of combat only (ranks only change on level up or training). One press = one cast.
5. **Demon status and summon flyout** (Missing Pet, PetStatusAlert, OneDemon). "No demon", "demon dead", "demon on
   Passive" lines, hidden while mounted, on taxi or dead; one button that summons your chosen demon, right-click for the
   others. Secure, out of combat changes only.
6. **Target DoT timers drawn by the game** (EverAuras, Warlock HUD, Lockeye, Warlock Click Tools). A small row of your
   debuffs on the current target (Corruption, Immolate, Bane, Curse, Siphon Life) using Blizzard's AuraContainer, so it
   keeps working in combat without reading secrets. Target only in v0.1.0; place and size it out of combat.
7. **Channel tick marks** (WarlockTicks). Marks on the cast bar for Drain Life, Drain Soul, Drain Mana, Wrack, Rain of
   Fire, Hellfire. Own cast only; helps clip Drain Soul at the right tick. Verify tick counts and Forever spell ids.
8. **Self-buff and soulstone reminders out of combat** (Warlock Buff Check, Simple SoulStone Tracker, Soulstone
   Reminder). Demon Skin or Armor missing, no weapon stone imbue, your Soulstone not on anyone (or on you) when it is off
   cooldown. Silent in combat. Soulstone "on <name>, 24 min left" from your own cast, confirmed out of combat.
9. **Healthstone to an open trade with one click** (Water Dispenser, Ellipsis). A button on the trade window that
   places your best Healthstone. The player still accepts. Out of combat only.
10. **Nightfall / Shadow Trance alert** (Lockeye, ShadowCount). Icon and sound from Blizzard's spell activation overlay
    event, or from the aura if `C_Secrets.ShouldSpellAuraBeSecret` says it is readable. Verify which works first; drop it
    from v0.1.0 if neither does in combat.

Later (v0.2+): summon queue from whispers with click-to-summon (SteaSummon, Ellipsis); Life Tap helper with game-drawn
mana and incoming-heal bars (Tapline); multi-target DoT list from nameplates (Warlock HUD); grimoire hints at the demon
trainer; a Does It Die integration through its public API instead of our own maths.

## 6. Ideas rejected and why

- **Deleting shards "as you play" on any key or world click** (SoulShard Auto Deleter, Shard Grid auto mode, SSUp!,
  Warlock Kit). Blizzard allows it, but one press then does two things, and the delete happens without the player
  choosing it. Breaks "one hardware press = one action" and "deleting needs the player".
- **Auto-delete from timers or events with no press.** Not possible (`DeleteCursorItem` is restricted), and against the
  rule anyway (Foreverything Warlock confirms timers can't destroy items).
- **Combat-log DoT timers, resist and immune detection, shard source from the killing blow** (DoTimer classic,
  ClassicAuraDurations, Cursive vanilla, Necrosis's old timer code). No combat log on Forever.
- **Lua countdowns from target auras in combat.** Enemy auras are secret; Warlock HUD's own rules forbid it. Use the
  game-drawn container instead (idea 6).
- **Exact "DoTs will kill it" maths.** `UNIT_COMBAT` amounts are secret in combat since 2026-11 and target health is
  secret; only StatusBar tricks remain, and Does It Die (1.16M downloads, MIT) already does it.
- **Create + trade + accept a Healthstone on one press** (Healthstone Auto) and **auto-filling trades without a click**
  (Water Dispenser's no-press mode, Auto Healthstone Trader). `AcceptTrade` is restricted, and it's several actions.
- **Smart Soulstone retargeting in combat** (Sentinel). Secure buttons can't change in combat.
- **Soulstone and Healthstone state of other players during fights.** Other units' auras are secret in combat; show
  "last seen" only.
- **Pet attacks on your cast, auto pet pull-back, auto Torment toggling** (PetAssist, Pet Taunt Toggle). One press
  doing two things, or automation.
- **Rotation advice and one-button rotations** (MaxDps Warlock, Warlock One Button, Forever WarlockDPS). Needs secret
  state; one-button rotations are decision automation.
- **Shard source journal by creature** (Soul Journal, ShardSource). Creature names and GUIDs are secret in instances;
  cosmetic.
- **Automatic chat announces of summons and Soulstones.** `SendChatMessage` needs a key press; at most an optional
  `/say` line in the player's own macro.
- **Summon marketplaces, pet voices and emotes, idle games** (Wuber, Voidtaxi, Sleek RP Voices, Shardlock Idle). Out of
  scope.
- **Grimoire trackers in v0.1.0.** About nine Forever addons already do it; data upkeep, not play help.

## 7. Verify in game (first Warlock session)

1. `C_Container.PickupContainerItem` + `DeleteCursorItem` from a button click and from a keybind: one shard deleted, no
   error; repeat in combat.
2. Moving a shard into the soul bag: does it need a hardware event, and does it work in combat?
3. Drain Soul on a mob: `BAG_UPDATE` / `ITEM_PUSH` fire mid-channel when a tick gives a shard.
4. `UNIT_SPELLCAST_SENT` for Create Soulstone and Soulstone Resurrection in and out of combat: spell id and target name
   plain?
5. Blizzard AuraContainer filtered to `HARMFUL|PLAYER` on the target: timers update in combat; frame is protected.
6. `SPELL_ACTIVATION_OVERLAY_GLOW_SHOW` on Shadow Trance; `C_Secrets.ShouldSpellAuraBeSecret(17941)`.
7. `UnitHealth("player")` and `UnitPower("player")` out of combat: plain?
8. Channel tick counts and spell ids for Drain Life, Drain Soul, Wrack on Forever.
9. Soul bag `bagFamily` value from `GetContainerNumFreeSlots` and the Soul Shard item id (6265 on Classic).
10. `GetWeaponEnchantInfo` for Firestone and Spellstone imbues.

## Sources (all accessed 2026-12-12)

- [S0] `omaforge search -c forever --json -n 30` for the 14 terms above (run 2026-12-12, 20:47 CST)
- [S0a] Gethe/wow-ui-source, branch forever, commit 733304d "1.60.1 (71346)":
  https://github.com/Gethe/wow-ui-source/tree/forever (files cited by name in section 3; sparse clone, read 2026-12-12)
- [S0b] Gunnar's Addon `research/ADDON-SURVEY.md` and `docs/API-CHECK.md`; Moonhoof's `research/ADDON-SURVEY.md` (local, read 2026-12-12)
- [S1] Blizzard, World of Warcraft: Forever Class Deep Dives - Rogue and Warlock:
  https://worldofwarcraft.blizzard.com/en-us/news/24310968/world-of-warcraft-forever-class-deep-dives-rogue-and-warlock (accessed 2026-12-12)
- [S10] SoulSort: https://www.curseforge.com/wow/addons/soulsort-easy-soul-shard-management (accessed 2026-12-12)
- [S11] Soul Shards Forever: https://www.curseforge.com/wow/addons/soul-shards-forever-ssf and
  https://github.com/msromike/SoulShardForever (accessed 2026-12-12)
- [S12] SoulShard Auto Deleter: https://www.curseforge.com/wow/addons/soulshard-auto-deleter (accessed 2026-12-12)
- [S13] Shard Grid: https://www.curseforge.com/wow/addons/shard-grid (accessed 2026-12-12)
- [S14] Delete Soul Shard: https://www.curseforge.com/wow/addons/delete-soul-shard (accessed 2026-12-12)
- [S15] ShardSource: https://www.curseforge.com/wow/addons/shard-source (accessed 2026-12-12)
- [S16] SoulWarden: https://www.curseforge.com/wow/addons/soulwarden (accessed 2026-12-12)
- [S17] WarlockQoL: https://www.curseforge.com/wow/addons/warlockqol (accessed 2026-12-12)
- [S18] Soul Journal: https://www.curseforge.com/wow/addons/soul-journal (accessed 2026-12-12)
- [S19] Soulstone Reminder: https://www.curseforge.com/wow/addons/soulstone-reminder (accessed 2026-12-12)
- [S20] Sentinel Hunter Tools: https://www.curseforge.com/wow/addons/sentinel-hunter-tools (accessed 2026-12-12)
- [S21] Water Dispenser: https://www.curseforge.com/wow/addons/water-dispenser-revisited (accessed 2026-12-12)
- [S22] SSUp!: https://www.curseforge.com/wow/addons/ssup (accessed 2026-12-12)
- [S23] Simple SoulStone Tracker Forever: https://www.curseforge.com/wow/addons/simple-soulstone-tracker (accessed 2026-12-12)
- [S24] Soulstone Tracker: https://www.curseforge.com/wow/addons/soulstone-tracker (accessed 2026-12-12)
- [S25] Healthstone Auto: https://www.curseforge.com/wow/addons/healthstone-auto (accessed 2026-12-12)
- [S26] ForeverStones: https://www.curseforge.com/wow/addons/foreverstones (accessed 2026-12-12)
- [S27] StoneWatch: https://www.curseforge.com/wow/addons/stonewatch and Need Healthstone:
  https://www.curseforge.com/wow/addons/need-healthstone (accessed 2026-12-12)
- [S28] Necrosis all version: https://www.curseforge.com/wow/addons/necrosis-tbc-classic-bcc-for and
  https://github.com/CKNOEP/Necrosis (accessed 2026-12-12)
- [S29] Warlock Kit: https://www.curseforge.com/wow/addons/warlock-kit (accessed 2026-12-12)
- [S30] Warlock HUD: https://www.curseforge.com/wow/addons/warlock-hud and https://github.com/data-lock/warlock_hud (accessed 2026-12-12)
- [S31] Warlock Tools Forever: https://www.curseforge.com/wow/addons/warlock-tools-forever and
  https://github.com/Dyres-Addons/WarlockToolsForever (accessed 2026-12-12)
- [S32] Foreverything Warlock: https://www.curseforge.com/wow/addons/foreverything-warlock (accessed 2026-12-12)
- [S33] Warlock All-in-One: https://www.curseforge.com/wow/addons/warlock-all-in-one (accessed 2026-12-12)
- [S34] Necrosis OG: https://www.curseforge.com/wow/addons/necrosis and https://github.com/reckhou/Necrosis-OG (accessed 2026-12-12)
- [S35] Necrosis Reforged: https://www.curseforge.com/wow/addons/necrosis-reforged (accessed 2026-12-12)
- [S36] Ellipsis - Warlock Utility: https://www.curseforge.com/wow/addons/ellipsis-warlock-utility (accessed 2026-12-12)
- [S37] WicksDemonsAndThings: https://github.com/Wicks-mods/WicksDemonsAndThings (accessed 2026-12-12)
- [S38] warlock-forever: https://github.com/tripleninemediastudios/warlock-forever (accessed 2026-12-12)
- [S39] fortexorcist_forever: https://github.com/Gevil/fortexorcist_forever (accessed 2026-12-12)
- [S40] Does It Die: https://www.curseforge.com/wow/addons/does-it-die and https://github.com/swirllyman/DoesItDie (accessed 2026-12-12)
- [S41] Dyre's Debuff Tracker: https://www.curseforge.com/wow/addons/dyres-debuff-tracker and
  https://github.com/Dyres-Addons/DyresDebuffTracker (accessed 2026-12-12)
- [S42] EverAuras: https://www.curseforge.com/wow/addons/everauras and https://github.com/Hackblarvest/EverAuras (accessed 2026-12-12)
- [S43] DoTimer Forever: https://www.curseforge.com/wow/addons/dotimer-forever (accessed 2026-12-12)
- [S44] Cursive Forever: https://www.curseforge.com/wow/addons/cursive-forever (accessed 2026-12-12)
- [S45] Warlock Click Tools: https://www.curseforge.com/wow/addons/warlock-dot-timers (accessed 2026-12-12)
- [S46] Lockeye: https://www.curseforge.com/wow/addons/lockeye-warlock-dot-timers-nightfall-alert-wand and
  https://github.com/CakeRepository/Lockeye (accessed 2026-12-12)
- [S47] WarlockTicks: https://www.curseforge.com/wow/addons/warlockticks (accessed 2026-12-12)
- [S48] ShadowCount: https://github.com/masterred92/ShadowCount (accessed 2026-12-12)
- [S49] Missing Pet: https://www.curseforge.com/wow/addons/missingpet (accessed 2026-12-12)
- [S50] PetStatusAlert: https://www.curseforge.com/wow/addons/petstatusalert (accessed 2026-12-12)
- [S51] Warlock Grimoire Helper: https://www.curseforge.com/wow/addons/warlock-grimoire-helper (accessed 2026-12-12)
- [S52] Tapline: https://www.curseforge.com/wow/addons/tapline (accessed 2026-12-12)
- [S60] Necrosis LdC: https://github.com/Lomig/necrosisldc and https://www.curseforge.com/wow/addons/necrosis-ld-c (accessed 2026-12-12)
- [S61] Necrosis Classic: https://www.curseforge.com/wow/addons/necrosis-classic (accessed 2026-12-12)
- [S62] Shard Tracker: https://www.curseforge.com/wow/addons/simple-shard-tracker (accessed 2026-12-12)
- [S63] DemonKeys: https://www.curseforge.com/wow/addons/demonkeys (accessed 2026-12-12)
- [S64] DoTimer: https://www.curseforge.com/wow/addons/do-timer and https://www.wowinterface.com/downloads/info5302 (search snippets only, accessed 2026-12-12)
- [S65] ClassicAuraDurations: https://www.curseforge.com/wow/addons/classicauradurations (accessed 2026-12-12)
- [S66] Cursive: https://github.com/pepopo978/Cursive (accessed 2026-12-12)
- [S67] NeedToKnow Forever: https://www.curseforge.com/wow/addons/needtoknow-forever (accessed 2026-12-12)
- [S68] Forever Aura Durations: https://www.curseforge.com/wow/addons/forever-aura-durations (accessed 2026-12-12)
- [S69] TapTime: https://www.curseforge.com/wow/addons/taptime (accessed 2026-12-12)
- [S70] Soul Sucker: https://www.curseforge.com/wow/addons/soul-sucker (accessed 2026-12-12)
- [S71] SteaSummon: https://www.curseforge.com/wow/addons/steasummon (accessed 2026-12-12)
- [S72] ForteXorcist TBC Anniversary: https://www.curseforge.com/wow/addons/fortexorcist-tbc-classic-anniversary (accessed 2026-12-12)
- [S73] WeakAuras Warlock packs: https://wago.io (page needs JavaScript, not read; pack names from guide search results, accessed 2026-12-12)
