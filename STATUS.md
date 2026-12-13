# Status: Ozzy's Addon v0.1.0

Built 2026-12-12. PR #1 merged and v0.1.0 released the same day (tag `v0.1.0`; assets `OzzysAddon-v0.1.0.zip` and
`release.json`, flavor forever, Interface 16001). **Not tested in game yet.**

## Checks run (headless)

- `luac5.1 -p` on every Lua file: clean.
- `lua5.1 tests/run.lua` and `luajit tests/run.lua`: 41 passed, 0 failed.
- `lua5.1 tools/check-data.lua`: OK (44 spells, 7 demons, 19 demon quests, 27 stone items, 5 shard bags, 3 specs), including
  the scan for em dashes, en dashes and emoji in every shipped file and the README.
- `omaforge clients`: Forever 1.60.1.71346, Interface 16001 (matches both `.toc` files).

## Features and switches

| Switch (Settings > Features) | Key | Default |
|---|---|---|
| Warlock bar | `warlockBar` | on |
| Soul Shard counter and warnings | `shards` | on |
| Demon screen | `demons` | on |
| DoT tracker on your target | `dots` | **off** |
| Reminders | `reminders` | on |
| Trainer note at level up | `trainer` | on |
| Consumables bar | `consumables` | on |
| Learn the Warlock screen | `guides` | on |
| Needs attention panel | `panel` | on |
| Minimap button | `minimap` | on |

Off means off: the feature's events are unregistered (`Core/Boot.lua` EVENTS table), its frame is hidden, the DoT
ticker is cancelled, and its reminders and attention lines are not built. Switching applies at once; a secure bar
switched in combat applies when combat ends. Tests cover each switch on, off and on again, everything off, and login
with everything off.

## Decisions (made by me, open to change)

1. **No shard deletion, ever.** The addon counts, warns above your cap (20 by default) and says how many you could
   delete. The survey ranked a one-shard-per-press trim button high; I left it out because the brief rules out
   automated shard deletion and `DeleteCursorItem` is restricted on Forever. A deliberate trim button is a v0.2 question
   for Tim.
2. **DoT tracker off by default.** Target auras are secret in combat on Forever, so in a fight it shows "hidden" and when
   you cast it on this target. It never counts down a guess. The survey suggests Blizzard's game-drawn aura container as a
   better in-combat option; not built in v0.1.0.
3. **Demon per spec** (Warlock bar left click, our reading of the guides): Affliction and Demonology use the Succubus or
   Incubus, then the Voidwalker, then the Imp; Destruction puts the Imp before the Voidwalker. Right click = the next
   demon on that list; middle click = Health Funnel. Changeable in Settings > Bars.
4. **Succubus and Incubus count as one choice.** Knowing (or marking done) one hides the other's quest.
5. **Weapon stone per spec:** Affliction Spellstone, Demonology and Destruction Firestone. Changeable in Settings > Bars.
6. **Create spells:** each rank of Create Healthstone etc. has the same name on Forever, so the button casts by the real
   spell name and the game uses your highest rank; a rank is shown only when its spell id is known.
7. **No rotation hints.** They would need secret state; the Learn screen explains each spec in plain words instead.
8. **Shard defaults:** low warning at 3 (guides say keep 2 to 3 spare), cap 20. No source gives a shard cap on Forever.
9. **Leveling picks in the guides:** Affliction is the default spec (most guides agree); Destruction is described as the
   group spec (Icy Veins suggests waiting until 40 to level as Destruction).
10. **Names:** "Ozzy" only; the surname is not confirmed, so it is not used.

## Conflicts in the sources (shown in the addon as unconfirmed, not decided)

1. **Inferno and Ritual of Doom: quest or trainer?** Conquest Capped and Icy Veins give quest chains (7603, 7583) and
   Wowhead files them as Warlock class quests; Warcraft Tavern lists both at the trainer. The Demon screen shows the quest
   with a "check your trainer first" note.
2. **Troll demon quests:** Conquest Capped says the Undercity Voidwalker, Horde Succubus and Felhunter chains are for Orc
   and Undead only; other guides say nothing. The addon sends Trolls to Orgrimmar for the Voidwalker (marked unconfirmed)
   and shows the Felhunter chain to every Horde Warlock.
3. **Life Tap numbers, Touch of the Grave chance, Shard of the Green Flame slot, Wrack text, Grim Reach:** recorded in
   `research/NOTES.md`; the addon stores no amounts, so none of them change what it does.
4. **Healthstone heal:** tooltip values predate the 8 Dec +25%. The addon stores no heal amounts.
5. **Brief vs data:** the brief's soul bag ids were shifted. The data uses Forever's: Small Soul Pouch 22243 (14), Box of
   Souls 22244 (16), Soul Pouch 21340 (24), Felcloth Bag 21341 (32), Core Felcloth Bag 21342 (28).

## Gaps (not verified anywhere)

- How long the Firestone and Spellstone imbues and the Soulstone buff last (no reminders depend on the number).
- Whether a weapon stone needs the second `/use 16` line (the item says "Imbues your weapon"; the button sends `/use bag
  slot` then `/use 16`). **Check in game.**
- Whether the soul bag reports bag family bit 4 on Forever (fallbacks: item class, then the known bag ids).
- Whether `UnitCreatureFamily("pet")` and the demon's health are readable out of combat (fallback: your own last summon,
  and "hidden").
- Whether Felsteed and Dreadsteed are spells or mount journal entries (affects the trainer note only).
- Quest ids for the optional Warlock quests; whether the Alliance Incubus chain starts with 1716.
- Vendors for Infernal Stone and Demonic Figurine.
- English-only text matching (stone names, "Well Fed", "while eating").

## In-game checklist for Tim

Install with `omaforge install -c forever github:ninepointlabs/ozzys-addon`.

1. `/ozzy` opens the window; no Lua errors at login (with `/console scriptErrors 1`).
2. Settings > Features: turn each switch off and on. Its frame or screen goes and comes back without `/reload`. Turn a
   bar off in combat: it goes when combat ends.
3. Shard counter: matches your bags. Fill your bags: "bags full" warning. With a shard bag: the counter knows it.
4. Warlock bar, out of combat:
   - Demon cell summons your spec's demon (left), the second (right), Health Funnel (middle).
   - Healthstone cell with no stone: casts Create Healthstone. With a stone: uses it (one press, one action).
   - Soulstone cell with a friendly target: puts it on them; with no target: on you.
   - Spellstone or Firestone cell: does it imbue the main hand with one press? If not, tell me (the `/use 16` line).
   - Life Tap lights up when mana is low and health high.
5. In combat: bars don't move or change buttons; counts still update; nothing errors.
6. Demon screen: the demon's name, health and mana, or "hidden". Next demon quest correct for a Forsaken (Undercity).
7. Reminders out of combat: dismiss your demon, drop Demon Skin, and so on. Quiet in combat and on a flight path.
8. DoT tracker (turn it on): times out of combat; "hidden" plus "cast N s ago" in combat.
9. Level up: one chat line with new trainer spells.
10. Minimap button and the addon compartment open the window.
