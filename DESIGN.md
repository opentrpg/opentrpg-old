---
name: OpenTRPG
description: In-person tabletop RPG companion drawn like a dungeon notebook (Notebook, the default) or like signage (Signage), over the same palettes and meanings.
colors:
  ember: "#BD9FF2"
  old-gold: "#EBC166"
  arcane: "#7AAEEF"
  moss: "#73CB87"
  blood: "#ED756E"
  obsidian: "#100D18"
  stone: "#1A1724"
  stone-raised: "#23212D"
  bone: "#EFEDF4"
  bone-muted: "#B5B2C0"
  rune: "#3B3845"
  edge: "#757280"
  on-ember: "#000000"
  ember-light: "#664893"
  old-gold-light: "#8D6300"
  arcane-light: "#2863AB"
  moss-light: "#21763C"
  blood-light: "#B02A2D"
  obsidian-light: "#F7F6FC"
  stone-light: "#EFEDF5"
  stone-raised-light: "#FCFBFE"
  bone-light: "#1B1924"
  bone-muted-light: "#565361"
  rune-light: "#CBC9D2"
  edge-light: "#817E8C"
  on-ember-light: "#FFFFFF"
typography:
  display:
    fontFamily: "Cinzel, serif"
    fontSize: "36px"
    fontWeight: 400
    lineHeight: 1.22
  headline:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "28px"
    fontWeight: 700
    lineHeight: 1.29
  title:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "22px"
    fontWeight: 700
    lineHeight: 1.27
  title-section:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "16px"
    fontWeight: 700
    lineHeight: 1.5
  title-section-small-caps:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "12px"
    fontWeight: 700
    letterSpacing: "0.6px"
    textTransform: "uppercase"
  big-number:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "36px"
    fontWeight: 700
    lineHeight: 1.0
    fontFeature: "tnum"
  big-number-signage:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "56px"
    fontWeight: 700
    lineHeight: 1.0
    fontFeature: "tnum"
  hp-figure:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "28px"
    fontWeight: 600
    lineHeight: 1.1
    fontFeature: "tnum"
  numeric:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.5
    fontFeature: "tnum"
  body:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.5
  body-small:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "12px"
    fontWeight: 400
    lineHeight: 1.33
  label:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.43
  tab:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "15px"
    fontWeight: 700
  nav-label:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "12px"
    fontWeight: 600
  badge:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "11px"
    fontWeight: 700
rounded:
  notebook: "3px"
  notebook-dialog: "8px"
  row-icon-outline: "2px"
  row-icon-filled: "6px"
  field: "4px"
  tab-indicator: "3px"
  chip: "8px"
  control: "10px"
  card: "12px"
  resin: "16px"
  dialog: "20px"
  full: "9999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "16px"
  lg: "20px"
  grid: "16px"
  touch: "48px"
  fab-clearance: "96px"
  list-pane: "420px"
styles:
  notebook:
    default: true
    cardRadius: "{rounded.notebook}"
    controlRadius: "{rounded.notebook}"
    chipRadius: "{rounded.notebook}"
    fieldRadius: "{rounded.notebook}"
    dialogRadius: "{rounded.notebook-dialog}"
    cardFill: "transparent"
    cardBorder: "{colors.rune}"
    grid: "16px, {colors.rune} at 30 %"
    numberSize: "{typography.big-number}"
    sectionTitle: "{typography.title-section-small-caps}"
    useMarker: "crossed box, 16px"
    hpDisplay: "row of at most 20 boxes"
    rowIcon: "outlined square, 28px, icon in its meaning"
    primaryButton: "{colors.bone}"
  signage:
    cardRadius: "{rounded.card}"
    controlRadius: "{rounded.control}"
    chipRadius: "{rounded.chip}"
    fieldRadius: "{rounded.field}"
    dialogRadius: "{rounded.dialog}"
    cardFill: "{colors.stone-raised}"
    cardBorder: "none"
    grid: "none"
    numberSize: "{typography.big-number-signage}"
    sectionTitle: "{typography.title-section}"
    useMarker: "dot, 16px: filled available, ring spent"
    hpDisplay: "bar on a {colors.rune} track"
    rowIcon: "square filled with its meaning, 32px"
    primaryButton: "{colors.ember}"
