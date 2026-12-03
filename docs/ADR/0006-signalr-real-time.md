# ADR 0006 — Real time for campaign events with SignalR

**Status**: accepted. Supersedes ADR 0005.

## Context

At the table, the DM needs what they do in their view (forcing a rest, applying damage or a
condition, opening a shop, sending a secret message to a character) to show up on the player's
phone without the player having to refresh. ADR 0005 ruled out real time to keep deployment
simple; the user explicitly asked for SignalR or an equivalent.

## Decision

- The API exposes a SignalR hub at `/hubs/campaign` (a package included in ASP.NET Core; no
  external dependencies). Authentication is the same JWT as the API, passed as `access_token` in
  the query string for that route only.
- The hub only **notifies**: each event carries a type and identifiers (`character.updated`,
  `party.rest`, `message.received`, `shop.updated`, `changeRequest.updated`, `session.updated`).
  It never carries sheet data: the client asks again over HTTP for what it is allowed to see, so
  the visibility rules keep living in the endpoints.
- Groups: `campaign:{id}` (members who called `JoinCampaign`, membership checked) and
  `user:{id}` (directed messages).
- Dice remain private (ADR 0005 stays in force on that point). There is no shared initiative and
  no in-memory state beyond the connection groups.
- Transport: WebSockets with automatic fallback to SSE or long polling. The operator's reverse
  proxy must forward `Upgrade`/`Connection` (documented in `deploy/README.md`).
- Client: `signalr_netcore`; it connects while a campaign is open and stops without a network.
  Events invalidate the affected Riverpod providers.

## Consequences

- A single API process with no backplane: enough for a home instance. If there are ever several
  replicas, a backplane (Redis) or sticky sessions are needed.
- The integration tests cover the hub with `HubConnection` against the `WebApplicationFactory`.
