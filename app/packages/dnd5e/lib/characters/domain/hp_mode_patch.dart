import '../models.dart';

SheetPatch hpModePatch(CharacterDetail character, HpMode mode) => SheetPatch(
  hpMode: mode,
  overrides: [
    for (final o in character.overrides)
      if (o.field != 'hitPointsMax') o,
    if (mode == HpMode.roll)
      CharacterOverride(field: 'hitPointsMax', value: character.sheet.hitPointsMax),
  ],
);