components:
  button-filled:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.obsidian}"
    typography: "{typography.label}"
    rounded: "{rounded.notebook}"
    height: "48px"
  button-filled-signage:
    backgroundColor: "{colors.ember}"
    textColor: "{colors.on-ember}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-tonal:
    backgroundColor: "#342D45"
    textColor: "{colors.ember}"
    borderColor: "{colors.ember}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-tonal-damage:
    backgroundColor: "#3C2630"
    textColor: "{colors.blood}"
    borderColor: "{colors.blood}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-tonal-heal:
    backgroundColor: "#283434"
    textColor: "{colors.moss}"
    borderColor: "{colors.moss}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-outlined:
    backgroundColor: "transparent"
    textColor: "{colors.bone}"
    borderColor: "{colors.edge}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-text:
    backgroundColor: "transparent"
    textColor: "{colors.ember}"
    typography: "{typography.label}"
    height: "48px"
  card:
    backgroundColor: "transparent"
    borderColor: "{colors.rune}"
    textColor: "{colors.bone}"
    rounded: "{rounded.notebook}"
    padding: "16px"
  card-signage:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    rounded: "{rounded.card}"
    padding: "16px"
  card-striped:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    stripeColor: "{colors.old-gold}"
    stripeWidth: "4px"
  section-header:
    textColor: "{colors.bone-muted}"
    typography: "{typography.title-section-small-caps}"
  section-header-signage:
    textColor: "{colors.bone}"
    typography: "{typography.title-section}"
  row-icon:
    borderColor: "{colors.rune}"
    textColor: "{colors.arcane}"
    rounded: "{rounded.row-icon-outline}"
    size: "28px"
  row-icon-signage:
    backgroundColor: "{colors.arcane}"
    textColor: "{colors.obsidian}"
    rounded: "{rounded.row-icon-filled}"
    size: "32px"
  use-marker:
    borderColor: "{colors.bone}"
    crossColor: "{colors.bone-muted}"
    size: "16px"
    gap: "6px"
  hp-meter:
    backgroundColor: "{colors.rune}"
    fillColor: "{colors.moss}"
    lowFillColor: "{colors.blood}"
    temporaryColor: "{colors.arcane}"
    height: "10px"
  hp-meter-signage:
    backgroundColor: "{colors.rune}"
    rounded: "{rounded.full}"
    height: "8px"
  app-bar:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    typography: "{typography.title}"
  tab:
    textColor: "{colors.bone}"
    typography: "{typography.tab}"
  chip:
    backgroundColor: "transparent"
    textColor: "{colors.bone}"
    borderColor: "{colors.edge}"
    typography: "{typography.label}"
    rounded: "{rounded.notebook}"
  chip-action-type:
    textColor: "{colors.ember}"
    typography: "{typography.label}"
    rounded: "{rounded.card}"
  chip-requirement:
    backgroundColor: "transparent"
    textColor: "{colors.moss}"
    typography: "{typography.label}"
    rounded: "{rounded.chip}"
  badge:
    backgroundColor: "{colors.old-gold}"
    textColor: "#000000"
    typography: "{typography.badge}"
    rounded: "{rounded.full}"
  text-field:
    backgroundColor: "transparent"
    textColor: "{colors.bone}"
    borderColor: "{colors.edge}"
    typography: "{typography.body}"
    rounded: "{rounded.notebook}"
  navigation-bar:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    typography: "{typography.nav-label}"
  navigation-rail:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    typography: "{typography.nav-label}"
  map-island:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    rounded: "{rounded.card}"
  dialog:
    backgroundColor: "{colors.stone}"
    textColor: "{colors.bone}"
    rounded: "{rounded.notebook-dialog}"
  snack-bar:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    stripeColor: "{colors.ember}"
    stripeWidth: "4px"
    rounded: "{rounded.control}"
  connection-band:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone-muted}"
    stripeColor: "{colors.arcane}"
    stripeWidth: "4px"
  offline-band:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone-muted}"
    stripeColor: "{colors.blood}"
    stripeWidth: "4px"
  dice-fab:
    backgroundColor: "{colors.ember}"
    textColor: "{colors.bone}"
    rounded: "{rounded.resin}"
    size: "56px"
