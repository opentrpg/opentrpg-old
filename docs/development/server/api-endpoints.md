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

- The hub only notifies (`ICampaignNotifier`). Every connection joins `user:{id}` on connect and
  `campaign:{id}` through `JoinCampaign` once membership is checked.
- Inactive users are refused. Each user may keep at most `RealtimeOptions.MaxConnectionsPerUser`
  connections; `ConnectionTracker` (singleton) enforces it, remembers the campaign groups of each
  connection so a removed member can be taken out of them, and closes every connection of a deactivated
  user. Failures are logged, never thrown.
- `OnDisconnectedAsync` is not called when `OnConnectedAsync` fails, so the slot is released there.
- Group membership is marked before joining so a concurrent removal finds the connection, and checked
  again afterwards in case the membership ended in between.
- `SignalRCampaignNotifier` logs and swallows failed sends: the change is already saved and clients
  catch up on their next fetch.

## Backups

`deploy/backup.sh` writes a PostgreSQL dump and a files-volume archive to `deploy/backups` (run it from
the host cron) and prunes them after `BACKUP_RETENTION_DAYS` (14 by default). Values are read from `.env`
without sourcing it. Files are written to a temporary name and renamed at the end, so a partial copy never
looks valid. Compose names the volume `<project>_<volume>`; the project is `opentrpg`.
