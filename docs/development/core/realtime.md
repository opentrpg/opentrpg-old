# Realtime (`core/realtime`)

## Hub
- `RealtimeHub` is the connection to `/hubs/campaign`, one per app, following one campaign at a
  time. `SignalRRealtimeHub` implements it; tests use a fake. `campaignId` is set synchronously by
  `connect`, before the connection completes.
- The JWT goes in the `access_token` query parameter. Negotiate and every reconnection take it from
  `SessionRenewal.validToken`, the same renewal the HTTP client uses, so a token about to expire is
  renewed first. A `401` from the hub (`HttpError` 401) calls `onUnauthorized`, which renews the
  session, and the hub tries once more with the new token before it reports `disconnected`.
- Nothing can leave the hub stuck: `start` and the join give up after `startTimeout`, a
  reconnection longer than `reconnectingTimeout` is abandoned (the package's attempts have no
  timeout and may hang on a dead route) and `restart` (network change) throws the connection away
  without waiting. Each time the hub ends `disconnected`, `CampaignRealtime` retries with its own
  growing delays and always a brand-new connection (new sockets, new DNS lookup).
- The hub only emits a status when it changes, so `CampaignRealtime` adopts the hub's status after
  every connect or restart, and a failed attempt that ends after a newer one already connected
  takes the live status instead of scheduling a retry. Its state never lags behind the hub.
- Keep-alive 15 s and server timeout 30 s: the server closes a client it has not heard from in
  60 s, which must be at least twice the keep-alive; the client timeout must be at least twice the
  server ping.
- `HubLink` is the part of `HubConnection` the hub uses, so tests replace it (`HubLinkFactory`).
- TLS: the package clients are plain `dart:io`, so they inherit the user CAs of
  `HttpOverrides.global` (`trust_store.dart`). A certificate pinned for the server host is accepted
  by running the connection inside a zone with `PinnedHttpOverrides`.
- `probe` opens throwaway connections trying WebSockets, ServerSentEvents and LongPolling in that
  order and answers with the first that connects; it does not touch the campaign connection.
- `signalr_hub_connecting.dart` is a `part` because connecting, joining and wiring the callbacks
  use the private state of the hub.
- `HubLink.invoke` takes nullable arguments; the package only accepts `List<Object>`, so
  `SignalRHubLink` sends `null` as an object whose `toJson` is `null`.

## Sequence (`event_sequence.dart`)
- The server numbers the events of each campaign (`seq`) and sends with each the previous `seq`
  that connection got (`prev`); see the server notes (`docs/development/server/api-endpoints.md`).
- `EventSequence` keeps the last `seq` applied for the followed campaign, in memory only: an app
  restart joins fresh and loads as usual. `connect` to another campaign forgets it; a disconnect
  (network loss, leaving the shell) keeps it, so the next join resumes.
- The join sends `JoinCampaign(campaignId, last)`. The returned current `seq` is taken only on a
  fresh join (`last` empty); on a resumed join `last` moves only with the replayed chain or
  `sync.gap`, because the join result may be handled before the replayed events. Events with `seq <= last` are dropped (replays after a reconnection, a repeated
  join). A `prev` that is not `last` means something was lost: the event is applied and a `SyncGap`
  follows. `sync.gap` from the server becomes the same `SyncGap`. Events with `prev: null` (sent
  to a connection not joined to their campaign) and events of other campaigns pass through without
  touching `last`; a `prev: null` event of the followed campaign is remembered by `seq`, so its
  later replay in the chain is not applied twice.
- Replayed events reach the same stream as live ones, so notices fire for them too.

## Campaign link (`realtime_provider.dart`)
- `CampaignRealtime` lives while the campaign shell is mounted. Without network or session, or
  once the session ended, it does not try and reports `offline`; everything else comes from the hub, never from the outcome of HTTP
  requests. A failed connection is retried with `retryDelays` (the last repeats) or at once with
  `retryNow`.
- A change of `networkGeneration` restarts the connection at once.
- A reconnection refreshes nothing by itself: the join replays what was missed. `SyncGap` runs
  `CampaignRefresher.refreshAll`, which also reloads the DM activity history and calls
  `GameSystemUi.onRealtimeRefresh` (D&D 5e reloads the encounter).
- The first join has nothing to replay, so when it comes after a failed attempt (the screens loaded
  while the hub was down) it runs `refreshAll` too: a character sent for approval meanwhile
  reaches the DM table's "To approve".
