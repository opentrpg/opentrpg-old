# Content packs (Core.Application)

- A catalog scope is the set of sources a use case can see: the base packs of the campaign's system,
  the packs enabled in the campaign and its homebrew. The global scope (no campaign) is the base
  packs plus every imported pack. `CatalogScopeContext` holds the scope of the current request;
  without one, no filter applies.
- Pack files are limited to 20 MB; a campaign enables at most 50 packs. The base pack is always
  active, is never deleted (409 `base-pack`) and is ignored when enabling packs.
- Enabling packs answers 400 `unknown-pack` for a pack that does not exist or belongs to another
  system, and 400 `missing-requirement` when a pack's `requires` are not enabled too.
- `ContentPackInvalidException` lists every problem as `path: message`; the messages come from the
  importer and are localized there.
- Deleting a pack keeps character indexes: characters show the content as missing.
- `ContentPack` stores the pack's optional `Edition` (≤ 40) and `ReleasedOn` (`date`); the admin list
  (`ContentPackDto`) and the campaign list (`CampaignContentPackDto`) return them, `null` when absent.
- `CatalogProvenance` (Core.Domain) is the generic `{ book, edition, page }` of a catalog element, stored as
  JSON (`ProvenanceJson`) and returned as `provenance` (or `null`) by the catalog DTOs, items included.
- Reimport report: `IContentPackImporter.PreviewAsync` (`?dryRun=true`) and `ImportAsync(json, confirm)`
  ask the system for a `PackChangePlan` (`ICatalogSystem.PlanPackAsync`: validation, diff and affected
  characters with their campaign id and player; each use carries the element name); Core adds the campaign names (`ContentPackReportDto`) and throws
  `ContentPackConfirmationRequiredException` (409 `import-affects-characters` with `report`) when the
  plan affects characters and `confirm` is false. The endpoint shapes that 409 itself, since the
  generic `AppException` handler has no payload.
- `ContentPack.ElementsJson` holds `{ type: { index: { hash, name, names? } } }` of the installed version
  (`names`: the `localized` names by language; `ContentPackElement.LocalName` picks the request's)
  (`ContentPackElements` in Core.Domain); the system returns it in `PackImportResult.ElementsJson`.
  A pack-level map instead of a column per catalog table: one place for every section, items
  included, names for removed elements and no change to the SRD equivalence snapshot.
- Translation packs (`ContentPack.Kind = Translation`): their texts live in the core table
  `CatalogTranslations (Source, Language, TargetSource, ElementType, ElementIndex, Json)`, one row per
  translated element, written by the system through `ICatalogTranslationStore` (delete then insert by
  `Source`) and deleted by the registry with the pack. `Requires` holds the `translates` packs, so the
  usual enable and delete checks cover them; the DTOs expose them as `translates` with `kind`.
- `Json` is a structural patch: `{ texts?, children?: { name: patch | { entries: { key: patch } } } }`.
  `TranslatedEntity` (Core.Domain) applies it to a loaded catalog row by reflection: `texts` merge into
  `LocalizedJson[language]`, children are found in the row's `*Json` columns (the column named after the
  child, a property of that column's root object, or a property of any column root) and get their texts in
  their own inline `localized`. List entries match by `key`, `index`, `id` or `name`, and by position
  only when the entries have none of them. The validator uses the same lookup, so what validates applies.
- Applying: `CatalogTranslationCache` (singleton) holds every row ordered by pack import time, reloaded
  at startup and after every import or delete (one process; no cross-instance invalidation). A singleton
  `CatalogTranslationInterceptor` (EF materialization) hands every no-tracking entity to the request's
  `CatalogTranslationOverlay`, which merges the rows of the requested languages whose translation pack
  and target pack are in the current `CatalogScope` (all installed ones without a scope). The merge puts
  translation-pack texts over the inline ones, so the usual per-field resolution gives: translation packs,
  then inline `localized`, then the original; the last imported pack wins. Systems declare which entity
  types are translatable through `ICatalogTranslationEntities`. A request costs no query: the cache is
  bounded by the installed translations. Tracked queries are never touched, so writes never persist
  translations.
- Search text: `SearchText text NOT NULL default ''` on `ItemTemplates`, `CatalogSpells`, `Dnd5eCreatures` and
  `Dnd5eRules` (the catalog types with a search; feats, options, backgrounds and features have none). It holds the
  folded names (rules: title and tags) of the original, the inline `localized` blocks and every translation-pack row
  targeting the element, in every language. Systems list the fields through
  `CatalogTranslationEntity.SearchFields`. `ICatalogSearchIndex` (core) has `Prepare` (own texts, before insert) and
  `RebuildAsync(sources)`, which reloads the rows of those sources tracked (no overlay), recomputes and saves only
  what changed. The registry calls it inside the import or delete transaction: for a content pack its own id, for a
  translation pack its old and new `translates`; the system calls it for the base pack on seed. Searches use
  `SearchText.Contains(folded term)` (`instr`/`strpos`, same on SQLite and PostgreSQL); creatures and rules filter
  the column in memory. The column includes translation packs not enabled in a campaign: the match only decides
  which rows of enabled packs are listed, never what text is shown, and those names are visible in the global
  compendium anyway, so filtering per campaign was not worth a per-row language/source structure.
- Reimport report: `translationsWithoutTarget` covers the types tracked in `ElementsJson` plus class features,
  reference entries and option sets, which are compared with the new pack's rows and named from their installed rows.
