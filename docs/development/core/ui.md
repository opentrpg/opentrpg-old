# Shared UI (`core/ui`)

## Layout
- Breakpoints follow Material 3 window classes: rail from 840 dp, two panes (list and detail side by
  side) from 1200 dp. Navigation bar and rail cap their text scale at `navigationBarMaxTextScale` so
  no label breaks into two lines at 1.3x; the rest of the screen keeps the system scale.
- `AdaptiveDestination.key` goes to the bar item and to the icon in the rail, so one finder taps both.
- `ListDetailLayout` shows the detail in a navigator of its own (no back arrow). Hero mode is off
  there: its floating buttons would share the hero tag of the list's, and the detail takes no part in
  page transitions. Narrow, an item opens its page (`openListDetail`).
- A short screen (`shortScreenHeight`, a phone in landscape) lets fixed parts scroll away with the
  content and come back when the user scrolls up a little. The dice button docks under the sheet
  content except on a short screen; list padding is `fabClearance` when it floats.
- `FittingAppBar` sets a long title in `titleMedium` on two lines when it does not fit in one, and the
  bar grows with it.

## Content widgets
- Detail pages: `FactGrid` has two cells per row on a phone and three from 600 dp; a value that does
  not fit in two lines takes the whole row. Reading measure is 640 dp (about 70 characters).
- Original names ("· *Second Wind*") follow a translated name (ADR 0013). Inline when both fit on
  one line, else the original goes below without the separator, so no line starts with a dangling
  dot and the name never breaks to make room.
- `ContentOriginal` (`core/catalog/content_original.dart`) is the `original` of a translated
  catalog element: `language`, `name`, `text(field)` and `paragraphs(field)` (a list, or a lone
  string as one paragraph). `OriginalName`, `NameWithOriginal` and `compendiumSubtitle` take its
  `name` and dim it only when it differs from the shown name.
- `OriginalText` goes under a translated text: a "Show original" toggle that reveals
  `original.paragraphs(field)`, rendered by `Paragraphs` (Markdown, tables and catalog links like
  the translation) or, with `rich: false`, as plain text (`trigger`). It shows nothing when there is
  no original or it reads the same. `ExpandableEntry` takes an `original` for its title and body.
- `HorizontalScrollHint` fades the edge that has more content; the first layout tells whether the
  child is wider than the page.
- `StatTileGrid`: at least 3 columns, balanced rows (never 5+1 or 6+3), a last row of 1 or 2 tiles
  under fuller ones is avoided; every grid of the same width gets the same tile so five tiles under six
  line up with the first five. The corner widget gets the tight box and never resizes the tile.
- `StatValue` opens the `BreakdownSheet`; a gold dot marks values an item or override contributes to.
  The sheet reads the game system's icon from the enclosing `ProviderScope` when there is one (it is
  also shown by widgets pumped without it).
- Requirements: the four states read apart without colour (check, cross, question mark, dash). An
  unknown requirement never reads as unmet. An entry with an unmet requirement is dimmed, not hidden,
  and its action is not shown. The uses line wraps as text; the maximum is a widget only when it has
  a breakdown to open.
- `SourceChip` shows nothing for the SRD, "Campaign" for homebrew and the pack name for a content
  pack (the id while the name cannot be loaded). Lists where two results can share a name (the monster
  and companion pickers) pass `showBase`, so the base pack shows its title too.
- Markdown: `[[slug]]` references become `lore:<slug>` links; server images load with the session
  token.
- `ArrowText` draws the arrow of "from -> to" texts as an icon: the glyph is missing from the bundled
  faces and would fall back to another font. The domain keeps it as `textArrow` in its strings.
- `Paragraphs` renders the rich text of content packs (`docs/content-packs.md`, "Text format").
  Entries group into blocks like the server does: consecutive table rows (`|`) form one table,
  consecutive list items form one list, the rest are paragraphs. `Paragraphs.text` takes a rich string
  whose blocks are already separated by blank lines. `PackMarkdown` parses with tables as the only
  extension (no autolinks, inline HTML, strikethrough or fenced code); headings and HTML are escaped
  so they show as typed, and `\n` inside a paragraph is a line break. Selectable, within the reading
  measure.
