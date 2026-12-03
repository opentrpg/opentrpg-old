# ADR 0013 — Spanish glossary for system terms

**Status**: accepted (2026-11-21). Refines the language decision of
[ADR 0003](0003-srd-5-1-content.md).

## Context

The decision in force was "SRD content in English, UI in Spanish". In practice, the same screen
mixed both languages and named the same thing in two ways: "Human · Fighter 3" in the header and
"Guerrero (nivel 3)" in the class panel; an attack card with "Longsword", "1d8+3 Slashing" and
"Versatile" next to "Acción" and "Tirar daño". For a Spanish-speaking player at the table these are
words read all the time, not rules texts consulted now and then.

Translating all the content is not viable: the SRD and the private packs bring hundreds of long
rules texts, and the proper names (spells, features, feats, magic items) are what players look up
in their books. And nothing copyrighted can enter the repository.

## Decision

- **The system terms the interface shows often are shown in Spanish**, with a closed glossary
  indexed by the SRD `index` (`app/packages/dnd5e/lib/i18n/glossary.dart`): the 12 classes and
  their subclasses, the races and subraces, the 13 damage types, the weapon and armour properties
  and categories, the **mundane** weapons and armour, the 15 conditions (and concentration), the 8
  schools of magic, the sizes, the creature types, the languages and the coins (pc, pp, pe, po and
  ppt: copper, silver, electrum, gold and platinum; the API and the indexes keep the SRD
  abbreviations and the format comes from `formatCoins`).
- They are **single vocabulary terms** with the translation in common use in the Spanish-speaking
  community; none is copied from a copyrighted text. They are stored in lowercase when they follow
  another word ("1d8 + 3 cortante") and the interface applies the label capital ("Envenenado",
  "Espada larga").
- **Rules texts** (descriptions of spells, features, feats, items, creatures) and **the proper
  names of content** (spells, features, feats, creatures) stay as they come from the SRD or the
  pack. Magic items were the exception until the addendum of 2026-11-28: they are now also shown
  in Spanish (see below).
- **Magic items in Spanish** (addendum, 2026-11-28): at the user's request, the 362 SRD magic
  items (including their variants: "Arma +1", "Poción de curación mayor") are shown in Spanish
  from `glossaryMagicItems` (`app/packages/dnd5e/lib/i18n/magic_items_glossary.dart`, group
  `GlossaryGroup.magicItems`), with the original dimmed in the detail like the rest. They are
  recognised by their `index` or their name, whatever their category (the SRD magic weapons,
  armour and potions have category `Weapon`, `Armor` or `Consumable`). Search finds them by both
  names ("Bag of Holding" and "Bolsa de contención"): `itemSearchIndexes` adds their indexes to
  `alsoIndexes` from three letters and at most 200. A pack still gives its own with
  `localizedNames`.
- **Class features in the panels** (addendum, 2026-11-21): the SRD features that the combat panels
  name in Spanish ("Segundo aliento", "Oleada de acción") live in the glossary (`glossaryFeatures`,
  by the index of the base name: "Action Surge (1 use)" → `action-surge`), not written by hand in
  each panel. The panel and the Features tab show them the same way: the Spanish name with the
  original dimmed behind it ("Segundo aliento · *Second Wind*"); the SRD variants translate their
  parenthesis ("(2 usos)", "(1/descanso)", "(nivel 7)"). Options with a colon ("Channel Divinity:
  Turn Undead"), features without an entry and those from packs keep their name.
- **The original is never lost**: the compendium and item detail show it dimmed below the Spanish
  name ("Espada larga · *Longsword*"), and the compendium search finds by both names ("espada
  larga" and "longsword").
- **An index without a translation shows the original name**, never a blank or the key. It is
  looked up by `index` and, when there is none (attacks only carry the name), by the normalised
  name ("Crossbow, light" → `crossbow-light`); an item renamed by the DM does not match and is
  shown with its name.
- **Content packs**: optional field `localizedNames: { "es": "…" }` on classes, subclasses, races,
  subraces, items and conditions. The importer validates it (language codes, a line of ≤ 100
  characters, not in an `extends`), stores it in `LocalizedNamesJson` (migration
  `AddCatalogLocalizedNames`) and the catalogue returns it next to `name`. Item search queries it
  and accepts `alsoIndexes`, the glossary indexes that the app adds to a Spanish term.
- The app core does not know the glossary: the `GameSystemUi` contract gains `itemDisplayName`,
  `itemSubcategoryLabel` and `itemSearchIndexes`, which the 5e module implements (inventory,
  shops, campaign items).

## Consequences

- The combat screens, the header, the DM roster, the inventory, the shops, the compendium, the
  wizard and the level-up no longer mix "Fighter", "Human", "Longsword", "Slashing" or "Versatile"
  with Spanish.
- A test reads the indexes of the repository's SRD seed (`server/.../seed/srd`) and fails if a term
  of those groups is left without a translation; another guarantees that the unknown returns the
  original.
- The translations that already lived scattered (damage types, conditions, sizes, creature types,
  languages, class names of `classThemes`) come out of the glossary.
- Packs that want Spanish names declare them; without them, the pack's name is shown as is.
- If the interface ever supports another language, the glossary and `localizedNames` are already
  indexed by language code and by `index`.
