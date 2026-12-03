# Game systems (features/systems)

- `GameSystem` is a system registered in the server (`GET /api/v1/systems`).
  `defaultGameSystemId` is the system of campaigns that do not say otherwise, including every
  campaign cached before the server sent `systemId`.
- `fallbackGameSystems` (D&D 5e, the only system of older servers) is shown while the list is
  unknown (loading, or offline without a cached copy). `gameSystemName` returns the id itself when
  the system is unknown.
- `systemsProvider` is cached for offline use and reloaded with the API client when the server
  changes. A failure falls back to `fallbackGameSystems` in the UI, so there are no silent retries.
