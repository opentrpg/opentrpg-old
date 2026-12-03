# Theme (`core/theme`)

## Identity
- "Resin dice": night ground (`obsidian`), tonal cards (`stone`), light text (`bone`), one accent
  (`ember`, to act and select) and the fixed meanings `arcane` (magic), `moss` (healing), `blood`
  (damage) and `oldGold` (pending). `rune` separates cards; `edge` draws fields and controls. Token
  names come from the first identity and stay.
- Field names follow the dark variant; in the light variant `obsidian` holds the page background,
  `stone` the cards and `bone` the text (every field is a role).
- `*Text` variants of the accents are the accent itself when it reads (WCAG AA, 4.5:1) on page, card
  and raised surfaces, else moved towards `bone` just enough. Use them for labels and numbers.
- `AppTokens` is a `ThemeExtension`; `context.tokens` falls back to the tokens of the current
  brightness when the theme has none (plain `ThemeData` in tests).

## Palettes
- `AppPalette` sets fill the palette roles (surfaces, text, `ember`, `rune`, `edge`) in a dark and a
  light variant through `AppTokens.forDark` / `forLight`, which take the meanings from `AppMeanings`:
  a palette cannot change them. Enum keys come from the first identity: the stored choice of every
  user must still resolve, so never rename them.
- `palettes_test.dart` checks the measured pairs in every variant (DESIGN.md, "Colour").
- Names and descriptions live in the catalog (`palette*` keys). `AppPalette.label` / `description`
  and `TitleFont.label` / `BodyFont.label` resolve with the device language for code without
  context; `labelIn` / `descriptionIn` take a `CoreLocalizations`. Font family names are not
  translated.

## Fonts
- Bundled fonts are SIL OFL (`assets/licenses`). Body fonts are variable: the weight axis must be set
  explicitly (`fontWeight` alone picks a file and every weight points at the same one).
- `AppFonts.active` holds the fonts of the theme built last (`AppTheme` sets it) for helpers without
  `BuildContext`; light and dark themes always share the same fonts.
- A title font without a real bold (`titleBold` 400) avoids a synthesized bold.
- Numbers that change in place use tabular figures so digits keep their width.

## Components
- Controls read in the body face, not the display face (The Controls-Read Rule): dropdowns and option
  titles pass `controlTextStyle` / `optionTitleStyle`.
- Selected filters and badges: filters take the set's resin, never gold. Gold is reserved
  (`ReservedGold`, DESIGN.md) for what waits for a decision, a turn, or the brand; tests walk the tree
  and expect every golden element under a `ReservedGold`.
- Hairlines use the set's line colour, never gold. Corner radii come from the style (below).
- Tonal buttons (`tonalButtonColors`): 16 % of the tone over `stone`, a border of the tone and text of
  the tone moved towards `bone` until it reaches WCAG AA. Chip selection and the scheme containers use
  the same 16 %.
- Navigation labels are 12 px so five fit in 400 dp up to `navigationBarMaxTextScale`; the rail
  replaces the bar from 840 dp.
- Snack bars are dark: raised surface, text colour and a 4 px stripe painted by `StripeBorder`
  (`ember`; `showAppMessage(stripe:)` changes it, `arcane` for secret messages). Bands across the
  page (connection, offline) are `StripeBand`. `RuneCard(stripe:)` puts the same stripe on a card
  (the class panel). The page transition theme keeps the iOS back swipe.
- Text button colour: the first of ember, blood or text colour that reads on the page.

## Styles
- Two visual styles over the same navigation, order and palettes: **Notebook** (default) and
  **Signage**. `AppStyleKind` is stored with the appearance settings (`appearance.style`) and
  resolves to `StyleTokens` on `AppStyle` (`context.styleTokens`): card, control, chip, field and
  dialog radii, card fill or frame, the 16 px grid, the key-number size, the section title case,
  the use-marker shape, the HP display and the row-icon container, and whether the main button is
  ink (`bone`, Notebook) or the accent (Signage).
- `AppTheme` passes the style to the Material component themes (cards, buttons, segmented buttons,
  chips, fields, dialogs, popups), so a plain `Card` or `FilledButton` already follows it.
- **Screens never branch on the style; they use the shared widgets**, which read only the style and
  the tokens: `StyledCard` (frame or raised fill; `stripe:` puts a 4 px start edge on the raised
  surface, as the To do tray does in old gold), `UseMarkers` (crossed boxes or dots: available
  first, spent last), `HpMeter` (a row of at most 20 boxes, each a fraction of the maximum, or a
  bar on a `rune` track), `RowIcon` (outlined square with the icon in its meaning, or a square
  filled with the meaning and the icon in whichever of page or text colour reads best; neutral is
  `rune`), `SectionHeader` (small caps or sentence case, always the body face), `BigNumber` and
  `StyleBackground` (the faint grid, `rune` at 30 %, behind a Notebook screen body).
- Small caps are upper case text (the bundled body faces have no `smcp`); the original string stays
  the semantics label.
- `RuneCard`, `StoneCard` and `GrainBackground` belong to the previous look and are replaced by the
  shared widgets as each screen moves.
- `style_contrast_test.dart` measures the pairings a style changes in every palette variant.

## Resin and textures
- The resin fill (swirl plus glitter) is reserved for the HP bar, the dice button, the portrait ring
  and the logo; everything else is flat tokens. Glitter positions are cached per seed.
- Grain dots are computed once per (seed, density, tile) and cached; the grain sits in its own layer
  so it is not repainted with content, and is left out when textures are off.
- Cards carry no gold and no wobble; ornament is reserved for what carries meaning.

## Brand
- The mark is `assets/brand/opentrpg-mark.svg` (same art as the launcher icon). The wordmark glosses
  "TRPG" with a small annotation above it, like a ruby in Japanese typography. The gloss uses the
  wordmark's text scaler (a scaled-up gloss would only shrink back) and scales down to never exceed
  the width of "TRPG".

## Icons
- Own icon set (`assets/icons`, 24x24, 2 px stroke in `currentColor`, straight segments, marked
  corners; see `assets/icons/ATTRIBUTION.md`). `AppIcon` sizes like `Icon` and falls back to a
  Material icon when the asset cannot load. The enum's own `name` is taken, so the file stem is
  `file`.
- Families by name prefix: `condition*`, `damage*`, `ability*`, `school*`, `item*`, `action*`,
  `block*`; a test checks names are unique and each family is complete.
- `RowIcon` is the only place that draws the box of a row icon; the style's `StyleTokens.rowIcon`
  picks the outlined or the filled box, and `RowIcon.extentOf` gives its width to rows that indent
  under it.
- `IconLabel` (icon, 6 px, text that ellipsizes) and `IconTab` (a `Tab` holding an `IconLabel`)
  put an icon before a short label; tabs keep their height.
- Buttons that roll dice carry `AppIcons.dice` as their icon (`FilledButton.icon`, `TextButton.icon`).
- D&D 5e rows: attacks (`itemWeapon` or `bow`), spells by school, resources and class panel rows by
  block (`blockIconOf`), item rows by category, conditions and damage types through
  `conditionGlyph` / `damageTypeGlyph` / `conditionRowIcon` (`ui/rule_icon_widgets.dart`).
- `GameSystemCapabilities.itemCategoryIcon` gives the icon of an item row; the D&D 5e mapping of
  conditions, damage types, abilities and schools is `rule_icons.dart` (unknown keys give no icon,
  so the label shows alone).

## Contrast
- WCAG 2.x luminance and ratio helpers; `readableOn` moves a colour towards a target in small steps
  until it reaches the ratio on every background (the target must reach it itself).
