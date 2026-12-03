# ADR 0013 — Spanish glossary for system terms

**Status**: accepted (2026-11-21). Refines the language decision of
[ADR 0003](0003-srd-5-1-content.md).

## Context

The interface is in English (the `en` catalogs are the source of truth) with a Spanish translation
(`es`), chosen by the device language. Rules content comes from the SRD and the packs in English.
Without a glossary, a Spanish screen would mix both languages and name the same thing in two ways:
a class panel in Spanish next to "Fighter", an attack card with "Longsword", "Slashing" and
"Versatile". For a Spanish-speaking player at the table these are words read all the time, not
rules texts consulted now and then.

Translating all the content is not viable: the SRD and the private packs bring hundreds of long
rules texts, and the proper names (spells, features, feats) are what players look up in their
books. And nothing copyrighted can enter the repository.

## Decision

- **In Spanish, the system terms the interface shows often are translated** with a closed
  glossary indexed by the SRD `index` (`app/packages/dnd5e/lib/i18n/glossary.dart`, data in
  `i18n/glossary_es/`): classes and subclasses, races and subraces, damage types, weapon and
  armour properties and categories, **mundane** weapons and armour, conditions (and
  concentration), schools of magic, sizes, creature types, languages and coins (the API and the
  indexes keep the SRD abbreviations; the format comes from `formatCoins`). In English the SRD
  name is shown.
- They are **single vocabulary terms** with the translation in common use in the Spanish-speaking
  community; none is copied from a copyrighted text.
- **SRD magic items** are translated too (`glossaryMagicItems`, `magic_items_glossary.dart`),
  recognised by their `index` or their name whatever their category. Search finds them by both
  names: `itemSearchIndexes` adds their indexes to `alsoIndexes`.
- **SRD class features named in the panels** come from `glossaryFeatures` (by the index of the
  base name), not written by hand in each panel; the panel and the Features tab show them the
  same way. Features without an entry and those from packs keep their name.
- **SRD monsters** are translated too (`glossaryMonsters`, `glossary_monsters.dart`, data in
  `glossary_es/monsters_*.dart`), by their `index` or their name (the SRD form names such as
  "Werewolf, Human Form" fold to their index): the compendium, the add-creature search and the
  encounter list show them in Spanish, and both searches also match the Spanish name on the full
  creature list the app already has, so the server does not need them. A combatant renamed by the
  DM keeps its name.
- **Rules texts** (descriptions of spells, features, feats, items, creatures) and **the proper
  names of spells, features and feats** stay as they come from the SRD or the pack.
- **The original is never lost**: the compendium and item detail show it dimmed next to the
  translated name, and the compendium search finds by both names.
- **An index without a translation shows the original name**, never a blank or the key. It is
  looked up by `index` and, when there is none (attacks only carry the name), by the normalised
  name; an item renamed by the DM does not match and is shown with its name.
- **Content packs** bring their translations in `localized` on every element
  (`{ "es": { "name": "…", "description": [...] } }`, [content-packs.md](../content-packs.md)); the
  server resolves them by `Accept-Language` and returns `language` and `original` next to the
  resolved texts. The app uses the glossary only when an element comes back with a `language`
  other than the device language and no `original` (the server had no translation); otherwise the
  server's name wins.
- The app core does not know the glossary: the `GameSystemUi` contract has `itemDisplayName`,
  `itemSubcategoryLabel` and `itemSearchIndexes`, which the 5e module implements (inventory,
  shops, campaign items).

## Consequences

- A Spanish screen does not mix "Fighter", "Longsword" or "Slashing" with Spanish text.
- A test reads the indexes of the repository's SRD seed and fails if a term of those groups is
  left without a translation; another guarantees that an unknown term returns the original.
- Packs that want Spanish names declare them; without them, the pack's name is shown as is.
- Another interface language needs its own glossary data; `localized` is already indexed by
  language code. Details: [glossary.md](../development/dnd5e/glossary.md).
