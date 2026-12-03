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
  `party.rest`, `message.received`, `shop.updated`, `changeRequest.updated`, `session.updated`).
  It never carries sheet data: the client asks again over HTTP for what it is allowed to see, so
  the visibility rules keep living in the endpoints.
- Recipients: the members whose connection called `JoinCampaign` (membership checked), specific
  users (directed messages, DM-only events), or both; each connection receives an event once.
- Sequence and replay: every event carries `seq`, a per-campaign counter assigned when it is
  published, and `prev`, the last `seq` that connection was sent for the campaign. The server keeps
  the last events of each campaign in memory (bounded by count and age, configurable).
  `JoinCampaign(campaignId, lastSeq)` returns the current `seq`; with a `lastSeq` the ring still
  covers, the server replays to that connection the missed events it would have received live, in
  order; otherwise it sends one `sync.gap` and the client reloads everything. A restart empties the
  ring, which is a gap. Older clients are not supported: the join changed signature.
- Dice stay private: they are rolled on the device and the history is stored locally. There is no
  shared initiative; the only in-memory state is the connections and the replay ring.
- Transport: WebSockets with automatic fallback to SSE or long polling. The operator's reverse
  proxy must forward `Upgrade`/`Connection` (documented in `deploy/README.md`).
- Client: `signalr_netcore`; it connects while a campaign is open and stops without a network.
  Events invalidate the affected Riverpod providers. It keeps the last `seq` of the campaign in
  memory, rejoins with it after a reconnection, drops events it already has and reloads everything
  only on `sync.gap` or when `prev` shows a hole.

## Consequences

- A single API process with no backplane: enough for a home instance. If there are ever several
  replicas, a backplane (Redis) or sticky sessions are needed, and the replay ring would have to move
  to shared storage.
- The integration tests cover the hub with `HubConnection` against the `WebApplicationFactory`.
