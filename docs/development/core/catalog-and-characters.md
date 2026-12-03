# Catalog and characters

## Catalog (`core/catalog`)
- Types every game system shares: the paged `{ items, total, page, pageSize }` envelope and the
  catalog sources (`GET /catalog/sources`): the base pack ("srd") and the content packs an
  administrator imported. The base pack is always enabled; `enabled` is only filled when the
  sources were asked for a campaign.
- `catalogRevisionProvider` is bumped by the core when the instance catalog changes (a pack is
  imported or deleted); `campaignCatalogRevisionProvider` per campaign when the packs the
  campaign enables change (its own save or the `campaign.updated` realtime event). The catalog
  providers of each system watch them and reload, so the core never knows the systems.
- The source list is kept alive (tiny, read by every chip); an error leaves the chips showing
  nothing instead of failing.
- A compendium keeps its search text, its `CompendiumFilter` (`campaignOnly` narrows to the packs
  the campaign enables, `source` keeps one source; an item without source counts as the base
  pack) and the campaign it was opened from (null: the main menu), each keyed by that campaign so
  both can be open at once. From a campaign the "only what the campaign enables" filter starts on.

## Characters (`core/characters`)
- The server sends one flat JSON per character (core fields and the system's fields at the same
  level). Core models keep the whole JSON in `raw`; each system reads its part from there. Parsers
  are tolerant: missing fields fall back to neutral values.
- Files: `character_summary`, `character_detail`, `change_request`, `rest_models`,
  `character_enums`, `json_parsing` (internal helpers); `models.dart` only re-exports the models.
- Enum labels (`CharacterStatus`, `ChangeRequestType`, `ChangeRequestStatus`) have no
  `BuildContext`, so they resolve their text through the device language (`characterStrings()`).
- A rest kind is an opaque key (the API value in lower case); the whole JSON of the request is kept
  as `payload` for the system. Labels and descriptions come from `GameSystemUi.restOptions` and
  `describeRest`; the core only runs the request and approval flow.
- `ChangeDetail` is the readable detail of a change request. The core declares the variants every
  system shares (removing an item, money adjustments, plain payload lines); a system adds its own
  (D&D 5e: sheet edits) through `GameSystemUi.describeChangeRequest`. `changeSummary` sums a
  detail up for a list and only lists what changes (a sheet edit may carry unchanged fields).
- `SheetSaveResult`: applied (200) or waiting for the DM (202).
