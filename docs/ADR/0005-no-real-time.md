# ADR 0005 — No real time

**Status**: superseded by ADR 0006 (real time for campaign events with SignalR). Dice remain private.

## Context

Shared dice and a live initiative tracker would require WebSockets (SignalR) and connection
handling in the client. The user prefers private dice.

## Decision

There is no real-time channel. Dice are rolled on the phone and the history is stored locally.
Screens refresh when opened or with "pull to refresh".

## Consequences

- A single API process with no connection state; simpler scaling and deployment.
- If shared initiative is wanted in the future, SignalR is added as a separate module.
