# Auth and response cache

## Session (`core/auth`)
- Tokens live in a `SecretStore`: the platform keystore (Android Keystore, Secret Service on
  Linux) or, where none exists (a Linux desktop without Secret Service, where the secure storage
  plugin aborts the process instead of failing), memory only. Never plain files. The access token
  is also cached in memory so the HTTP interceptor does not hit the keystore on every request.
- `AuthInterceptor` adds the bearer token. On a `401` it performs one shared refresh (a lock keeps
  parallel requests from each starting one) and replays the request once. If the server rejects
  the refresh the session is closed through `onSessionExpired`. A network failure while refreshing
  keeps the session and surfaces the error.
- Startup restore needs a stored refresh token and a successful `/auth/me` (the interceptor
  refreshes the access token if needed). When the server cannot be reached and a user was saved on
  the device, the session starts offline with that user (ADR 0002) and is confirmed once the
  server answers. Rejected or unreachable without a saved user falls back to the login screen;
  tokens are only cleared by the interceptor when the server rejects them.
- `CachedUserStore` keeps the last known user (saved on login, refresh and `/auth/me`); it is null
  without persistence (most tests).
- Logout revokes the refresh token best effort and always clears the local session. A server
  switch ends the session locally without a request (the tokens belong to the previous server).
  Closing a session also drops the cached user and the offline data.
- `UserRole.label` and the other model labels resolve through the device language
  (`lookupCoreLocalizations(deviceLocale())`) because models have no `BuildContext`.

## Response cache (`core/cache`)
- Stores the last successful answer of each read-only GET so screens show without a connection
  (ADR 0002). Key: the path plus the query sorted by name, null values dropped.
- SQLite through drift in the app (`response_cache.sqlite` in the documents directory); a
  volatile in-memory cache is the default for tests until `main.dart` installs the SQLite one.
  One table, `cached_responses (key, body, fetched_at)`, with the JSON body as received and no
  schema per entity; `fetched_at` is milliseconds since the epoch (UTC).
- `prune` keeps the newest rows (searches and pages add up) and drops the oldest first. Prefix
  removal uses `substr`, not `LIKE`: `LIKE` is case-insensitive and treats `%` and `_` as
  wildcards.
- `StaleData` records which keys were last served from the cache because the server was
  unreachable (key to receive time); a later successful read removes the key. A `StaleScope`
  names a path and, unless `exact`, everything below it; screens show the oldest receive time in
  their scope as the stale-data indicator.
- `CacheMaintenance.clearAll` empties the API answers and the downloaded images, used by the
  profile's clear-cache action, by logout and by a server switch. Downloaded library PDFs stay:
  the user removes them explicitly. A cache that cannot be cleared is overwritten later.
