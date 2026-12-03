# Theme (`core/theme`)

## Identity
- "Resin dice": night ground (`obsidian`), tonal cards (`stone`), light text (`bone`) and the accents of
  a resin set: `ember` (primary), `arcane` (magic), `moss` (healing), `blood` (damage), `oldGold`
  (glitter). Token names come from the first identity and stay; the old parchment names are aliases.
- Field names follow the dark variant; in the light variant `obsidian` holds the page background,
  `stone` the cards and `bone` the text (every field is a role).
- `*Text` variants of the accents are the accent itself when it reads (WCAG AA, 4.5:1) on page, card
  and raised surfaces, else moved towards `bone` just enough. Use them for labels and numbers.
- `AppTokens` is a `ThemeExtension`; `context.tokens` falls back to the tokens of the current
  brightness when the theme has none (plain `ThemeData` in tests).

## Palettes
- `AppPalette` sets fill every token role in a dark and a light variant. Semantic roles keep their
  meaning in every set. Enum keys come from the first identity: the stored choice of every user must
  still resolve, so never rename them.
- A test checks every variant: `bone` and `boneMuted` reach WCAG AA on the three surfaces, button
  text reaches it on `ember`. Only the sober set (graphite) does not recommend class colours.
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
- Hairlines use the set's line colour, never gold. Cards use polished-resin corners (12), not carved
  stone.
- Tonal buttons: dark blends the tone into `stone`; light lays it over a grey as light as the card
  (a light tint over a tinted card reads as grey, i.e. disabled). Text must reach WCAG AA.
- Navigation labels are 12 px so five fit in 400 dp up to `navigationBarMaxTextScale`; the rail
  replaces the bar from 840 dp.
- Snack bars are inverted (text colour as background). The page transition theme keeps the iOS back
  swipe.
- Text button colour: the first of ember, blood or text colour that reads on the page.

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
  `fileName`.

## Contrast
- WCAG 2.x luminance and ratio helpers; `readableOn` moves a colour towards a target in small steps
  until it reaches the ratio on every background (the target must reach it itself).
