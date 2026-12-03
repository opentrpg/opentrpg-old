# Game systems (features/systems)

- `GameSystem` is a system registered in the server (`GET /api/v1/systems`). A campaign without
  `systemId` (empty) uses the default system of the host.
- `hostGameSystemsProvider` (the systems the host registered, the first one marked default) is
  shown while the server list is unknown (loading, or offline without a cached copy).
  `gameSystemName` returns the id itself when the system is unknown.
- `systemsProvider` is cached for offline use and reloaded with the API client when the server
  changes. A failure falls back to the host systems in the UI, so there are no silent retries.

## Game system UI (core/systems)

- The host registers the systems once by overriding `gameSystemsProvider` at the root
  `ProviderScope` (`gameSystemsProvider.overrideWithValue([Dnd5eUi()])`); the core never imports a
  system. It is empty by default.
- `GameSystemUi` (`game_system_ui.dart`) is everything the core asks a ruleset; the helper types
  (tabs, scopes, attributions, notices) are in `system_ui_types.dart`. The core picks the system
  by the `systemId` of the campaign; while the campaign (or the character) loads it uses the
  default system, like campaigns cached before the server sent `systemId`.
- `defaultGameSystemUiProvider` is the first registered system (the host decides the default by
  the order); global screens (compendium, breakdown sheet, dice outside a campaign) use it.
- No hidden defaults: every member of `GameSystemUi` is abstract. The capabilities a ruleset may
  lack are explicit members in `game_system_capabilities.dart` (rolls and their outcomes and
  badges, `supportsAdvantage` and `diceSyntax`, `partyMeters` for the DM feed, `restOptions`,
  `usesMoney`, binding labels, item categories, shop presets and filters, the appearance sample,
  content pack type labels and their order); their small types live in their own files next to it.
  `UnsupportedSystemDefaults` and `UnsupportedSystemCapabilities` are the implementation of the
  placeholder system (no advantage, no money, no rests, no roll outcome).
- `usesMoney` hides the money row of the inventory, the gold of the party loot and the shops
  section; the stored minor units keep their names until the DTO rename.
- `UnsupportedSystemUi` stands for a system the app does not bring: the sheet, the compendium and
  the DM table show a notice, the rest of the campaign works as usual. Its members without a
  `BuildContext` resolve texts with the device language.
- `SheetTab.id` is remembered as the last sub-tab of a character and gives the key `tab-<id>`.
  `CampaignEventNotice.id` gives the keys `realtime-notice-<id>` and `realtime-notice-<id>-icon`.
- `SystemAttribution.id` gives the text key `attributions-<id>`; the license tile key is
  `attributions-license-<licenseId>`.