---

# Design System: OpenTRPG

<!-- impeccable:design-map -->
Name: OpenTRPG
Colors: primary: ember #BD9FF2; secondary: old-gold #EBC166; tertiary: arcane #7AAEEF; neutral: obsidian #100D18; semantic: moss #73CB87; primary: ember-light #664893 (+20 more in the sidecar)
Fonts: Cinzel (display: campaign and character names only); Atkinson Hyperlegible Next (headline, title, title-section, title-section-small-caps, big-number, hp-figure, numeric, body, body-small, label, tab, nav-label, badge)
Spacing: xs 4px, sm 8px, md 16px, lg 20px, grid 16px, touch 48px, fab-clearance 96px, list-pane 420px
Radius: Notebook 3px (dialogs 8px); Signage field 4px, chip 8px, control 10px, card 12px, dialog 20px; tab-indicator 3px, dice button 16px, full 9999px
North Star: "The dungeon notebook": what is spent is crossed out, nothing disappears
Rules:
- The Color-Works Rule. Each colour has a job: `ember` acts and selects, `blood` hurts, `moss` heals, `arcane` is magic and secret messages, `old-gold` is whatever awaits your decision or your turn. The four meanings are the same in every palette.
- The Shared-Widget Rule. Screens never branch on the style; only the shared widgets (`StyledCard`, `UseMarkers`, `HpMeter`, `AmountMeter`, `RowIcon`, `SectionHeader`, `BigNumber`, `StyleBackground`) read the style tokens.
- The Crossed-Out Rule. Uses, slots, HP and death saves are markers: a spent one is crossed out (Notebook) or emptied (Signage), never hidden.
- The Name-Only Rule. Cinzel is only for campaign and character names; every other title is the body face.
- The Asked-For Rule. Nothing opens a screen the user did not ask for; what waits goes to "To do".
Elevation:
- Standard FAB (elevation 3; 4 on hover, 2 on press): the generic Material FAB.
- (+1 more)
Don't:
- Don't use gold (`old-gold`) as a border, rule, section icon or ornament; it is reserved for whatever awaits your decision or your turn, inside a `ReservedGold` or as a stripe or edge on what waits.
- Don't branch on the style in a screen, or hard-code a radius, a card fill or a card border; use `StyledCard` or the theme.
- Don't show a game amount with a `LinearProgressIndicator`; use `HpMeter`, `UseMarkers` or `AmountMeter`.
- Don't put more than one icon action in a campaign's bar; the rest go in the menu with text.
- Don't use a resin fill or grain; surfaces are flat tokens.
- Don't write a fixed colour (`Color(0x…)`) in a screen; no colour outside the tokens.
- Don't fall into the grey banking-app sheet with a timid accent.
- Don't put a shadow or ring on the dice button.
- Don't use Cinzel for anything but campaign and character names.
- Don't add a palette or variant without it passing the measured contrast test.
- Don't paint a class colour on a button or a value; it goes only on the class stripe and icon.
- Don't fill a band, a snackbar or a notice with an accent; use the raised surface with a 4 px stripe.
- Don't paint money in gold.
- Don't write the `→` character in a bare `Text`: it falls back to another font.
- Don't let the bottom bar or rail text grow above 1.15x.
- Don't open a screen on an event, block back, or leave a wizard without a way out.
- Don't use a sound or a colour as the only sign of an event.
Map: .impeccable/design.json
Map: app/packages/core/lib/core/theme/palettes.dart
Map: app/packages/core/lib/core/theme/style_tokens.dart
Map: app/packages/core/lib/core/theme/style_widgets.dart
Map: app/packages/core/lib/core/theme/reserved_gold.dart
Map: app/packages/core/lib/core/ui/adaptive_scaffold.dart
Map: desktop/
Map: app/assets/brand/opentrpg-mark.svg
Map: app/packages/dnd5e/lib/i18n/glossary.dart

