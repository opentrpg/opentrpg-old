# Network

## HTTP client (`core/network/api_client*.dart`)
- One shared `ApiClient` per server URL and pinned certificate; `apiClientProvider` rebuilds it
  (and every repository watching it) only when one of those changes.
- Interceptors, in order: require a configured server (fails before sending, with
  `ServerNotConfiguredException`), `Accept-Language`, authentication (bearer plus refresh; its
  callbacks read other providers at request time to avoid a build-time cycle) and connectivity.
- `Accept-Language` carries the language the app shows: the device language when the app supports
  it, otherwise English (`deviceLocale`, `lib/l10n/device_locale.dart`). The server answers its
  texts in that language.
- The adapter is plain `dart:io` (it inherits the user CAs of `HttpOverrides.global`) or, for the
  configured https host with a pinned fingerprint, one that also accepts that self-signed
  certificate. DNS is not cached here.
- `resetConnections` drops the keep-alive pool: on a network change an idle connection may be bound
  to the old interface or address and would hang until timeout. In-flight requests fail and their
  callers retry. A request that cannot reach the server also resets the pool (a VPN can hide the
  change), at most once every 5 seconds so the requests the reset aborts do not reset it again.
- `getCached`: read-only GET through the response cache. A connection error or timeout returns the
  stored answer marked stale; without one, or for any HTTP error, the error is rethrown. Writing
  the cache is best effort; a damaged entry counts as none.

## Trust store (`trust_store.dart`)
- Dart's `HttpClient` ignores the CAs the user installed on Android (Settings > Security > User
  credentials). The app reads them over a method channel, builds a `SecurityContext` with the
  system roots plus those certificates (invalid ones skipped, never throws) and installs it as
  `HttpOverrides.global`, so dio, package:http, `Image.network` and pdfrx all use it. Off Android,
  or when the call fails, no user CA is added.
