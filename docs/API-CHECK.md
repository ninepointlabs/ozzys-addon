# What the WoW Forever addon API can read (Warlock)

Checked 2026-12-12 for Ozzy's Addon v0.1.0. Nothing here was tested in game.

## How this was checked

- **Client:** Forever 1.60.1, Interface 16001, `WOW_PROJECT_ID 18` (same as the sister addons; `omaforge clients` reported
  1.60.1.71346 for Gunnar's v0.2.0 release on the same day).
- **Blizzard's generated API docs** for that build: the `forever` branch of
  [Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source/tree/forever), commit `733304d` ("1.60.1 (71346)",
  2026-12-09), files `Blizzard_APIDocumentationGenerated/{Container,Item,UnitAura,Spell,SpellBook,PetInfo}Documentation.lua`
  and `UnitDocumentation.lua`. The flags below are copied from there.
- Calls the Hunter addon already checked (bag scans, tooltips, quest completion, secure macro buttons) are reused as they
  are; see `gunnars-addon/docs/API-CHECK.md`.

Legend: **Yes** = plain data. **Partly** = can be secret (the addon treats a secret as unknown and says "hidden").
**Verify** = should work; only an in-game test can confirm.

## Summary

| Need | Readable? | How |
|---|---|---|
| Soul Shard count | **Yes** | Bag scan for item 6265 (`C_Container.GetContainerItemInfo`, flags: SecretArguments only). |
| Soul bag and its free slots | **Yes** | `C_Container.GetContainerNumFreeSlots(bag)` returns `numFreeSlots, bagFamily`, no secret return. Soul bag = family bit 4; fallback: item class 1 subclass 1, then the shard bag ids in the data. **Verify** the family bit on Forever. |
| Room for a new shard | **Yes** | Free slots in normal (family 0) bags plus soul bags. |
| Stones in bags | **Yes** | Bag scan by item id, then by item name (in case Forever uses new ids). |
| Create spell rank known | **Yes** | `C_SpellBook.IsSpellKnown(id)` (SecretArguments only). Every rank is named "Create Healthstone" etc. on Forever, so a rank is claimed only from its id; by name, `/cast` lets the game pick the highest rank. |
| Soulstone cooldown | **Yes** | `C_Container.GetItemCooldown(itemID)`, no secret return. |
| Soulstone on someone | **Partly** | `C_UnitAuras.GetAuraDataBySpellName(unit, "Soulstone Resurrection", "HELPFUL")`: SecretWhenUnitAuraRestricted. Read out of combat only; hidden = no reminder. |
| Your armor (Demon Skin, Demon Armor) | **Partly** | Same aura call on `player`. Out of combat only. |
| Weapon imbue on your main hand | **Verify** | `GetWeaponEnchantInfo()` (classic global; `C_Item.GetWeaponEnchantInfo` in the docs returns a table). Unknown = no reminder. |
| Demon out | **Yes** | `UnitExists("pet")` (SecretArguments only), `HasPetUI()`, event `UNIT_PET`. |
| Which demon | **Partly** | `UnitCreatureFamily("pet")`: SecretWhenUnitIdentityRestricted. Fallback: your own last summon from `UNIT_SPELLCAST_SUCCEEDED` (player). Never guessed. |
| Demon health and mana | **Partly** | `UnitHealth` has **SecretReturns**; `UnitHealthMax`, `UnitPower`, `UnitPowerMax` are secret when restricted. Numbers show only when readable, else "hidden". |
| Your health and mana (Life Tap hint) | **Partly** | Same calls on `player`; the hint shows only out of combat and only when readable. |
| DoTs on your target | **Partly** | `GetAuraDataBySpellName("target", name, "HARMFUL|PLAYER")`: SecretWhenUnitAuraRestricted (in combat). Readable: time left; hidden: "hidden" plus "cast N s ago" from your own cast event when the target's GUID is readable. |
| Your own casts | **Yes** | `UNIT_SPELLCAST_SUCCEEDED` for `player` with the spell id (the Hunter addon relies on the same). |
| Target GUID | **Partly** | `UnitGUID("target")` is secret in instances; then no "cast N s ago". |
| Quest done | **Yes** | `C_QuestLog.IsQuestFlaggedCompleted(id)`; Mark done by hand as a fallback. |
| Use or create a stone, summon, Life Tap | **Yes (one press)** | Secure buttons with the addon's own macrotext (`/use bag slot`, `/use [@target,help,nodead] bag slot; [@player] bag slot`, `/use bag slot` + `/use 16` for a weapon imbue, `/cast Name`). Attributes change only out of combat. |
| Delete a shard | **No** | `DeleteCursorItem` and `C_Item.DeleteItem` are HasRestrictions. The addon never deletes; it suggests. |
| Combat log | **No** | Not available to addons on Forever. Nothing in the addon uses it. |

## Gaps

1. DoT time left is hidden in combat. The tracker says "hidden" and how long ago you cast it on this target; it never
   counts down a guess (a DoT can be resisted or dispelled).
2. Demon health and mana may always be secret (`UnitHealth` has SecretReturns). The Demon screen then says "hidden".
3. Which demon is out may be secret; the addon falls back to your own last summon.
4. Party members' Soulstones are visible only out of combat; in a raid the addon does not look.
5. Item and spell names are matched in English (stone names, "Well Fed", "while eating").