## North star

**The dungeon notebook**: the squared notebook where the map is drawn and boxes are crossed out
in pencil. Its signature: **what is spent is crossed out**. HP, spell slots and resource uses are
boxes; a spent one carries a cross; nothing disappears, so the table sees how much there was and
how much is left. The same navigation, tabs and sheet order serve a second style, **Signage**, for
whoever prefers to read from across the table: large numbers, filled pictograms, no grid.

## Styles

Two styles share navigation, order, palettes and meanings; the user picks one in Personalization
after the palette. Each style is a set of tokens (`StyleTokens`, `app/packages/core/lib/core/theme/style_tokens.dart`)
that the Material themes and the shared widgets read.

| Token | Notebook (default) | Signage |
| --- | --- | --- |
| Card | frame: no fill, `rune` border | raised fill (`stone-raised`), no border |
| Corners | 3 px everywhere, dialogs 8 px | cards 12, controls 10, chips 8, fields 4, dialogs 20 |
| Background | faint 16 px grid, `rune` at 30 % | none |
| Key number | 36 px | 56 px |
| Section title | small caps, 12 px, `bone-muted` | sentence case, 16 px, `bone` |
| Use markers | crossed boxes | dots: filled available, ring spent |
| HP | a row of at most 20 boxes | a bar on a `rune` track |
| Row icon | outlined 28 px square, icon in its meaning | 32 px square filled with its meaning |
| Main button | ink (`bone` fill, page-coloured text) | the accent (`ember`) |

- **Notebook.** Cards are frames and the grid shows through them; buttons are filled. Beyond
  20 HP each box is a fraction of the maximum and the row keeps 20 boxes. The grid follows the
  textures switch and sits once behind a screen body (`StyleBackground`).
- **Signage.** Each row starts with its pictogram in a square of its colour (blue for magic, gold
  when a decision waits, neutral `rune` otherwise); the key numbers read from the other end of the
  table.

## Shared widgets

Screens use these and never branch on the style:

- `StyledCard`: every card-like surface. `selected:` puts an `ember` edge over a 16 % `ember` tint
  (the picked option, the open item of a list); `outline:` an edge in a meaning (`old-gold` for what
  awaits a decision, the error colour for an invalid step); `stripe:` a 4 px start edge on the
  raised surface (the To do tray and an active class panel state in `old-gold`, the messages inbox
  and a class panel target in `arcane`, the death save note and the content pack warnings in
  `blood`).
- `UseMarkers`: spell slots, resource uses, class panel uses and death saves; available first,
  spent last. Up to 10 uses are markers; a larger pool is a number with − / + and an
  `AmountMeter`.
- `HpMeter`: every HP display, `moss` above 25 % and `blood` at 25 % or less, temporary HP after the
  current ones in `arcane`.
- `AmountMeter`: any other amount with a maximum (resource pools, counters with a tick per
  threshold), drawn like the HP meter.
- `RowIcon`: the start of each row that has a type (action, spell, slot, resource, item, To do,
  request, message, shop). The icon accompanies the text, never replaces it.
- `SectionHeader`: every section title, always the body face; it can carry a leading icon, a
  trailing count or action and a note underneath.
- `BigNumber`: the main figure of the sheet band, the DM sheet and the combatant sheet.
- `StyleBackground`: the grid behind a Notebook screen.

## Colour

Two layers. The **palette** (what the user picks) gives the surfaces, the text, the lines and one
accent to act and select (`ember`). The **meanings** do not change with the palette; only their
lightness changes between dark and light:

| Meaning | Dark | Light |
| --- | --- | --- |
| `blood`: damage, losing, rejected | `#ED756E` | `#B02A2D` |
| `moss`: healing, recovering, approved | `#73CB87` | `#21763C` |
| `arcane`: magic, secret messages | `#7AAEEF` | `#2863AB` |
| `old-gold`: awaits your decision or your turn | `#EBC166` | `#8D6300` |

