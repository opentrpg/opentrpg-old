---
name: OpenTRPG
description: In-person tabletop RPG companion with a "resin dice" identity over a graphite night.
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
  field: "4px"
  tab-indicator: "3px"
  hp-bar: "6px"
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
  touch: "48px"
  fab-clearance: "96px"
  list-pane: "420px"
components:
  button-filled:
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
    backgroundColor: "{colors.stone}"
    textColor: "{colors.bone}"
    rounded: "{rounded.card}"
    padding: "16px"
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
    typography: "{typography.label}"
    rounded: "{rounded.chip}"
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
    rounded: "{rounded.field}"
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
    rounded: "{rounded.dialog}"
  snack-bar:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    stripeColor: "{colors.ember}"
    stripeWidth: "4px"
    rounded: "{rounded.control}"
  connection-band:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    stripeColor: "{colors.arcane}"
    stripeWidth: "4px"
  hp-bar:
    backgroundColor: "{colors.stone-raised}"
    rounded: "{rounded.hp-bar}"
    height: "12px"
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
Fonts: Cinzel (display: campaign and character names); Atkinson Hyperlegible Next (headline, title, title-section, hp-figure, numeric, body, body-small, label, tab, nav-label, badge)
Spacing: xs 4px, sm 8px, md 16px, lg 20px, touch 48px, fab-clearance 96px, list-pane 420px
Radius: field 4px, tab-indicator 3px, hp-bar 6px, chip 8px, control 10px, card 12px, resin 16px, dialog 20px, full 9999px
North Star: "The resin dice set on the night table"
Rules:
- The Color-Works Rule. Each colour has a job: `ember` acts and selects, `blood` hurts, `moss` heals, `arcane` is magic and secret messages, `old-gold` is whatever awaits your decision or your turn. The four meanings are the same in every palette.
- (+9 more)
Elevation:
- Standard FAB (elevation 3; 4 on hover, 2 on press): the generic Material FAB.
- (+1 more)
Don't:
- Don't use gold (`old-gold`) as a border, rule, section icon or ornament; it is reserved for whatever awaits your decision or your turn, inside a `ReservedGold`.
- Don't put more than one icon action in a campaign's bar; the rest go in the menu with text.
- Don't use a resin fill or grain; surfaces are flat tokens.
- Don't write a fixed colour (`Color(0x…)`) in a screen; no colour outside the tokens.
- Don't go back to the obsidian, ember and parchment skin with a runic border on every card.
- Don't fall into the grey banking-app sheet with a timid accent.
- Don't put a shadow or ring on the dice button.
- Don't use Cinzel for anything but campaign and character names.
- Don't add a palette or variant without it passing the measured contrast test.
- Don't paint a class colour on a button or a value; it goes only on the class stripe and icon.
- Don't fill a band or a snackbar with an accent; use the raised surface with a 4 px stripe.
- Don't paint money in gold or use "gp"/"sp" in the interface.
- Don't write the `→` character in a bare `Text`: it falls back to another font.
- Don't let the bottom bar or rail text grow above 1.15x.
- (+1 more)
Map: .impeccable/design.json
Map: app/packages/core/lib/core/theme/palettes.dart
Map: app/packages/core/lib/core/theme/reserved_gold.dart
Map: app/packages/core/lib/core/ui/adaptive_scaffold.dart
Map: desktop/
Map: app/assets/brand/opentrpg-mark.svg
Map: app/packages/dnd5e/lib/i18n/glossary.dart

## Styles

Two styles share navigation, order, palettes and meanings; the user picks one in Personalization
after the palette. **Notebook** (default): a faint 16 px grid, cards as frames, 3 px corners, the
main button in ink, small-caps section titles, spent things crossed out in boxes (HP as a row of
20). **Signage**: no grid, filled raised cards, rounder corners, very large key numbers, an HP bar,
uses as dots (filled available, ring spent), row pictograms in a square filled with their meaning.
Screens use the shared widgets (`StyledCard`, `UseMarkers`, `HpMeter`, `RowIcon`, `SectionHeader`,
`BigNumber`, `StyleBackground`) and never branch on the style. Cinzel is only for campaign and
character names; every other title uses the body face. A spent use is crossed out in 180 ms and
pages fade in 200 ms without overshoot, none of it when motion is reduced.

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

