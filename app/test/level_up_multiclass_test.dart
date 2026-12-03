import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Phase 19: multiclass skill and replacements', () {
    Map<String, dynamic> multiclassPlan() => levelUpPlanJson(
      choices: [
        levelUpChoiceJson(
          'multiclass-skill',
          'Habilidad de multiclase',
          'Skill',
          options: [
            levelUpOptionJson('stealth', 'Sigilo'),
            levelUpOptionJson('acrobatics', 'Acrobacias'),
            levelUpOptionJson('perception', 'Percepción', eligible: false, reason: 'Ya la tienes.'),
          ],
        )..['note'] = 'Al entrar en Pícaro como multiclase ganas una habilidad de su lista.',
      ],
    );

    testWidgets('the multiclass-skill choice appears alone with cards and is sent', (tester) async {
      final (:characters, router: _) = await pumpLevelUp(tester, plan: multiclassPlan());
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '6');
      await levelUpNext(tester);

      expect(find.byKey(const Key('levelup-choice-multiclass-skill')), findsOneWidget);
      expect(find.text('Habilidad de multiclase'), findsWidgets);
      expect(
        find.text('Al entrar en Pícaro como multiclase ganas una habilidad de su lista.'),
        findsOneWidget,
      );
      await levelUpTapKey(tester, 'levelup-option-multiclass-skill-perception');
      expect(find.text('0 of 1'), findsOneWidget);
      expect(find.text('Ya la tienes.'), findsOneWidget);

      await levelUpNext(tester);
      expect(levelUpError('Choose 1 option'), findsOneWidget);
      await levelUpTapKey(tester, 'levelup-option-multiclass-skill-stealth');
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-confirm');
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(characters.levelUpBodies.single['choices'], [
        {
          'key': 'multiclass-skill',
          'selected': ['stealth'],
        },
      ]);
    });

    testWidgets('an invalid feat replacement offers only feats and is answered with the feat', (
      tester,
    ) async {
      final plan = levelUpPlanJson(
        choices: [
          levelUpChoiceJson(
            'replace.grappler',
            'Sustituir «Grappler»',
            'AsiOrFeat',
            replace: replaceEveryLevelJson,
            options: [
              levelUpOptionJson(
                'sturdy',
                'Sturdy',
                abilityIncrease: {
                  'amount': 1,
                  'from': ['str', 'con'],
                },
              ),
            ],
            known: [
              {'index': 'grappler', 'name': 'Grappler'},
            ],
          )..['note'] = 'Ya no cumples sus requisitos: Requiere Fuerza 13. Elige otra opción.',
        ],
      );
      final (:characters, router: _) = await pumpLevelUp(tester, plan: plan);
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '6');
      await levelUpNext(tester);

      expect(find.byKey(const Key('levelup-choice-replace.grappler')), findsOneWidget);
      expect(find.byKey(const Key('levelup-tab-asi')), findsNothing);
      expect(find.byKey(const Key('levelup-asi-total')), findsNothing);
      expect(find.byKey(const Key('levelup-replace-replace.grappler-grappler')), findsNothing);

      await levelUpNext(tester);
      expect(levelUpError('Choose a feat'), findsOneWidget);
      await levelUpTapKey(tester, 'levelup-option-replace.grappler-sturdy');
      await levelUpTapKey(tester, 'levelup-feat-ability-con');
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-confirm');
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(characters.levelUpBodies.single['choices'], [
        {
          'key': 'replace.grappler',
          'selected': {'feat': 'sturdy', 'ability': 'con'},
        },
      ]);
    });

    testWidgets('an option replacement does not offer "Replace a known one"', (tester) async {
      final plan = levelUpPlanJson(
        choices: [
          levelUpChoiceJson(
            'replace.dueling',
            'Sustituir «Dueling»',
            'OptionSet',
            replace: replaceEveryLevelJson,
            options: [levelUpOptionJson('defense', 'Defense')],
            known: [
              {'index': 'dueling', 'name': 'Dueling'},
            ],
          ),
        ],
      );
      final (:characters, router: _) = await pumpLevelUp(tester, plan: plan);
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '6');
      await levelUpNext(tester);

      expect(find.text('Replace a known one'), findsNothing);
      await levelUpTapKey(tester, 'levelup-option-replace.dueling-defense');
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-confirm');
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(characters.levelUpBodies.single['choices'], [
        {
          'key': 'replace.dueling',
          'selected': ['defense'],
        },
      ]);
    });
  });
}