Each colour has one job:

| Token | Job | Not for |
| --- | --- | --- |
| `ember` (palette accent) | act: selection, Signage's main button | decoration |
| `old-gold` | what awaits your decision or your turn | borders as ornament, section icons, money |
| `arcane` | magic (slots, concentration), secret messages | generic links |
| `moss` | healing, recovering, approved | generic form success |
| `blood` | damage, losing, rejected, offline | messages, neutral notices |
| `bone` / `bone-muted` | text, Notebook's main button | large surfaces |

Each palette's accent stays out of those hues: Nebula (default) lavender over graphite with a hint of
violet, Onyx bone white over neutral grey (the sober one), Amber copper over warm brown, Abyss
turquoise over very dark green, Glacier ice over night blue, Dragon blood rosy ruby over dark wine.
The values live in `app/packages/core/lib/core/theme/palettes.dart` and `meanings.dart`.

- **Lines.** `edge` draws fields and controls (outlined buttons, chips, segmented buttons, text
  fields: `ColorScheme.outline`); `rune` only separates cards and dividers (`outlineVariant`) and
  draws the grid.
- **Tonal buttons.** 16 % of the colour over the card, with a border and text of the colour.
- **Bands and notices.** Snackbars, the connection and offline bands and the notices inside a
  screen use the raised surface with a 4 px stripe of the colour (`StripeBorder`, `StripeBand`,
  `StyledCard(stripe:)`): the snackbar stripe is `ember` by default and `arcane` for a secret
  message, the reconnecting band `arcane`, the offline bands `blood`. An accent never fills a whole
  band.
