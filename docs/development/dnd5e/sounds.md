# D&D 5e module: pack sounds

Client side of the pack sounds (server: see `docs/content-packs.md`, "Sounds"). It loads
and caches the sounds; what plays and when stays in core alerts
([../core/alerts.md](../core/alerts.md)).

## Wire (`sounds/pack_sounds_repository.dart`)
- `GET /api/v1/systems/dnd5e/catalog/sounds?campaignId=` -> `PackSound` (`index`, `name`,
  `format`, `durationMs`, `sha256`, `url`, `source`), through `getCached`, so the list survives
  offline.
- `GET .../catalog/event-sounds?campaignId=` -> `EventSound` (`event`, `sound`, `source`).
  `CampaignSounds.of` keeps only events whose name is an `AlertCue.id` (`level-up`, `rest`,
  `message`, `request`, `approved`, `rejected`, `turn`, `shop`, `activation`, `dice`, `spend`,
  `recover`, `damage`, `heal`, `down`, `concentration`); other names are ignored.
- `GET .../catalog/sounds/{index}`: bytes; the strong ETag (quoted sha256) is the cache key;
  `If-None-Match` is sent only to revalidate a sound outside the campaign's list and a `304`
  keeps the cached file.

## Cache (`sounds/pack_sound_cache.dart`)
- Files live in `FileDiskCache.cacheDirectory('pack_sounds')` (the temporary directory, like
  `file_cache`), named by sha256. A listed sound whose file exists is never downloaded again.
- `manifest` in the same directory maps each loaded campaign to the hashes it lists and the time
  it was loaded. Each load rewrites its entry, drops entries older than 30 days and deletes every
  file no remaining entry lists.

## Resolution (`sounds/pack_sounds.dart`)
- `PackSounds.load(campaignId)`: both lists, prefetch of the event sounds (at most 2 MB per pack),
  prune. `campaignPackSoundsProvider(campaignId)` runs it and reloads when
  `campaignCatalogRevisionProvider` is bumped (`campaign.updated`). No polling.
- `PackSounds.resolve(campaignId, cue:, elementSound:)`: the element's sound index, then the
  campaign's event sound for the cue; the first one with a local file wins; null means the
  built-in cue. Element sounds outside the campaign list are still fetched by index (the server
  serves any imported pack) and revalidated with their last ETag; offline the cached copy is used.
- `Dnd5eCampaignUi` implements `campaignSounds` and `resolveSound` with these providers.
- Every network or disk error resolves to null (built-in cue), silently.

## Game cues (`sounds/change_cue.dart`, `session/player_notices.dart`)
- `dnd5eChangeCue(before, after)` (the module's `changeCue`): HP dropping to 0 -> `down`; HP plus
  temporary HP lower -> `damage`; HP higher -> `heal`; else a resource with fewer uses spent ->
  `recover`. Core calls it only for realtime deltas on an own character that this device did not
  cause ([alerts](../core/alerts.md), "Game cues").
- The character controller plays `spend` (slot, resource, a cast with a slot), `recover` (restore
  of a slot or resource), `concentration` (lost concentration) and `activation` (a concentration
  spell or one with a duration) through `cue(AlertCue)`.
- `dnd5ePlayerNotice` builds the level, rest, new day and turn rows; the turn reads the encounter
  (`GET .../encounter`) and only names an own active combatant.
