# Ozzy's Addon

What a young Warlock uses while playing **World of Warcraft: Forever**: a Warlock bar (your demon, Healthstone,
Soulstone, Spellstone or Firestone, Life Tap), a Soul Shard counter, a demon screen, a DoT tracker, a consumables bar
with your Healthstone first, reminders, a trainer note, and Learn the Warlock (specs, demons, shards and stones,
weapons, spells, class quests). **Every feature has its own on/off switch** (Settings > Features). It works for every
Warlock race (Human, Gnome, Orc, Troll and Forsaken) and both factions. Named for **Ozzy**, a Forsaken Warlock.

It's a sibling of [Gunnar's Addon](https://github.com/ninepointlabs/gunnars-addon) (Hunter),
[Moonhoof's Addon](https://github.com/ninepointlabs/moonhoofs-addon) (Druid),
[Tazu's Addon](https://github.com/ninepointlabs/tazus-addon) (Shaman),
[Forever Rogue](https://github.com/ninepointlabs/forever-rogue),
[Andric's Addon](https://andricsaddon.myazerothlife.com) (Priest),
[Parzelle's Addon](https://parzelles-addon.myazerothlife.com) (Mage) and
[Tristan's Addon](https://tristans-addon.myazerothlife.com) (Paladin), from the makers of
[My Azeroth Life](https://myazerothlife.com).

> **Status:** v0.1.0, not released yet. Not tested in game. See `STATUS.md` for decisions, gaps and the in-game checklist.

- WoW Forever only (`WOW_PROJECT_ID 18`), Interface `16001`. No Ace3; Blizzard API only. MIT.
- What the Forever API can and can't read for this addon is in [docs/API-CHECK.md](docs/API-CHECK.md). The research
  behind v0.1.0 is in [research/](research/).

## Install

### With OmaForge (Linux)

Once a release exists:

```sh
omaforge install -c forever github:ninepointlabs/ozzys-addon
omaforge update -c forever          # later versions
```

### By hand (any OS)

Download the zip from [GitHub Releases](https://github.com/ninepointlabs/ozzys-addon/releases) and unzip it so the
folder is `World of Warcraft/_forever_/Interface/AddOns/OzzysAddon`. From a checkout, `tools/install-dev.sh` copies only
the files WoW needs. Then `/reload` and `/ozzy`.

## Getting started

1. Type `/ozzy` (the only slash command).
2. Pick your spec in **Settings > General**: Affliction (the default, and the usual leveling pick), Demonology or
   Destruction. It picks the demon and the Spellstone or Firestone on the Warlock bar.
3. Drag the **Warlock bar**, the **consumables bar** and the **shard counter** where you like. `/ozzy reset` puts them back.
4. Turn off what you don't want in **Settings > Features**. Off means off: no events, no frames, no reminders.

## Features

Screens: **Home** · *Warlock:* Demons, Learn the Warlock · Settings (Features, General, Bars, What's new, About). A
screen whose feature is off is hidden.

| Switch | Default | What it does |
|---|---|---|
| Warlock bar | on | Demon (left: your demon for your spec, right: your second demon, middle: Health Funnel), Healthstone and Soulstone (uses the one in your bags; with none, creates one, or says you need a shard), Spellstone or Firestone (puts it on your main hand, or creates one), Life Tap (lights up when mana is low and health high, out of combat). |
| Soul Shard counter and warnings | on | A small counter (shards / the most you want to carry), and warnings: no shards, low (3 by default), your bags full (Drain Soul gives nothing), your shard bag full, more shards than you want (20 by default: it suggests deleting the extra, never deletes), shards outside your shard bag. Optional chat line. |
| Demon screen | on | Your demon now with health and mana where the game shows them, the demons you have, and the next demon quest for your race and faction (with Mark done). |
| DoT tracker on your target | **off** | Corruption, Bane of Agony, Immolate, Siphon Life and Bane of Doom on your target: time left when readable, "not on", or "hidden" plus when you last cast it on this target. Off by default because Forever hides target auras in combat. |
| Reminders | on | Out of combat only: no demon out, no Demon Skin or Demon Armor, no Healthstone, no Soulstone on anyone (when yours is ready), no weapon stone, your next demon quest. Quiet in combat, when dead and on a flight path. |
| Trainer note at level up | on | One chat line with the new spells waiting at your trainer, and one when a demon quest opens. |
| Consumables bar | on | Healthstone first, then food, drink, bandage, healing and mana potion: the best one you carry for your level, and that exact stack. Buff food is kept back. |
| Learn the Warlock screen | on | The three specs in plain words, demons made simple, Soul Shards and stones made simple, weapons by level and why wands matter, spells by level, class quests. |
| Needs attention panel | on | One small on-screen list; click it to open the window. |
| Minimap button | on | Opens the window. |

Everything that acts needs your click. One press is one action. Bar buttons change only out of combat; a bar switch
flipped in combat applies when combat ends.

## What it can't do (and why)

Forever gives addons no combat log, and other units' health, casts and auras are secret in combat. Inside instances
names and GUIDs are secret too. The details are in [docs/API-CHECK.md](docs/API-CHECK.md).

- **No DoT countdown in combat.** The tracker says "hidden" and when you cast it, never a guessed time left.
- **Demon health and mana can be hidden.** The Demon screen says "hidden" instead of guessing.
- **It never deletes shards.** Deleting items is restricted for addons, and that choice stays yours: the addon
  tells you how many you could delete.
- **Reminders run out of combat only**, because your auras are hidden from addons in combat.
- **Buttons only change out of combat** (Blizzard rule). In a fight they keep what they had; counts still update.

## Slash commands

| Command | What it does |
|---|---|
| `/ozzy` | Open or close the window |
| `/ozzy demons` · `learn` · `specs` · `shards` · `quests` · `settings` · `features` · `bars` · `news` · `about` | Open a screen |
| `/ozzy panel` | Show or hide the Needs attention panel |
| `/ozzy reset` | Move the bars, shard counter, DoT tracker and panel back to their default spots |
| `/ozzy debug` | Print what the addon reads right now (shards, soul bags, demon, stones, armor, imbue, features on) |

No key bindings, no `Bindings.xml`, no macros of yours are touched.

## For developers

```
Core/        Init, DB (SavedVariables), Features (one switch per feature), Boot (gated events, slash)
Data/        Warlock.lua (spells, stones, shard bags, demons and quests, specs, guides; every row sourced)
Modules/     Items, Spells, Stones, Shards, Demon, Consumables, Dots, Warlock (reminders, trainer), Attention
UI/          Widgets, SecureBar, Main, Panels/*, AttentionPanel, WarlockBar, ConsumablesBar, ShardCounter, DotFrame, Minimap
tests/       run.lua + wow_mock.lua (strict headless WoW mock)
tools/       install-dev.sh, check-data.lua
research/    NOTES.md, sources.md, ADDON-SURVEY.md (research/raw/ stays local)
docs/        API-CHECK.md (what the Forever API can read)
```

```sh
lua5.1 tests/run.lua                            # headless tests (luajit works too)
lua5.1 tools/check-data.lua                     # data and plain-text check
tools/install-dev.sh                            # copy into .../_forever_/Interface/AddOns/OzzysAddon
```

Releases are built by `.github/workflows/release.yml` (BigWigs packager: zip plus `release.json` for OmaForge) on a `v*`
tag. Tags and releases happen only with Tim's explicit OK. Before any tag, re-run `omaforge clients` and update
`## Interface` in both `.toc` files if it changed.

## License and credits

MIT, Nine Point Labs. Ozzy's Addon is an unofficial fan project, not affiliated with or endorsed by Blizzard
Entertainment. World of Warcraft and Warcraft are trademarks of Blizzard Entertainment, Inc.
