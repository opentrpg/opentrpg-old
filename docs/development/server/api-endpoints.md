# API endpoints and realtime hub

## Endpoint conventions

- Endpoint OpenAPI summaries and descriptions are developer documentation, written in English in the
  code. Texts shown to users (exception messages, hub errors, problem titles) live in the
  `Resources/Strings.resx` catalogs of `OpenTrpg.Core.Api` and `OpenTrpg.Core.Api.Abstractions`.
- `GameSystemFilters` scope the `/api/v1/systems/{systemId}/...` routes to campaigns of that system: a
  character or campaign of another system answers `404`. A missing character or campaign is left to the
  handler, which answers its own `404`.
- `ValidationFilter` validates every endpoint argument with a registered FluentValidation validator and
  returns a `400` ProblemDetails with camelCase field keys.
- Uploads are read with explicit limits (`RequestBodies`, `FileEndpoints.ReadUploadFormAsync`): `413` as
  soon as the limit is passed, `400` for a malformed multipart body or a missing file. Campaign archives
  are streamed to a temporary file deleted on close, so the ZIP is never held in memory. Content pack
  and fog uploads have their own limits besides the host-wide one.
- Content pack validation failures use the same shape as the pack errors (a list of `path: message`),
  also for a missing file or a bad form.
- Release publishing: multipart carries `file`; JSON has no file and uses `fileId` instead
  (`PublishReleaseForm` is documentation only; the endpoint reads the request itself).

## Caching

- The latest-release endpoint (`GET /api/v1/app/latest`) is never served stale.
- A published build never changes, and its download is anonymous so the APK can be installed from a
  browser.
- Stored files never change: clients cache them for a day.
- The fog mask URL is stable but the mask changes: clients revalidate with the ETag.

## User language

`UserDto` (`GET`/`PATCH /api/v1/auth/me`, login, admin user endpoints) carries `language` (nullable
tag such as `es` or `es-AR`). `PATCH /auth/me` accepts `language`: absent or null keeps it, an empty
string clears it (emails then fall back to English), anything not matching `^[a-z]{2,3}(-[A-Z]{2})?$`
answers `400`. `POST /api/v1/admin/users` accepts an optional `language` with the same rule; without
it the user takes the admin's request language. The users file carries `language` per user.

## Inventory removal

The quantity travels in the body (`{ quantity }`); `?quantity=` is accepted for clients that cannot
send a `DELETE` body.

## Public pages

The static pages (set password from the setup/reset emails, session attendance from the reminder emails,
first-boot setup) are opened from email links. Those carrying a secret token in the URL are never cached
and send `Referrer-Policy: no-referrer`. The public session endpoints are anonymous: the signed `token`
identifies the member and is the only credential.

## Authentication

JWT options are read lazily so configuration overrides (environment variables, tests) apply. WebSockets
and server-sent events cannot send an `Authorization` header from browsers, so SignalR passes the token
as `?access_token=`, accepted only on the hub paths.

## Realtime hub (`/hubs/campaign`)

- The hub only notifies (`ICampaignNotifier.PublishAsync(event, audience)`). `CampaignAudience` says
  who may receive it: the joined members of the campaign, a list of users, or both (`CampaignAnd`, used
  by `levelUp.granted` so the owner hears it even outside the campaign and still only once). Every
  event belongs to a campaign, including `invitation.received` and `membership.removed`.
- `message.read` (the first read of a secret message, `entityId` the message) goes to its sender only;
  `levelUp.seen` to the campaign's DMs and Owner only (`NotifyDmsAsync`).
- Delivery is per connection from `ConnectionTracker`, no SignalR groups: joined connections of the
  campaign whose user the audience reaches get the event with `prev`; connections of listed users that
  have not joined that campaign get it with `prev: null`.
