# Auth and response cache

## Session (`core/auth`)
- Tokens live in a `SecretStore`: the platform keystore (Android Keystore, Secret Service on
  Linux) or, where none exists (a Linux desktop without Secret Service, where the secure storage
  plugin aborts the process instead of failing), memory only. Never plain files. The access token
  and its expiry are also cached in memory so the HTTP interceptor does not hit the keystore on
  every request.
- Renewal (`SessionRenewal`, built next to the client in `api_client_provider.dart` and exposed as
  `sessionRenewalProvider`) is shared by HTTP and the realtime hub, with one refresh in flight at a
  time (the server rotates the refresh token, so two parallel refreshes would race). It renews
  before the token expires (`validToken`: within one minute, or a quarter of the lifetime for short
  tokens) and on the first `401` (`renew`, which skips the call when another request already
  renewed). The refresh call is built from the client itself, never by reading
  `authRepositoryProvider`: that provider watches the client, and the cycle made every refresh
  fail in debug builds with a `CircularDependencyError` before reaching the server.
- `AuthInterceptor` adds the bearer token from `validToken` and replays a `401` once with the
  renewed one. A refresh rejected by the server (a `4xx` other than `408`/`429`, or no refresh
  token) ends the session: tokens are cleared and `AuthController.onSessionExpired` marks it
  ended (`sessionEndProvider`) while the user stays signed in on cached data, read only
  (`canWriteProvider`). Later calls fail before sending with a `SessionExpiredException`
  (`isSessionEnded`; `getCached` serves the cache as it does offline), and a write asks again.
  A refresh that cannot reach the server or gets a `5xx` is a network failure: the app goes
  offline (read only) and the next request retries the renewal; it is never a session end.
- Session ended sheet (`features/auth/ui/session_ended_*.dart`, mounted in `OpenTrpgApp` for
  phone and desktop): a bottom sheet over the current screen, shown once per prompt and never
  stacked. "Sign in again" (`AuthController.signInAgain`) goes to sign in with the email filled
  in and, for the same user, back to the previous location (`signInReturnProvider`, read by
  `authRedirect`); "View offline" closes it. The connection band and the next write reopen it.
- Startup restore needs a stored refresh token and a successful `/auth/me` (renewed if needed).
  When the server cannot be reached and a user was saved on the device, the session starts
  offline with that user (ADR 0002) and is confirmed once the server answers. Rejected or
  unreachable without a saved user falls back to the login screen; tokens are only cleared when
  the server rejects them.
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
