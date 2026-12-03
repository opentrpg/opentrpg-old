# Server selection (core/server, features/server)

- `ServerConfig` is immutable: normalized `baseUrl` (empty until configured), up to 5 recent URLs
  (most recent first, no repeats) and pinned certificate fingerprints by lower-cased host
  (SHA-256, uppercase hex, colon separated).
- `ServerConfigController` loads the config synchronously at startup and persists every change.
  `setBaseUrl` normalizes first and throws `ServerUrlException` when invalid. When the server
  actually changes, the previous session is closed locally (the old server is not contacted), the
  tokens are removed and `appSessionEpochProvider` is bumped; long-lived data providers watch the
  epoch in `build` so they reload from the new server. `clear` does the same when configured.
- `ServerConfigRepository` stores the config in `shared_preferences`. The build-time default URL
  (`AppConfig.defaultServerUrl`) is only the initial value while nothing has been saved. The
  provider must be overridden at startup with the loaded preferences (see `main.dart`).
- `normalizeServerUrl`: trims, adds `http://` without scheme, accepts only http/https, lower-cases
  scheme and host, host must be a name/IPv4/IPv6, port optional (1-65535), trailing slashes, query
  and fragment dropped, path prefix kept. Failures are typed (`ServerUrlError`); the text comes
  from `ServerUrlError.message(l10n)`. `validateServerUrl` returns the error or null.
- `ServerProbe` calls `GET /api/v1/app/info` with a throwaway Dio client (the app client keeps
  pointing at the saved server). Failures are typed (`ServerProbeFailure`) and the text comes from
  `ServerProbeException.message(l10n)`; a changed pinned certificate has its own text. The adapter
  factory exists for tests.
- `pinnedCertificateAdapter` accepts an otherwise untrusted certificate only for the pinned host
  and exact fingerprint; verification stays on for every other host. `fingerprintsMatch` ignores
  case and separators.
- Server page (`features/server/ui`): `server_page.dart` owns the form and probe/save logic;
  `server_failure_view.dart` shows the probe error with the CA hint and trust action;
  `server_diagnostics_view.dart` holds the self-contained diagnostics section;
  `server_recent_list.dart` the recent servers list.