- **Light mode** is almost white paper; colour goes only on actions and meanings.
- **One accent per screen** to act. A meaning appears only where a value carries it.
- **Class colours** go only on the class stripe and icon, never on buttons. A content pack declares
  them per class (`color`, [content-packs.md](docs/content-packs.md#class-colours)); the SRD's 12
  share OKLCH lightness 0.72 and chroma 0.10. A class without one takes the palette accent; the
  user can turn them off ("Class color on the sheet").
- **Measured contrast**, checked by `app/test/palettes_test.dart` in all 12 variants: text on the
  page 16:1 (13.4:1 on cards), secondary text 6.4:1, primary button text 6.5:1, meanings on cards
  4.6:1, `edge` on every surface 3.35:1. `app/test/style_contrast_test.dart` measures the pairings a
  style changes (the ink button, the filled row icons).
- **Personalization** lists, in this order: Mode (System, the default, first; then Dark and Light),
  Palette (each card shows its page, an "Aa" sample and its button, nothing else), the style, the
  meaning colours once, the fonts, the class colour switch, then text size, surfaces and animations.
  Each is its own section so a new one can slot in between.

## Typography

- **Cinzel only for names**: campaign and character names (`AppTypography.name`). The user can swap
  the name face in Personalization (Almendra, IM Fell English or the body face).
- **Atkinson Hyperlegible Next** for everything else by default: headlines, app bars, dialogs,
  section titles, buttons, notices, tabs and numbers (the user can pick Source Sans 3, Lora or the
  system face). Never Cinzel in a notice, button, chip, tab or number.
- Numbers that change in place (HP, counters, uses) use tabular figures.
- Section titles follow the style: small caps (upper case text with 0.6 px tracking; the bundled
  faces have no `smcp`) in Notebook, sentence case in Signage. The original string stays the
  semantics label.

## Icons

- The project's own set (`app/assets/icons/`, 24x24, 2 px stroke, straight segments, marked
  corners); new ones are drawn with the rules of `app/assets/icons/ATTRIBUTION.md`.
- **An icon goes with its text, never instead of it**: every tab, every button that rolls dice
  (the `dice` icon), every typed row (item by category, spell by school, action by type, class
  panel block), every condition and every damage type shows its icon before its label.
- What is used (attack, spell, slot, resource, item, class panel block) sits in a square
  (`RowIcon`); its box (thin outlined square in Notebook, filled square in Signage) comes from the
  style (`StyleTokens.rowIcon`), never from the screen. What is happening (conditions,
  concentration) is a round chip in its meaning.
- **Chips, tabs and short labels** use `IconLabel` / `IconTab`, or the chip's own avatar.
- Families: conditions, damage types, abilities, schools of magic, item categories, action types
  and the class panel blocks (uses, counter, amount pool, dice pool, state, target, stored rolls,
  hit point casting); the mapping from SRD index to icon lives in
  `app/packages/dnd5e/lib/ui/rule_icons.dart` and the system's `itemCategoryIcon`.

## Class panel

The class panel shows what the class spends, in the order of the turn: active states and targets,
what is spent in the turn (pools, counters, casting paying hit points), what is spent per rest
(boxes, stored rolls), then one-line notes. A class without blocks has no panel.

- **Blocks.** Uses (boxes), counter, amount pool, dice pool, state, target, stored rolls and hit
  point casting; each is a row with its `RowIcon`, name, cost and action, like the other combat
  rows. Blocks draw nothing of their own: they compose the shared widgets, so the style reaches
  them without panel code.
- **Use boxes.** A use is a `UseMarkers` marker: a spent one is crossed out (Notebook) or emptied
  (Signage). Up to 8 uses are markers, the whole row a 48 dp tap target (tap spends, long press
  restores); more read as a big number with − and +.
- **Active.** A state that is on is a `StyledCard` with an `old-gold` stripe and an End button (it
  awaits your decision to end it, `GoldReason.active`); a target gets an `arcane` stripe, the name
  and Remove.
- **Stored rolls** are one outlined button per stored value; a tap uses it.
- **Hit points as payment.** Casting paying hit points shows its cost in `blood` and confirms in the
  same sheet ("HP 31 → 21 · uses 4 → 3", Cast) before spending anything.

## Hit points header

On phones the header is one line of hit points (the current figure a `BigNumber`) and one
`HpMeter`: the meter shares its line with a single "± HP" button, which opens a sheet where a
signed amount (`−7`, `+5`) applies at once and Damage, Heal and Temporary remain one tap away. The
wide layout keeps Damage, amount and Heal under the meter.

## Shape and depth

- Corners come from the style (table above); controls, chips, fields and dialogs follow it through
  the Material themes, so a plain `Card` or `FilledButton` already matches.
- Everything is flat tokens: no resin fill, no grain, no wobble. The resin survives only in the
  brand mark.
- The dice button is the 56 px accent square with 16 px corners, without shadow or ring.
- Floating panels and map islands keep their elevation: they float over the map.

## Behaviour

- **No forced screens.** An event never opens a screen or blocks back. It is told (in-app notice;
  in the background a sound and a system notification) and what it leaves to do goes to "To do".
- **To do.** A tray at the top of My session, under the character selector, while something waits:
  one row per item (`RowIcon`, short text, progress, "Open"), on the raised surface with an
  `old-gold` stripe. It folds and never hides itself while something waits. The My session tab and
  the campaign card on the home list carry an `old-gold` count of items not opened yet; it drops
  when the item is opened, not when the screen is seen.
- **Pausable wizards.** Creation, level up and the other wizards always show a way out; what was
  done is kept, and a level up waiting in To do says which step is next.
- **No empty steps.** A wizard step with nothing to choose is neither shown in the rail nor
  counted ("Step 7 of 9"). Character creation asks for the subclass in the class step when the
  class gets it at level 1, as level up does at that level.
- **Alerts.** In the foreground only the in-app notice shows; in the background a cue and a system
  notification follow. A secret message never shows its text on the lock screen.
- **Alerts permission (Android).** Once at start after signing in, a plain full screen asks to turn
  on alerts (see Sound); "Not now" postpones it and it is offered once more, then never again. The
  settings keep the switch.
- **Alerts and sounds.** A settings screen from Profile: the permission state with "Turn on", Table
  alerts and Sounds switches, the app volume (independent of the system volume) and vibration; the
  Alerts group with one switch per event row; the Game group at a low volume of its own with one
  switch per game cue; Pack sounds, off by default.
- **Delivery state.** "Sent to the table" on the DM table lists the last things the DM sent, one
  line each ("<what> → <character>" over "Sent 11:03 · Seen 11:03 · Completed 11:04"; a secret
  message says "Read"). The envelope is `arcane`, the rest muted; no gold, nothing there waits for
  the DM.
- **Money.** Always one amount in gold ("15.5 gp", thousands grouped from 10 000 on, up to two
  decimals), never in gold colour; the coin breakdown (pp, gp, sp, cp) is a tap away in a
  breakdown sheet.
- **Units.** Distances and weights show in metric or imperial as the user picks in
  Personalization; metric by default in Spanish, imperial otherwise. Long rules texts keep their
  units as written.
- **Session ended.** When the session cannot be renewed, a bottom sheet over the current screen
  says so with "Sign in again" and "View offline"; never a generic error or an endless reconnecting
  band. Signing in again returns to where the user was.
- **Offline.** A thin band (`StripeBand`): the raised surface with a 4 px `blood`
  stripe, a small cloud icon in `blood` and muted text that says how old the data is, plus Retry
  (or "Sign in again" when the session ended); write buttons are disabled. Reconnecting is the same
  band with an `arcane` stripe, a sync icon and the seconds to the next try.
- **Long lists** (inventory, shop, stash, messages, lore) carry search on top and filters as chips
  with their count.

## Motion

- A spent use is crossed out (or emptied) in 180 ms, like a pencil stroke.
- Pages fade in 200 ms; nothing overshoots.
- None of it when the system asks to reduce motion or the user lowers animations.

## Desktop

- The DM's sidebar is grouped (Game, World, Trade, Reference, Campaign); the map with the
  initiative is "Combat and map".
- Player and non-player characters are never mixed: on the DM table the party comes first and the
  NPCs in their own section after it; party actions without a selection apply to the party only.
- The desktop adapts the layout (sidebar, tabs, two panes, shortcuts), not the visual language.

## Sound

The table is shared: a sound tells, it never takes over. Every cue is short, soft at the start and
end, and quiet by default; none of them forces a screen or interrupts what the user is doing.

- `level-up`: the DM grants a level. The most festive cue, a rising bright arpeggio.
- `rest`: a short or long rest is approved or finished. A low warm chord that fades slowly.
- `message`: a secret message arrives. A wax seal: a soft thump and a short warm tone.
- `request`: a change or rest request reaches the DM. Two rising notes, a polite question.
- `approved` / `rejected`: the player's request is resolved. Three notes up in major, or two
  gentle notes down.
- `turn`: it is your turn in an encounter. A single bell-like ping.
- `shop`: a shop opens or a purchase goes through. A few bright coin clinks.
- `activation`: a feature, item or spell is activated. A short rising shimmer.
- `dice`: a dice roll. A short rattle that settles.

Game cues follow what happens to a character in play. They are shorter and quieter than the
others, so they can repeat during a fight without tiring the table.

- `spend`: a class resource or a spell slot is spent. A tiny gem tick, under 0.15 s.
- `recover`: resources come back (a rest applied to the sheet, a recovery feature). A soft rising
  shimmer.
- `damage`: the DM applies damage to your character. A dull low thud, never alarming.
- `heal`: your character is healed. Two warm notes rising a fifth.
- `down`: your character drops to 0 HP and must roll death saves. A low double heartbeat over a
  falling tone; heavier than `damage`, never a scare.
- `concentration`: a concentration save is failed and the effect ends. A held glassy tone that
  cracks and fades.

Don't use a sound as the only sign of an event; the screen always says it too.

Game cues play at the game volume (40% of the app volume by default); pack sounds are off until
the user turns them on in "Alerts and sounds".

The alerts permission screen (Android, once at start after signing in) is a plain full screen: the
`bell` icon in an `ember` ring on `stone`, the title in the title font, one sentence of body text,
a filled "Turn on alerts" button at the bottom and a text "Not now" under it. No illustration, no
gold.
