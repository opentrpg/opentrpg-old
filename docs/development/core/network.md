# Network

## HTTP client (`core/network/api_client*.dart`)
- One shared `ApiClient` per server URL and pinned certificate; `apiClientProvider` rebuilds it
  (and every repository watching it) only when one of those changes.
- Interceptors, in order: require a configured server (fails before sending, with
  `ServerNotConfiguredException`), `Accept-Language`, authentication (bearer plus renewal, see
  [auth-and-cache.md](auth-and-cache.md); the renewal calls the refresh endpoint through this same
  client and only reads the auth controller, which does not depend on the client) and
  connectivity.
- `Accept-Language` carries every device language in order (`PlatformDispatcher.instance.locales`)
  with q-values, each region followed by its base language: `es-AR, es;q=0.9, en;q=0.8`
  (`acceptLanguageHeader`). The server picks its UI texts among the languages it supports and
  resolves pack content in any of them, so content may come in a language the app UI lacks.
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

## Error texts (`api_error.dart`, `problem_details.dart`)
- `describeApiError` and its per-area variants (campaign, character, item, content) turn a failed
  request into a sentence for the UI, in the app language (`deviceLocale`, so code without a
  `BuildContext` can call them). `byStatus` overrides the text for given status codes and wins
  over the area texts.
- `isNetworkFailure`: no answer at all (connection error, timeouts, bad certificate, socket).
- Items and content show the server's ProblemDetails `detail` on a 400 (the server already
  answers in the language of `Accept-Language`).
- `problemDetail`, `problemErrors` (ASP.NET validation `errors` map), `problemMessage` (detail
  plus each validation message once) and `problemCode` (machine-readable `code`, such as
  `attunement-limit`) read the ProblemDetails body.

## Connectivity (`core/network/connectivity.dart` and parts)
- `ConnectivityController` combines the platform interfaces (`ConnectivitySource`) with the outcome
  of the last request: a Wi-Fi without route to the server counts as offline. The HTTP client
  reports every request. `AlwaysConnectedSource` is the default (tests, and until `main.dart`
  installs the platform one) so only failed requests mark the app offline.
- `NetworkInterfaces` is the set of interfaces that are up (empty: no network). The first answer of
  the platform is not a change; repeated values are ignored. Texts come from
  `label(CoreLocalizations)`; `toString` uses the enum names.
- `networkGeneration` grows on every change of the interfaces (not only connected/disconnected) and
  when the app resumes after more than 30 s in the background (`AppResumeWatcher`, installed by
  `main.dart`; its `onHidden`/`onResumed` are public so tests drive it without a binding).
  Connections opened before may be bound to an address that is gone, so the HTTP client and the
  realtime hub drop theirs when it moves.
- `canWriteProvider`: writes need the server, so false while offline (ADR 0002).
