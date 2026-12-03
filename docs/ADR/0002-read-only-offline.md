# ADR 0002 — Read-only offline

**Status**: accepted.

## Context

Sessions are held in person and the table may lose its network. A full offline-first design with a
change queue and conflict resolution adds a lot of complexity.

## Decision

The app caches locally (drift/sqlite) the last state received for each screen and shows it
without a network, with an "offline" notice. Every write requires a network and is disabled
without one.

## Consequences

- The server is the only source of truth; there is no two-way synchronisation.
- The library PDFs can be downloaded to the device for offline reference.
