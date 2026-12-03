# Appearance (features/settings)

- "Customization" holds the palette, mode, fonts, text size, class colors, textures and the
  animation level (`motionSettingsProvider`) of this device. Everything applies at once and is
  stored locally in `shared_preferences`; the defaults apply when nothing is stored, a stored value
  is unknown or there is no storage. Dark is the default mode.
- The live preview is built in its own `Theme` so it follows the settings before the app theme
  around it rebuilds. The sample class comes from the game system (`GameSystemUi.sampleAccent`,
  D&D 5e: a wizard); with class colors off, or without a sample, it uses the palette accent. The
  class color is adjusted to reach a 3:1 contrast on the cards of the set.
- The tiles draw their ink on a transparent `Material` above the painted background.
- `reset` removes the stored values (the keys in `appearanceKeys`).