- Catalog links `[[type:index|label]]` become `catalog:<type>/<index>` links before parsing, so the
  label never splits a table cell. A tap calls `openCatalogLink` of the default game system (an
  `onCatalogLink` handler on the widget takes precedence, for tests); the core knows no link type.
  Lore links (`MarkdownView`) are separate and unchanged.

## Search and filter chips
- `SearchFilterBar` is the search field and the filter chips of a list held in memory: an "All"
  chip and one per `ListFilter`, each with the number of entries that match the search and that
  filter. A tap on the selected chip goes back to "All"; a filter that is no longer offered reads
  as "All". The screen keeps the `ListQuery` and shows `applyListQuery`, so the counts and the
  list always agree. Keys: `<prefix>-search`, `<prefix>-filter-all`, `<prefix>-filter-<id>`.
- Search folds case and accents (`foldText`, `foldedContains` in `core/ui/text_fold.dart`), so
  "pocion" finds "Poción"; the D&D 5e module sorts with the same fold.

## Network and offline
- `InfiniteScrollList` asks for the next page near the end and right after a page that does not fill
  the viewport; it asks again only once the list has grown, so a no-op load cannot loop. A failure
  shows in a SnackBar and a retry row (no automatic retry, so a failing server is not hammered).
- Offline widgets: the banner shows the oldest stale scope; write actions are greyed out with the
  tooltip "needs a connection". Texts come from the catalog; `describeDataAge`,
  `offlineBannerText` and `needsConnectionMessage` resolve with the device language when no
  `CoreLocalizations` is passed.
- `showAppMessage` replaces any visible message; with an action it stays until dismissed unless
  `persist` is false. The messenger variant is for code that resolved it up front (the context may be
  gone after an async gap).

## Floating panel
- A window floating over a page: header with icon, title, help, pin and close; dragged by the header,
  resized by the corner. Docked (`pinned`, no `onMove`/`onResize`) it neither moves, resizes nor casts
  a shadow. `FloatingPanel.clamp` keeps it inside the area.

## Breakdowns
- `ValueBreakdown` mirrors `ValueBreakdownDto`: every value with a bonus travels with its parts and
  the UI shows them with one tap. Shared by every game system; `source` ids are base, race, subrace,
  ability, proficiency, expertise, class, armor, shield, item, override, feature. Missing `parts`
  means no breakdown.

## Material library
- The app and desktop use `material_ui` (and `cupertino_ui`), pinned in each pubspec. The
  framework's `material.dart` is deprecated and its `ThemeData`, `Theme`, `Material` and
  `MaterialLocalizations` are other types, so a widget from a package still on it finds no theme,
  no `Material` ancestor and no localizations under a `material_ui` app.
- `LegacyMaterialScope` (the only file that imports the legacy library) wraps such a subtree: the
  compatibility bridge maps the app theme and localizations to legacy ones and a transparent legacy
  `Material` gives ink and text styles. `LegacyMaterialScope.themeOf` returns the mapped legacy
  theme for APIs that take one (`MarkdownStyleSheet.fromTheme`).
- Used by the two Markdown widgets (`MarkdownView`, `PackMarkdown`; `flutter_markdown_plus`) and
  the sessions calendar (`table_calendar`). No app-wide bridge, so a new legacy package fails visibly ("No Material
  widget found") instead of half-working.
- The scope is needed only while those packages depend on the framework library; the bridge is
  deprecated upstream as a migration utility.
- `coreLocalizationsDelegates` = `CoreLocalizations.delegate` + `material_ui`'s
  `GlobalMaterialLocalizations.delegates`. Hosts and tests use it; the generated
  `localizationsDelegates` getters still list the framework delegates and are not used.