- `CampaignRefresher` maps each event to the providers it invalidates. Notes: the pending counter of
  the app bar derives from the change request lists; a map update refreshes every map (deleting one
  unlinks pins of others); the fog event refetches the map (new mask revision) and the players'
  pins depend on it; events of the campaign's game system arrive as `UnknownCampaignEvent` and go
  to `GameSystemUi.onRealtimeEvent`, ignored when the system does not know them.
- An event about one character (`character.updated`, rest and change request events, level grants)
  reloads that character's sheet and inventory, and refreshes only its line of the campaign character
  list (`CharacterListEntries`, `GET /campaigns/{id}/characters/{characterId}`) when the list is
  mounted. Requests for list lines wait one frame (16 ms): one character in that window fetches its
  line; several characters, an event without a character, a line not in the list, a renamed one (the
  server sorts by name) or a failed request reload the whole list. An older line response than the
  last one asked for, or one that arrives after the list was rebuilt, is dropped. The offline cache
  keeps the last full list. The inventory is still reloaded on every `character.updated` of the
  character: inventory operations raise the same event, with nothing to tell them apart.
- Tracking deltas (`character_delta.dart`): a `character.updated` may carry `delta` (`version`, `base`, and for the owner
  and DMs `updatedAt`, `hitPointsCurrent`, `temporaryHitPoints`, `resources` `{id, key, used}`). An unknown field, a
  wrong type or `version <= base` drops the delta and the event works as an id-only one. With a delta,
  `applyCharacterDelta` patches instead of refetching: the list line (`CharacterListEntries.applyDelta`), the sheet
  (`CharacterController.applyDelta`) and, through `characterDeltaFeedProvider`, the 5e party member; the inventory is
  not touched. Each one patches only when it holds exactly `base` and nothing is loading for it (for the list also no
  line request pending); a held version at or after `version` already has the change; anything else (a gap, a list or
  sheet still loading, a shared delta on a view that shows hit points, a system without `GameSystemUi.deltaPatch`)
  falls back to the refetch above for that view. The encounter reloads on every delta. The JSON patch is the system's
  (`Dnd5eDeltaPatch`): hit points, temporary hit points, `updatedAt`, `version`, and for each resource its `used` in
  `resources` and `combat.resources`, the `uses.current` of the feature, feat or counter action it backs, the panel
  rows that show or cost it (`uses`, `costUses`, `available`); it mirrors the server's rule, so the patched sheet is the one the server would send.
- Apart from deltas, events only carry ids; the app fetches again over HTTP whatever changed. `CampaignEvent.fromJson`
  matches keys ignoring case and gives `UnknownCampaignEvent` for a type the core does not know.

## UI
- Connection state is reported in the Server screen, never as a constant bar. A band only appears
  when writes are blocked; a reconnection, failed or not, shows no band.
- `RealtimeStatusIcon`: rune seal in the app bar (pulsing green when connected, still grey
  otherwise).
- `ConnectionBanner`: a thin `stoneRaised` band with `boneMuted` text and a `blood` stripe, never
  an accent fill, only while writes are disabled and the hub is not connected: "Offline · read
  only" with Retry, or with "Sign in again" when the session ended (it reopens the session ended
  sheet), shown even while connected.
- `ServerLiveConnection` (Server screen) shows the hub's live state from `liveConnectionProvider`:
  connected, reconnecting, no connection, or not connected until a campaign is open; when not
  connected, how long ago it last was.

## Connection diagnostics
- Four steps: `/health`, session (`/auth/me`), hub negotiate, a real hub connection and its
  transport. Steps are injected (`DiagnosticAction` receives the `CoreLocalizations`) so tests fake
  them; `diagnosticsProvider` wires the real ones. `run` never throws.
- The hub step also shows, on its own line, the transport of the live campaign connection
  (`GET /api/v1/realtime/status`, read before the probe opens its own connection); nothing when
  there is no live connection or the request fails.
- Without a session, steps 2-4 are skipped. A transport other than WebSockets gives a warning: the
  proxy does not forward `Upgrade`/`Connection`.
- `health` only accepts the body `Healthy`: another proxy, a router page or a captive portal may
  answer 200 to any path. `describeResponse` shows status, content type and the start of the body so
  the user can tell who answered.
- `NetworkReport` shows the network in use and a fresh DNS lookup of the server host (nothing in the
  app caches DNS); on mobile data without VPN a private address gets a hint, since the name then
  resolves to the LAN.
