# D&D 5e infrastructure

Notes for `OpenTrpg.Systems.Dnd5e.Infrastructure`: the catalog importer, the content pack validator, the
repositories and the EF configuration of the module.

## Catalog and content packs

- The SRD 5.1 is the base content pack (format 1), embedded in the assembly from
  `server/src/Systems/Dnd5e/seed/srd-5.1.pack.json` (generated with `server/tools/SrdPack`). Content packs use
  the same format and are the only way definitions reach the catalog. Pack format: `docs/content-packs.md`.
- A pack is validated as a whole (`ContentPackValidator`): every problem is collected as `path: message`
  with the JSON path (`items[3].modifiers[0].kind`). Indexes are recorded with their path so the importer reports
  collisions with other sources. Messages are localized (`Pack...` keys of `Resources/Strings.resx`).
- A pack sees the SRD, the packs it requires and its own previous definitions. The pack's own classes, races,
  equipment categories and equipment pack contents are visible to its other sections.
- Write order: bulk insert (change tracking over thousands of SRD entities is the slow part); definitions with
  `Source` = pack id are replaced; races and classes are updated in place because other packs may have added
  subraces (`races[].extends`) or subclasses (`classes[].extends`) to them; item templates are upserted by index so
  inventory, shop and stash references survive. Dropped items are deleted unless something still uses them.
  Only the base pack defines skills.
- Translation packs (`kind: Translation`) take a separate path after the root checks
  (`ContentPackValidator.Translations*`): `TranslationTypes` maps each `translations` type to its pack model (for
  the `[TextField]` specs and nested children) and catalog entity (with its key: `Index`, `SetId` for option sets,
  `Key` for roll tables). The targets are loaded from the database (`Dnd5eCatalogSystem.Translations`) or, in the
  standalone validator, from the loaded packs' rows (`StandaloneTranslationTargets`). Each entry is checked field by
  field against the stored row (label counts and map keys come from it) and turned into the patch stored in
  `CatalogTranslations`. Importing one deletes any content rows with its id; importing a content pack clears any
  translation rows with its id.
- References that need the whole pack (spells, options, sets, item indexes in starting equipment and trinkets,
  option costs, `after` ordering, expanded spell lists, companion creatures) are collected while validating and
  checked at the end, once every definition of the pack is known.
- Text format (`docs/content-packs.md`, "Text format"): the text helpers take a `TextKind`. `Paragraphs` and the
  prose strings are `Rich`; everything else defaults to `Plain`. `CheckText(path, text, kind)` and
  `CheckTexts(entries, kind)` are the single entry point, so a walker over other languages can call them per
  text. The scanning is `Domain/Catalog/RichText` (grouping of list entries, per-line and per-block checks,
  links); the validator maps its issues to `Pack...` messages and checks the collected links at the end against
  `PackLinkTargets` (own rows plus `ContentPackContext.LinkTargets`, the SRD and `requires` without the pack's
  previous rows). Creature descriptions are stored joined with `RichText.Join` (`\n` inside a table or list,
  `\n\n` between blocks).
- Index collisions: a subclass must not hide a class index (nor the reverse); the rest are reported per source.
  `ContentPackCollisions` holds the rule; the importer feeds it database rows and the standalone validator the
  rows of the packs it validated.
- Provenance: each element resolves its `provenance` over the root `defaultProvenance` key by key while it is
  validated and keeps the result as JSON in the nullable `ProvenanceJson` column of its table (`null` when nothing
  is declared); item templates carry the same column in the core. The root `edition` and `releasedOn` go to the
  core `ContentPacks` row.
- Reimport changes: `PackElements` serializes the parsed pack without nulls and hashes every element with an
  `index` (SHA-256, first 8 bytes, the `index` itself left out so a rename with the same content is not a change);
  `classes`, `races` and `optionSets` give their nested `subclasses`, `subraces` and `options` their own entries.
  The validator keeps that map (`Elements`) and the checked `renames`. `PackDiff` compares it with the installed
  `ElementsJson`; `PackUsages` finds the characters that use removed, changed or renamed elements (columns of the
  character, class levels, spells, companions, active picks of the choices, inventory items by template).
