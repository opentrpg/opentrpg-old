---
name: OpenTRPG
description: In-person tabletop RPG companion with a "resin dice" identity over a violet night.
colors:
  ember: "#B77CFF"
  old-gold: "#F3C55A"
  arcane: "#6CB8FF"
  moss: "#4ED39A"
  blood: "#FF5C86"
  obsidian: "#0F0A1C"
  stone: "#1A1330"
  stone-raised: "#241B40"
  bone: "#F2ECFF"
  bone-muted: "#B6AAD6"
  rune: "#3B2E63"
  on-ember: "#000000"
  ember-light: "#6A2FC4"
  old-gold-light: "#8A5F00"
  arcane-light: "#1F5FA8"
  moss-light: "#1E7A52"
  blood-light: "#B0234B"
  obsidian-light: "#F3EEFC"
  stone-light: "#E8E0F8"
  stone-raised-light: "#EEE8FA"
  bone-light: "#1A1030"
  bone-muted-light: "#4E4470"
  rune-light: "#B6A8DA"
  on-ember-light: "#FFFFFF"
typography:
  display:
    fontFamily: "Cinzel, serif"
    fontSize: "36px"
    fontWeight: 400
    lineHeight: 1.22
  headline:
    fontFamily: "Cinzel, serif"
    fontSize: "28px"
    fontWeight: 700
    lineHeight: 1.29
  title:
    fontFamily: "Cinzel, serif"
    fontSize: "22px"
    fontWeight: 700
    lineHeight: 1.27
  title-section:
    fontFamily: "Cinzel, serif"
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
    backgroundColor: "#402C62"
    textColor: "{colors.bone}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-tonal-damage:
    backgroundColor: "#512545"
    textColor: "#FE6A92"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-tonal-heal:
    backgroundColor: "#264149"
    textColor: "{colors.moss}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-outlined:
    backgroundColor: "transparent"
    textColor: "{colors.bone}"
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
    backgroundColor: "{colors.bone}"
    textColor: "{colors.obsidian}"
    rounded: "{rounded.control}"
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
Colors: primary: ember #B77CFF; secondary: old-gold #F3C55A; tertiary: arcane #6CB8FF; neutral: obsidian #0F0A1C; semantic: moss #4ED39A; primary: ember-light #6A2FC4 (+18 more in the sidecar)
Fonts: Cinzel (display, headline, title, title-section); Atkinson Hyperlegible Next (hp-figure, numeric, body, body-small, label, tab, nav-label, badge)
Spacing: xs 4px, sm 8px, md 16px, lg 20px, touch 48px, fab-clearance 96px, list-pane 420px
Radius: field 4px, tab-indicator 3px, hp-bar 6px, chip 8px, control 10px, card 12px, resin 16px, dialog 20px, full 9999px
North Star: "The resin dice set on the night table"
Rules:
- The Color-Works Rule. Each accent has a job: `ember` acts, `blood` hurts, `moss` heals, `arcane` is magic, `old-gold` is whatever awaits your decision or your turn.
- (+9 more)
Elevation:
- Standard FAB (elevation 3; 4 on hover, 2 on press): the generic Material FAB.
- (+1 more)
Don't:
- Don't use gold (`old-gold`) as a border, rule, section icon or ornament; it is reserved for whatever awaits your decision or your turn, inside a `ReservedGold`.
- Don't put more than one icon action in a campaign's bar; the rest go in the menu with text.
- Don't use resin (`ResinSurface`) outside the HP bar, the dice button, the portrait ring and the logo.
- Don't write a fixed colour (`Color(0x…)`) in a screen; no colour outside the tokens.
- Don't go back to the obsidian, ember and parchment skin with a runic border on every card.
- Don't fall into the grey banking-app sheet with a timid accent.
- Don't put a shadow or ring on the dice button.
- Don't use Cinzel in tabs, buttons or chips.
- Don't add a palette or variant without it passing the AA contrast test.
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
