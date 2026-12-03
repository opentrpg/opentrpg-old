# Compendium page (features/compendium)

- Shows the rules content of a game system behind one search box in the app bar and a source
  picker. The tabs come from `GameSystemUi.compendiumTabs`; each reads `compendiumSearchProvider`
  and `compendiumFilterProvider` of its page (`CompendiumScope`). Search and filters live while the
  page does.
- From the main menu (`campaignId` null) it shows the catalog of the default system with every
  content pack. Opened from a campaign it is the campaign's system, and the "only what the campaign
  enables" chip narrows the sources to the packs the campaign enables.
- The source picker takes the whole width, lined up with the tab filters (same margins and padding).
  With the campaign scope only its packs can be picked.
- Every catalog answer of a system lives under `/api/v1/systems/<id>/catalog`, which is the offline
  banner scope.
- `compendium_scope_bar.dart` is the source picker and campaign chip; `compendium_page_parts.dart`
  keeps tabs alive (scroll position and loaded pages) and shows the rules credit under the tabs.
