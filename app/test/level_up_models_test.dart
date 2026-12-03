import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Models', () {
    test('LevelUpPlan reads classes, features, choices and effects', () {
      final plan = LevelUpPlan.fromJson(improvementLevelUpPlan());
      expect(plan.targetLevel, 4);
      expect(plan.hitDie, 10);
      expect(plan.classes.last.allowed, isFalse);
      final choice = plan.choices.single;
      expect(choice.kind, LevelChoiceKind.asiOrFeat);
      expect(choice.option('grappler')!.reason, 'Requiere Fuerza 13.');
      final sturdy = choice.option('sturdy')!;
      expect(sturdy.abilityIncrease!.needsPick, isTrue);
      expect(sturdy.effectsPreview.single.text, 'PG máx 28 → 32');
      expect(plan.newFeatures, isEmpty);
      expect(choice.warning, isNull);
    });

    test('LevelUpPlan reads newFeatures, warning and preparesSpells', () {
      final plan = LevelUpPlan.fromJson(
        levelUpPlanJson(
            choices: [
              levelUpChoiceJson('expertise', 'Expertise', 'Expertise', choose: 2, required: 0)
                ..['warning'] = 'Aviso.',
            ],
          )
          ..['newFeatures'] = [
            {
              'name': 'Base',
              'description': <String>['x'],
              'subclassIndex': null,
            },
            {'name': 'Sub', 'description': <String>[], 'subclassIndex': 'champion'},
          ]
          ..['spellcasting'] = {'classIndex': 'fighter', 'preparesSpells': true},
      );
      expect(plan.choices.single.warning, 'Aviso.');
      expect(plan.newFeaturesFor(null).map((f) => f.name), ['Base']);
      expect(plan.newFeaturesFor('champion').map((f) => f.name), ['Base', 'Sub']);
      expect(plan.spellcasting!.preparesSpells, isTrue);
    });

    test('CharacterDetail reads choices[] with selection, improvement and feat', () {
      final detail = CharacterDetail.fromJson(
        levelUpCharacterJson(
          choices: [
            {
              'level': 1,
              'classIndex': 'fighter',
              'key': 'fighting-style',
              'name': 'Fighting Style',
              'kind': 'OptionSet',
              'selected': [
                {'index': 'defense', 'name': 'Defense'},
              ],
              'replaced': <Object>[],
            },
            {
              'level': 4,
              'classIndex': 'fighter',
              'key': 'asi',
              'name': 'Ability Score Improvement',
              'kind': 'AsiOrFeat',
              'selected': <Object>[],
              'replaced': <Object>[],
              'asi': {'str': 1, 'dex': 1},
            },
          ],
        ),
      );
      expect(detail.choices, hasLength(2));
      expect(detail.choices.first.selected.single.name, 'Defense');
      expect(detail.choices.last.asi, {'str': 1, 'dex': 1});
    });
  });
}
