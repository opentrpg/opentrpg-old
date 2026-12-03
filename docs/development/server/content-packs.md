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
  characters with their campaign id); Core adds the campaign names (`ContentPackReportDto`) and throws
  `ContentPackConfirmationRequiredException` (409 `import-affects-characters` with `report`) when the
  plan affects characters and `confirm` is false. The endpoint shapes that 409 itself, since the
  generic `AppException` handler has no payload.
- `ContentPack.ElementsJson` holds `{ type: { index: { hash, name } } }` of the installed version
  (`ContentPackElements` in Core.Domain); the system returns it in `PackImportResult.ElementsJson`.
  A pack-level map instead of a column per catalog table: one place for every section, items
  included, names for removed elements and no change to the SRD equivalence snapshot.
