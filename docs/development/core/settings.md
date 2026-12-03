# Appearance (features/settings)

- "Customization" holds the mode, palette, fonts, class colors, text size, textures and the
  animation level (`motionSettingsProvider`) of this device, in that order (DESIGN.md, "Colour"); the
  meaning colours show once under the palettes (`AppearanceMeanings`). Everything applies at once and
  is stored locally in `shared_preferences`; the defaults apply when nothing is stored, a stored value
  is unknown or there is no storage. System is the default mode. The class color switch and its
  section title come from the game system (`AccentColorTexts`).
- The live preview is built in its own `Theme` so it follows the settings before the app theme
  around it rebuilds. The card content comes from the default game system
  (`GameSystemUi.appearanceSample`, D&D 5e: a level 5 wizard); `AppearanceSampleScope` hands it the
  numeric style of the fonts being previewed. The 5e sample paints its class icon with the
  wizard's catalog colour through `classAccent` (the palette accent when the catalog has none or class
  colors are off).
- The tiles draw their ink on a transparent `Material` above the painted background.
- Units (`MeasureUnits`, `core/units/measure_units.dart`): metric or imperial, stored as `appearance.units`; with
  nothing stored the default follows the language (metric in Spanish, imperial otherwise). `OpenTrpgApp` hands the
  choice to `applyMeasureUnits` and, when it changes, rebuilds every element so the plain formatting functions of the
  game systems (which read `measureUnits()`) redraw at once.
- `reset` removes the stored values (the keys in `appearanceKeys`).
