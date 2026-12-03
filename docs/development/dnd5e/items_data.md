# D&D 5e module: item data

## Facts and chips
- `dnd5eItemFacts` builds the rows of the item detail (rarity, attunement, weight, damage,
  versatile damage, range, properties, armor class, minimum strength, stealth). Each row names
  the fields it shows so the core page can mark overridden ones. Armor class reads "base + Dex
  mod." when the armor adds the Dexterity modifier, with the maximum when it has one.
- `dnd5eItemModifiers` shows the modifiers as `ModifierLines`. Servers that predate the
  structured modifiers only send the attack and damage bonuses; they are shown as modifiers too.
- `Dnd5eItemExtras` shows small chips: rarity, attunement, damage and armor class. Nothing when
  the item has none.

## Money and combat
- `formatMoney` writes copper with the coins of the glossary ("1 ppt 5 po 5 pp"; electrum is
  left out on purpose, "0 pc" for zero, a leading "-" for negatives). `parseGoldToCp` reads a
  gold amount ("15", "15.5", "15,5", "-2") into copper; null when it is not a finite number or,
  without `allowNegative`, is negative.
- `isCombatUsable` says whether an item matters in a fight: weapons, shields, armor,
  consumables, items with charges and items that add to attack or damage rolls.
- `maxAttunedItems` is the SRD limit of attuned items (3).

## Item form data
- `ItemFormData` holds the plain values of the item form: empty strings and null mean "not set".
  The form edits a template (homebrew, through `toInput`) or the overrides of an inventory or
  shop item (`toOverrides`). With a base template only the fields that differ from it are
  defined; without one every field that carries a value is. The loose attack and damage bonuses
  of old overrides arrive as modifiers.
