import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/level_up/level_up_selection.dart';
import 'package:opentrpg_dnd5e/characters/data/level_up/level_up_state.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/level_up/level_up_step_info.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

void main() {
  tearDown(() => debugGlossaryLanguageOverride = null);

  test('a choice step is named like its title, through the glossary', () {
    debugGlossaryLanguageOverride = 'es';
    final plan = LevelUpPlan.fromJson({
      'classIndex': 'wizard',
      'choices': [
        {'key': 'subclass', 'name': 'Arcane Tradition', 'kind': 'Subclass', 'choose': 1},
      ],
    });
    final state = LevelUpState(plan: plan, loading: false);
    final l = lookupDnd5eLocalizations(const Locale('en'));
    expect(levelUpStepTitle(l, state, const LevelUpStep.choice('subclass')), 'Tradición arcana');
  });
}
