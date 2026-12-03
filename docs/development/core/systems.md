# Game systems (features/systems)

- `GameSystem` is a system registered in the server (`GET /api/v1/systems`).
  `defaultGameSystemId` is the system of campaigns that do not say otherwise, including every
  campaign cached before the server sent `systemId`.
- `fallbackGameSystems` (D&D 5e, the only system of older servers) is shown while the list is
  unknown (loading, or offline without a cached copy). `gameSystemName` returns the id itself when
  the system is unknown.
- `systemsProvider` is cached for offline use and reloaded with the API client when the server
  changes. A failure falls back to `fallbackGameSystems` in the UI, so there are no silent retries.

## Game system UI (core/systems)

- The host registers the systems once by overriding `gameSystemsProvider` at the root
  `ProviderScope` (`gameSystemsProvider.overrideWithValue([Dnd5eUi()])`); the core never imports a
  system. It is empty by default.
- `GameSystemUi` (`game_system_ui.dart`) is everything the core asks a ruleset; the helper types
  (tabs, scopes, attributions, notices) are in `system_ui_types.dart`. The core picks the system
  by the `systemId` of the campaign; while the campaign (or the character) loads it uses the
  default system, like campaigns cached before the server sent `systemId`.
- `defaultGameSystemUiProvider` is `defaultGameSystemId` or the first registered system; global
  screens (dice, compendium, breakdown sheet) use it.
- `UnsupportedSystemUi` stands for a system the app does not bring: the sheet, the compendium and
  the DM table show a notice, the rest of the campaign works as usual. Its members without a
  `BuildContext` resolve texts with the device language.
- `SheetTab.id` is remembered as the last sub-tab of a character and gives the key `tab-<id>`.
  `CampaignEventNotice.id` gives the keys `realtime-notice-<id>` and `realtime-notice-<id>-icon`.
- `SystemAttribution.id` gives the text key `attributions-<id>`; the license tile key is
  `attributions-license-<licenseId>`.
