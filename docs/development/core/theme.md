# Theme (`core/theme`)

## Identity
- Page (`obsidian`), cards (`stone`, raised `stoneRaised`), text (`bone`), one accent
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
- The title font is only for campaign and character names (`AppTypography.name`, and the
  `display*` styles); headline and title styles, app bars and dialogs use the body face in bold.
  The appearance sample gets the chosen title font from `AppearanceSampleScope.nameOf`.
- Numbers that change in place use tabular figures so digits keep their width.

## Components
- Controls read in the body face, not the display face (The Controls-Read Rule): dropdowns and option
  titles pass `controlTextStyle` / `optionTitleStyle`.
- Selected filters and badges: filters take the palette accent, never gold. Gold is reserved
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
  page (connection, offline) are `StripeBand`. `StyledCard(stripe:)` puts the same stripe on a card
  (the class panel). The page transition theme keeps the iOS back swipe; pages fade and slide in
  200 ms without overshoot, and not at all when motion is reduced.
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
  `StyleBackground` (the faint grid, `rune` at 30 %, behind a Notebook screen body), plus
  `AmountMeter` for any other amount with a maximum.
- `SectionHeader` takes `leading:`, `trailing:` (a count, a badge, an action) and `subtitle:` (a
  widget under the title; the row then aligns to the top). `SectionHeader.flush` drops the side
  padding for lists that already inset their content (detail pages, sheet tabs, editors). Every
  section title of a screen is a `SectionHeader`: detail and catalog pages, sheet tabs and editors,
  lore entries, the inventory groups and the level-up, creation, retraining and rest roll steps
  (whose note and warning go in `LevelUpNote`, the `subtitle:`).
- Small caps are upper case text (the bundled body faces have no `smcp`); the original string stays
  the semantics label.
- `StyledCard` also takes `selected:` (an `ember` edge over a 16 % `ember` tint, for a picked
  option) and `outline:` (an edge in a meaning, such as `blood` for an invalid row). Meaning edges
  on the session screens: `oldGold` for what awaits a decision (To do, DM pending approvals),
  `arcane` for the secret messages inbox, the class colour for a class panel.
- `HpMeter` takes `temporary:` (temporary hit points after the current ones, in `arcane`: more boxes
  or a longer bar) and `height:`; screens pass `blood` at 25 % or less and `moss` otherwise. It draws
  every HP display: the sheet band, the DM sheet and roster, encounter rows, the combatant sheet,
  companions and the appearance sample. `BigNumber` shows the main figure of the sheet band, the DM
  sheet and the combatant sheet.
- `UseMarkers` draws spell slots, resource uses, once-per-rest uses and death saves. A spent marker
  crosses (or empties) in 180 ms unless motion is reduced. `tally:` counts marks up instead of
  spending them (death saves): a marked box is crossed in the use colour and a marked dot is filled.
  Tappable markers sit inside a 48 dp target (`PipRow`, the death save boxes).
- `AmountMeter(current:, max:, color:, marks:)` draws a game amount with the `HpMeter` painter
  (boxes in Notebook, a bar in Signage; default colour `bone`); `marks:` are values that get a 2 px
  tick across the meter. It shows class resource pools above the pip limit and counters with their
  thresholds. Game amounts never use `LinearProgressIndicator`; it stays for loading and transfer
  progress.
- `StyledCard` is every card-like surface of a screen: besides the session cards, the inventory
  rows, character and map tiles (`selected:` for the open one), session tiles, the fact grid of the
  detail pages, wizard option cards and selection tiles (`selected:`, `outline: arcane` when
  locked), the review cards of the creation wizard (`outline:` in the error colour) and the notices
  inside a screen (`stripe:`: `blood` for the death save note and the content pack warnings, `arcane`
  for packs missing from an imported campaign and the messages inbox). The class panel's
  `PanelStripe` is a thin wrapper over `StyledCard(stripe:)`: `oldGold` under `ReservedGold` for a
  state that is on, `arcane` for a target.
- What keeps its own shape: chips, pills and badges (status, source, action type, requirement and
  table tags), floating panels and map islands (they float over the map with their own elevation),
  the desktop sidebar and tab strip, the appearance palette and style pickers (they preview other
  palettes and styles), the projector image tiles and the combatant rows (a list row highlighted for
  the turn or the selection, not a card).
- `RowIcon` starts the rows of actions (by type), spells (by school) and slots (`arcane`),
  resources and class panel blocks (by block kind), combat items and the inventory (by item
  category, `itemCategoryIcon`), To do (`oldGold`, `arcane` for a message), DM pending requests
  (`oldGold`), messages (`arcane` while unread) and open shops; `CombatActionRow(icon:, iconColor:)` passes it through.
- `StyleBackground` sits once at the scaffold level: the campaign shell (every campaign page, the
  DM table and the desktop tabs, which route through it), the campaign section pages, the
  character sheet, home, profile, "Alerts and sounds" and Personalization. The grid follows the textures switch.
- `RuneCard`, `StoneCard`, `GrainBackground`, `ResinSurface` and the rune pips are gone.
- `style_contrast_test.dart` measures the pairings a style changes in every palette variant.

## Ornament
- Everything is flat tokens; there is no resin fill or grain. Cards carry no gold and no wobble;
  ornament is reserved for what carries meaning.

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
