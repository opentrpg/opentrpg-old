import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/origin_choice_support.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

void main() {
  final es = lookupDnd5eLocalizations(const Locale('es'));
  tearDown(() => debugGlossaryLanguageOverride = null);

  OriginChoice choice(OriginChoiceKind kind, LevelUpOption option) =>
      OriginChoice(key: 'background.example', name: 'Example', kind: kind, options: [option]);

  test('skill and tool options of an origin choice show the Spanish term', () {
    debugGlossaryLanguageOverride = 'es';
    const skill = LevelUpOption(index: 'athletics', name: 'Athletics');
    const tool = LevelUpOption(index: 'dice-set', name: 'Dice Set');
    expect(
      originOptionForDisplay(es, choice(OriginChoiceKind.skill, skill), skill).name,
      'Atletismo',
    );
    expect(
      originOptionForDisplay(es, choice(OriginChoiceKind.tool, tool), tool).name,
      'Juego de dados',
    );
    const other = LevelUpOption(index: 'example-thing', name: 'Example Thing');
    expect(
      originOptionForDisplay(es, choice(OriginChoiceKind.traitOption, other), other).name,
      'Example Thing',
    );
  });
}