- On import (inside the core transaction, before the catalog is written) `PackRenames` moves the references with
  bulk updates (the item template keeps its id and takes the new index, snapshots of every type move too) and
  `PackSnapshots` records, for every use in `ContentSnapshot.Types` (feats, options, classes, subclasses, races,
  subraces, backgrounds, spells, creatures, items), the hash the character had (`Dnd5eCharacter.ContentSnapshotsJson`,
  `[{ type, index, hash, at }]`). Snapshots whose hash equals the new version's are dropped, so content that comes
  back clears them.
- Standalone validation (`StandalonePackValidator`, public for `server/tools/PackValidator`): validates the
  embedded SRD as the base pack against an empty context, then each pack against a `ContentPackContext` built in
  memory from the rows of the packs already validated (`StandalonePackContext`, the same queries as
  `Dnd5eCatalogSystem.LoadContextAsync` over lists). Deserialization, the validator, collisions and the error
  cap are the importer's. `StandalonePackSchema` exports `docs/content-pack.schema.json` from the `Pack*Json`
  models with `JsonSchemaExporter` (object types hoisted to `$defs`; converter types described by hand).
- Item overrides (`itemOverrides`): the catalog item template itself carries the active description, so every read
  path sees it. `ItemDescriptionOverride` rows remember who overrides what and the original description, which
  survives chains of overrides. The most recent import wins (ties by pack id). When the base pack re-imports its
  items the overrides are applied again.
- Level choices: explicit choices of a class replace generated ones (same key or kind at that level; a subclass
  choice at any level). Progressions without slots (hitPoints, ritualsOnly) carry highest spell level by class
  level, hitPoints also its resource and cost. A class that only knows cantrips may get spellcasting from a
  subclass.
- Spell flags `Ritual` and `Concentration` are normalized from the flag or from the casting time and duration text.
- Pack sounds (`ContentPackValidator.Sounds`, `OggOpus`): `data` is decoded from base64 with a size guard before
  decoding; `OggOpus.Read` walks the Ogg pages without checking CRCs, requires `OggS` at offset 0 and `OpusHead`
  as the first packet, and takes the duration from the granule position of the last page minus the OpusHead
  pre-skip, at 48 kHz. Rows go to `CatalogSounds` (bytes in `Data`, `bytea` on PostgreSQL, sha256 hex for the
  ETag) and `CatalogEventSounds` (`Source`, `Event`, `SoundIndex`); both are replaced per source on reimport.
  `sound` references from features, options, feats and spells are columns; on items, the `sound` key of the item
  system data. References resolve against the pack and the `requires` reach like conditions (`Sounds` in the
  context). The lists follow the catalog scope; the bytes lookup by index does not. Sounds are an element type (`sounds`) in the pack element hashes, so a changed file shows as changed.

## Repositories

- List and search queries follow the request catalog scope (SRD, packs enabled by the campaign, homebrew). Lookups
  by index do not, so a character keeps resolving what it already has when a pack is disabled; this is also why a
  companion keeps its statblock.
- Class indexes live in a JSON text column that cannot be queried portably (PostgreSQL and SQLite). The SRD has
  about 320 spells, so class and tag filters and paging run in memory.
- Same roll or key in several packs: the most recently imported pack wins.
- `CreatureCatalog` resolves `sameAs` on every read: a pack creature whose `sameAs` names a base creature is left
  out of the list, and a lookup of its index returns the base creature with the pack index (and `sameAs` set). The
  list keeps companion-only creatures; the search handler hides them unless asked, the wild shape list and the
  encounter leave them out, and companion closed lists offer them.
- Creature `usage` (recharge on a roll, or `max` with a recharge value) is validated in
  `ContentPackValidator.CreatureUsage` and kept inside the creature `DataJson`; companions copy it from the creature
  action onto their attacks. Nothing spends or recovers it.
- Companions are ordered in memory (SQLite cannot order by `DateTimeOffset`).

## Persistence

- Catalog tables of packs have no foreign keys: every source replaces only its own rows and entries are resolved
  by index (options in sets, level choice rules in classes of other sources, trinkets, roll tables, item
  overrides).
- The 5e part of a character lives in `Dnd5eCharacters`, keyed by the core character (required 1:1, deleted with
  it).

## Campaign archive

The 5e contributor writes `system/dnd5e.json`: the campaign rules (one set per campaign) and the 5e sheet of every
character. Catalog content travels by index only. Item enhancements point at inventory entries: their ids are
rewritten and those not imported are dropped.
