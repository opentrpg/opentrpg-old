# D&D 5e module: catalog data and formatters

## Models
- The catalog models read `/api/v1/systems/dnd5e/catalog` by hand. Every parser is tolerant:
  missing or null fields fall back to empty values, and a few fields accept more than one wire
  shape (a string or an object with a `name`). The shared readers are in `json_readers.dart`;
  `models.dart` only re-exports the model files.
- `json_readers.dart`: `jsonStrList` accepts a lone string as a one-element list;
  `jsonStrItems` only reads real lists (used by the item models); `jsonName` reads a name that
  arrives as a string or as `{index, name}`; `titleFromIndex` turns a slug into a display name.
- Translations: the server resolves every text by `Accept-Language`, so `name`, `description`
  and the other text fields already arrive in the shown language. Every catalog model also reads
  `language` (the language the name resolved to) and `original` (core `ContentOriginal`:
  `{ language, name, description?, … }`, null when nothing differs); `originalName`
  (`originalTitle` for rules) is the original name, or the name itself. Classes, subclasses,
  races, subraces, conditions and items add `displayName`: the server name, or the glossary term
  when the server had no translation (ADR 0013, [glossary.md](glossary.md)).
- Nested names (class resources, starting items, background tables, creature traits and actions,
  item modes, option details' sets) arrive resolved; those the app shows next to their element
  also carry `originalName` (null when unchanged), as do the sheet's resources, counters, counter
  actions, attacks and modes, entities and grants, companion archetypes and the level-up and
  retraining options and features. Widgets show it dimmed (`NameWithOriginal`) only when it
  differs. Starting items with an `originalName` skip the glossary. Panel rows carry `localized`,
  which the app ignores.
- `source` is "srd", "homebrew" or the id of a content pack; null when the server does not send
  it. `trigger` of a feature is the one-line "when it activates" text of content packs.
- Content packs bring more than the SRD: class description, spellcasting, multiclassing and
  resources (`ClassSpellcasting`, `ClassMulticlassing`, `ClassResource`), subrace languages,
  choices and resistances, height and weight tables, spell tags and expanded subclass lists,
  background tables and roll tables. The SRD classes leave those fields null or empty.
- A subclass nests its features under `levels[].features`; a flat `features` list is also
  accepted. They are flattened and sorted by level with a stable sort (the original order breaks
  ties), each feature carrying the level it is gained at. Levels without their own feature list
  fall back to the class feature list grouped by level.
- `ClassSpellcasting.progression` is "full", "half", "third", "pact", "table" (own slot table),
  "hitPoints" (no slots, each spell costs hit points) or "ritualsOnly". `preparation` is
  "prepared" or "known".
- Spell damage is flattened for display (`damageText`): `{dice, type}` or plain text. Damage by
  slot level (`damage.atSlotLevel`), by character level for cantrips and healing by slot level
  are maps from level to dice; `MOD` in a heal expression stands for the spellcasting modifier.
  JSON keys are strings, so they are converted to ints.
- `HeightWeightTable` (a race's height and weight table): height = base + height roll (inches); weight = base +
  height roll x weight roll (pounds). Modifiers are dice expressions or whole numbers. No
  mechanical effect. A subrace table replaces the race one (`RaceDetail.heightWeightFor`).
- Starting equipment is structured: items, "any martial weapon" picks by equipment category
  (with `proficientOnly` for kits of artisan's tools), option groups, and an alternative
  starting wealth (`StartingGold`: dice and a gold multiplier). An item without `templateId`
  does not resolve against the catalog and cannot be added to the inventory.
- Roll tables (`RollTable`) read a typed result as a number from 1 to the faces of the die; on a
  d100 "00" and "0" mean 100. Trinkets only exist when a content pack defines the table.
- Creatures (`beast_models.dart`, `beast_detail.dart`) have their own tolerant readers in
  `beast_json.dart`. Speeds print in the fixed order walk, burrow, climb, fly, swim. They come from
  `/catalog/creatures` (`CatalogRepository.creatures` and `creature`): the compendium tab and the
  encounter picker list every creature but the companion-only ones, the open companion picker asks
  for `type=beast`.

## Item fields
- `Dnd5eItem` (`items/dnd5e_item.dart`) reads the D&D 5e part of the core `EffectiveItem` from
  its raw JSON once and caches it. The flat attack and damage bonuses (`attackBonus`,
  `damageBonus`) are folded into the modifiers by the item facts when no modifier of that kind exists.
- `ItemOverrides.system` holds the D&D 5e fields of an override under their wire names; a null
  `modifiers` keeps the template's modifiers and an empty list removes them all.
- `ItemTemplateInput` always sends `modifiers`: an empty list removes the modifiers of an edited
  template. Null fields are not sent.
- `canEquip` is a hint for the equip action (the server answers 400 otherwise): weapons, armor,
  shields and magic items, plus any non-consumable item that does something while worn.
- `itemRarities` lists the API spellings; the label comes from `rarityLabel`.

## Formatters and localization
- The text helpers take a `Dnd5eLocalizations l` first: `abilityLabel`, `rarityLabel`,
  `spellLevelLabel`, `ruleCategoryLabel`, `spellProgressionLabel`, `spellPreparationLabel`,
  `rechargeLabel`, `resourceMaxLabel`, `itemModifierKindLabel`, `describeItemModifier`,
  `formatBeastSpeeds` and `dnd5eItemFacts`. Unknown API values are returned as they come.
- Coins and prices use the coin labels of the glossary in the device language (`formatCostCp`,
  `formatShortfallCp`).
- Callers without a context (the `GameSystemUi` overrides, change details of a change request
  and the level-up validation of an ability increase) use
  `lookupDnd5eLocalizations(deviceLocale())`.
