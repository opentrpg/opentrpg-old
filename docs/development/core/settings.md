# Appearance (features/settings)

- "Customization" holds the palette, mode, fonts, text size, class colors, textures and the
  animation level (`motionSettingsProvider`) of this device. Everything applies at once and is
  stored locally in `shared_preferences`; the defaults apply when nothing is stored, a stored value
  is unknown or there is no storage. Dark is the default mode.
- The live preview is built in its own `Theme` so it follows the settings before the app theme
  around it rebuilds. The card content comes from the default game system
  (`GameSystemUi.appearanceSample`, D&D 5e: a level 5 wizard); `AppearanceSampleScope` hands it the
  numeric style of the fonts being previewed. The 5e sample uses the palette accent with class
  colors off and adjusts the class color to reach a 3:1 contrast on the cards of the set.
- The tiles draw their ink on a transparent `Material` above the painted background.
- `reset` removes the stored values (the keys in `appearanceKeys`).
