# Config, content and storage (core/config, core/content, core/storage)

- `AppConfig.defaultServerUrl`: URL suggested the first time the app runs. Set with
  `--dart-define=API_BASE_URL=...`; empty in release builds by default and the Android emulator
  host in debug builds.
- `ContentVisibility` says who can see a lore entry, map or pin; screens show it with
  `text(CoreLocalizations, gm)`.
- `localPreferencesProvider` holds the loaded `SharedPreferences` for per-device conveniences (dice
  history, remembered view modes). It is overridden at startup in `main.dart`; null (no
  persistence, everything in memory) when it is not, as in most tests.