Each palette's accent stays out of those hues: Nebula (default) lavender over graphite with a hint of
violet, Onyx bone white over neutral grey (the sober one), Amber copper over warm brown, Abyss
turquoise over very dark green, Glacier ice over night blue, Dragon blood rosy ruby over dark wine.
The values live in `app/packages/core/lib/core/theme/palettes.dart` and `meanings.dart`.

- **Lines.** `edge` draws fields and controls (outlined buttons, chips, segmented buttons, text
  fields: `ColorScheme.outline`); `rune` only separates cards and dividers (`outlineVariant`).
- **Tonal buttons.** 16 % of the colour over the card, with a border and text of the colour.
- **Bands and notices.** Snackbars and the connection and offline bands use the raised surface with a
  4 px stripe of the colour (`StripeBorder`, `StripeBand`): the snackbar stripe is `ember` by default
  and `arcane` for a secret message, the reconnecting band `arcane`, the offline bands `blood`. An
  accent never fills a whole band.
- **Light mode** is almost white paper; colour goes only on actions and meanings.
- **One accent per screen** to act. A meaning appears only where a value carries it.
- **Class colours** go only on the class stripe and icon, never on buttons. A content pack declares
  them per class (`color`, [content-packs.md](docs/content-packs.md#class-colours)); the SRD's 12
  share OKLCH lightness 0.72 and chroma 0.10. A class without one takes the palette accent; the
  user can turn them off ("Class color on the sheet").
- **Measured contrast**, checked by `app/test/palettes_test.dart` in all 12 variants: text on the
  page 16:1 (13.4:1 on cards), secondary text 6.4:1, primary button text 6.5:1, meanings on cards
  4.6:1, `edge` on every surface 3.35:1.
- **Personalization** lists, in this order: Mode (System, the default, first; then Dark and Light),
  Palette (each card shows its page, an "Aa" sample and its button, nothing else), the style, the
  meaning colours once, the fonts, the class colour switch, then text size, surfaces and animations.
  Each is its own section so a new one can slot in between.

## Icons

The project's own set (`app/assets/icons/`, drawing rules in its `ATTRIBUTION.md`).

- **An icon goes with its text, never instead of it**: every tab, every button that rolls dice,
  every typed row (item by category, spell by school, action by type, class panel block), every
  condition and every damage type shows its icon before its label.
- **Row icons** go through `RowIcon`; its box (none, thin outlined square or filled square) comes
  from the style (`StyleTokens.rowIcon`), never from the screen.
- **Chips, tabs and short labels** use `IconLabel` / `IconTab`, or the chip's own avatar.
- Families: conditions, damage types, abilities, schools of magic, item categories, action types
  and the class panel blocks; the mapping from SRD index to icon lives in
  `app/packages/dnd5e/lib/ui/rule_icons.dart` and the system's `itemCategoryIcon`.

## Class panel

The class panel shows what the class spends, in the order of the turn: active states and targets,
what is spent in the turn (pools, counters, casting paying hit points), what is spent per rest
(boxes, stored rolls), then one-line notes. A class without blocks has no panel.

- **Use boxes.** A use is a box; a spent use is the same box crossed out. Up to 8 uses are boxes;
  more read as a big number with − and +. The box is one shared widget (`Pip`), so a visual style
  changes it in one place; blocks never draw their own.
- **Active.** A state that is on gets a 4 px `old-gold` stripe and a gold End (it awaits your
  decision to end it, `GoldReason.active`); a target gets an `arcane` stripe, the name and Remove.
- **Hit points as payment.** Casting paying hit points shows its cost in `blood` and confirms in the
  same sheet ("HP 31 → 21 · uses 4 → 3", Cast) before spending anything.

## Hit points header

On phones the header is one line of hit points and one bar: the bar shares its line with a single
"± HP" button, which opens a sheet where a signed amount (`−7`, `+5`) applies at once and Damage,
Heal and Temporary remain one tap away. The wide layout keeps Damage, amount and Heal under the bar.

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
