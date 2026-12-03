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
