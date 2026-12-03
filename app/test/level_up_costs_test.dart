import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Phase 25: option cost and same-level expertise', () {
    test('LevelUpOption and CharacterResource read cost, requirement and options', () {
      final option = LevelUpOption.fromJson(
        levelUpOptionJson(
          'golpe-sereno',
          'Golpe sereno',
          cost: {'resource': 'ki', 'resourceName': 'Ki', 'amount': 2},
          requires: {'choiceKey': 'habilidad', 'index': 'arcana'},
        ),
      );
      expect(option.cost?.label, '2 Ki');
      expect(option.requires, (choiceKey: 'habilidad', index: 'arcana'));
      expect(LevelUpOption.fromJson(levelUpOptionJson('x', 'X')).cost, isNull);

      final resource = CharacterResource.fromJson({
        'id': 'r1',
        'key': 'ki',
        'name': 'Ki',
        'max': 2,
        'used': 0,
        'recharge': 'ShortRest',
        'options': [
          {
            'index': 'golpe-sereno',
            'name': 'Golpe sereno',
            'resource': 'ki',
            'resourceName': 'Ki',
            'amount': 2,
          },
        ],
      });
      expect(resource.options.single.label, '2 Ki');
    });

    testWidgets('the option card shows its cost', (tester) async {
      await pumpLevelUp(
        tester,
        plan: levelUpPlanJson(
          choices: [
            levelUpChoiceJson(
              'tecnica',
              'Técnica',
              'OptionSet',
              options: [
                levelUpOptionJson(
                  'golpe-sereno',
                  'Golpe sereno',
                  cost: {'resource': 'ki', 'resourceName': 'Ki', 'amount': 2},
                ),
                levelUpOptionJson('respiro', 'Respiro'),
              ],
            ),
          ],
        ),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '6');
      await levelUpNext(tester);

      expect(find.byKey(const Key('levelup-cost-golpe-sereno')), findsOneWidget);
      expect(find.text('Cost: 2 Ki'), findsOneWidget);
      expect(find.byKey(const Key('levelup-cost-respiro')), findsNothing);
    });

    testWidgets('a tools choice carries the note and the detail of each one', (tester) async {
      const note = 'Eliges competencia con 1 de estas herramientas.';
      await pumpLevelUp(
        tester,
        plan: levelUpPlanJson(
          choices: [
            levelUpChoiceJson(
              'tool',
              'Herramienta',
              'Tool',
              options: [
                levelUpOptionJson('smiths-tools', "Smith's Tools")..['itemId'] = 'smiths-tools',
                levelUpOptionJson('brewers-supplies', "Brewer's Supplies")
                  ..['itemId'] = 'brewers-supplies',
              ],
            )..['note'] = note,
          ],
        ),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '6');
      await levelUpNext(tester);

      expect(find.text(note), findsOneWidget, reason: 'the note goes once in the header');
      expect(find.text("Smith's Tools"), findsOneWidget);
      expect(find.textContaining("Smith's Tools description."), findsOneWidget);
      expect(find.byKey(const Key('detail-item-smiths-tools')), findsOneWidget);
      expect(find.byKey(const Key('detail-item-brewers-supplies')), findsOneWidget);
    });
  });
}
