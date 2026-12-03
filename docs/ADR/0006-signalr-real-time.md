# ADR 0006 — Real time for campaign events with SignalR

**Status**: accepted.

## Context

At the table, the DM needs what they do in their view (forcing a rest, applying damage or a
condition, opening a shop, sending a secret message to a character) to show up on the player's
phone without the player having to refresh. Dice, on the other hand, are private to each player.

## Decision

- The API exposes a SignalR hub at `/hubs/campaign` (a package included in ASP.NET Core; no
  external dependencies). Authentication is the same JWT as the API, passed as `access_token` in
  the query string for that route only.
- The hub only **notifies**: each event carries a type and identifiers (`character.updated`,
  `party.rest`, `message.received`, `shop.updated`, `changeRequest.updated`, `session.updated`). It
  carries no sheet data beyond the tracking delta below: the client asks again over HTTP for what it
  is allowed to see, so the visibility rules keep living in the endpoints.
- Recipients: the members whose connection called `JoinCampaign` (membership checked), specific
  users (directed messages, DM-only events), or both; each connection receives an event once.
- Tracking delta: a `character.updated` whose save changed only hit points, temporary hit points and
  resource uses carries `delta`: the character's `version` after the change, the `base` it followed,
  and the new values. The owner and the DMs get the values; other players get only `version` and
  `base`, since the list hides other players' hit points. The server sends it only after checking
  that patching the sheet, the party line and the list line yields what a fresh read returns;
  conditions, death saves, rests, levels, inventory and everything else stay id-only. The client
  patches a view only when it holds exactly `base` and refetches as before on any gap, unknown field
  or doubt. Measured on a scripted session: requests for those changes went to zero and the
  session's bytes (hub included) fell by about 60 % against list-line refetching, with p95 latency
  lower.
- Sequence and replay: every event carries `seq`, a per-campaign counter assigned when it is
  published, and `prev`, the last `seq` that connection was sent for the campaign. The server keeps
  the last events of each campaign in memory (bounded by count and age, configurable).
  `JoinCampaign(campaignId, lastSeq)` returns the current `seq`; with a `lastSeq` the ring still
  covers, the server replays to that connection the missed events it would have received live, in
  order and with the same delta; otherwise it sends one `sync.gap` and the client reloads
  everything. A restart empties the ring, which is a gap. Older clients are not supported: the join
  changed signature.
- Dice stay private: they are rolled on the device and the history is stored locally. There is no
  shared initiative; the only in-memory state is the connections and the replay ring.
- Transport: WebSockets with automatic fallback to SSE or long polling. The operator's reverse
  proxy must forward `Upgrade`/`Connection` (documented in `deploy/README.md`).
- Client: `signalr_netcore`; it connects while a campaign is open and stops without a network.
  Events invalidate the affected Riverpod providers. It keeps the last `seq` of the campaign in
  memory, rejoins with it after a reconnection, drops events it already has and reloads everything
  only on `sync.gap` or when `prev` shows a hole. A delta patches the held list line, party line and
  sheet in place; a view that does not hold exactly its `base` is fetched again.

## Consequences

- A single API process with no backplane: enough for a home instance. If there are ever several
  replicas, a backplane (Redis) or sticky sessions are needed, and the replay ring would have to move
  to shared storage.
- Each save that qualifies for a delta costs the server two more builds of the sheet, the party
  line and the list line (after the change and with the old values) to check the patch.
- The integration tests cover the hub with `HubConnection` against the `WebApplicationFactory`.