- Envelope (`HubEvent`): `type`, `campaignId`, `characterId`, `entityId`, `at`, `seq`, `prev`, and `delta` only on a
  `character.updated` that changed nothing but tracking values (absent otherwise).
  `CampaignEventLog` keeps per campaign a counter and a ring of the last `Realtime:ReplayEvents`
  events (256) younger than `Realtime:ReplayMinutes` (60), with their audience. The counter starts at
  the server start time in microseconds, so a `seq` from a previous run is always older than the ring.
  `prev` is the last `seq` this connection was sent for that campaign: a client whose last `seq`
  differs knows it missed something, while events hidden from it leave no false hole.
- `JoinCampaign(campaignId, lastSeq)` returns the current `seq`. `null` is a fresh join. A `lastSeq`
  still covered by the ring replays to the caller, in order and with `prev` chained from `lastSeq`,
  only the events whose audience reaches the user; otherwise (too old, evicted, from before a restart
  or ahead of the counter) one `sync.gap` event with the current `seq` is sent instead.
- Tracking delta: `CharacterDeltaNotifier` (scoped `ICampaignNotifier`) asks the `ICharacterDeltaSource`s for a delta of
  each `character.updated` and attaches it to the event; the ring keeps it, so a replay sends the same delta to the same
  recipient. `CharacterDelta.For(userId)` picks per connection: the character's owner and the campaign's DMs get the
  full delta (`version`, `base`, `updatedAt`, `hitPointsCurrent` and `temporaryHitPoints` when they changed, `resources`
  as `{id, key, used}` of the uses that changed); everyone else gets `{version, base}`, since the list hides the hit
  points of other players' characters. `version` is `Character.Version` after the save and `base` its value before:
  a client patches only when it holds exactly `base`.
- D&D 5e source: `TrackingChangeCapture` reads the change tracker on `SavingChanges`. A character qualifies only when the
  save modified its `Character` row in `Version`/`UpdatedAt` alone (the version must move), its `Dnd5eCharacter` row
  in `HitPointsCurrent`/`TemporaryHitPoints` alone and its `CharacterResource` rows in `Used` alone; any other added,
  deleted or modified row with that `CharacterId` disqualifies it, and a row of the save that belongs to no character
  disqualifies every character. Conditions, death saves, exhaustion, spell slots, rests, levels and inventory always
  go without a delta. `Dnd5eDeltaSource` then builds the sheet, the party member and the owner's list line after the
  change and again with the tracking values put back, applies `Dnd5eDeltaPatch` to the second set and sends a delta
  only if the result equals the first: a value computed from hit points or uses that the patch does not cover (a
  formula, a companion rule) means no delta. `Character.Touch` keeps `UpdatedAt` to whole microseconds, the precision
  PostgreSQL stores, so the delta's `updatedAt` equals a later read.
- `version` is in the character detail, each roster entry and each 5e party member.
- Publishing and joining hold the campaign's gate, so `seq`, the ring, the replay and the per
  connection `prev` stay in one order; sends are awaited inside it.
- Inactive users are refused. Each user may keep at most `RealtimeOptions.MaxConnectionsPerUser`
  connections; `ConnectionTracker` (singleton) enforces it, remembers the campaigns each connection
  joined (removing a member forgets them) and closes every connection of a deactivated user. Failures
  are logged, never thrown.
- `OnDisconnectedAsync` is not called when `OnConnectedAsync` fails, so the slot is released there.
- The membership is checked again after joining in case it ended in between.
- `SignalRCampaignNotifier` logs and swallows failed sends: the change is already saved, the event
  stays in the ring and the next `prev` shows the client the hole.

## Backups

`deploy/backup.sh` writes a PostgreSQL dump and a files-volume archive to `deploy/backups` (run it from
the host cron) and prunes them after `BACKUP_RETENTION_DAYS` (14 by default). Values are read from `.env`
without sourcing it. Files are written to a temporary name and renamed at the end, so a partial copy never
looks valid. Compose names the volume `<project>_<volume>`; the project is `opentrpg`.
