import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/spell_row_data.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

import 'combat_spell_fixtures.dart';

void main() {
  tearDown(() => debugGlossaryLanguageOverride = null);

  test('the spell row shows range and duration in the device language', () {
    debugGlossaryLanguageOverride = 'es';
    expect(spellRowMeasures(mageArmorCombat), ['Toque', '8 horas']);
  });
}
