import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Level-up wizard', () {
    testWidgets('the subclass choice adds its own and demands the exact number', (tester) async {
      await pumpLevelUp(tester, plan: archetypeLevelUpPlan());
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '6');
      await levelUpNext(tester);

      expect(find.byKey(const Key('levelup-dot-choice-maneuvers')), findsNothing);
      await levelUpNext(tester);
      expect(levelUpError('Choose 1 option'), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-option-subclass-champion');
      expect(find.byKey(const Key('levelup-dot-choice-maneuvers')), findsNothing);

      await levelUpTapKey(tester, 'levelup-option-subclass-tactician');
      expect(find.byKey(const Key('levelup-dot-choice-maneuvers')), findsOneWidget);
      expect(find.text('1 of 1'), findsOneWidget);

      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-choice-maneuvers')), findsOneWidget);
      await levelUpTapKey(tester, 'levelup-option-maneuvers-feint');
      await levelUpTapKey(tester, 'levelup-option-maneuvers-parry');
      expect(find.text('2 of 3'), findsOneWidget);
      await levelUpNext(tester);
      expect(levelUpError('Choose 3 options'), findsOneWidget);
      expect(find.byKey(const Key('levelup-choice-maneuvers')), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-option-maneuvers-rally');
      expect(find.text('3 of 3'), findsOneWidget);
      await levelUpTapKey(tester, 'levelup-option-maneuvers-sweep');
      expect(find.text('3 of 3'), findsOneWidget);

      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-review')), findsOneWidget);
      expect(find.text('Feint, Parry, Rally'), findsOneWidget);
      final confirm = tester.widget<ButtonStyleButton>(find.byKey(const Key('levelup-confirm')));
      expect(confirm.onPressed, isNotNull);
    });

    testWidgets('the summary lists the new features of the chosen subclass and warns to prepare', (
      tester,
    ) async {
      final plan = archetypeLevelUpPlan()
        ..['newFeatures'] = [
          {
            'name': 'Martial Archetype',
            'description': <String>['Archetype description.'],
            'subclassIndex': null,
          },
          {
            'name': 'Keen Edge',
            'description': <String>['Keen Edge description.'],
            'subclassIndex': 'champion',
          },
          {
            'name': 'Drill Master',
            'description': <String>['Drill Master description.'],
            'subclassIndex': 'tactician',
          },
        ]
        ..['spellcasting'] = {
          'classIndex': 'fighter',
          'ability': 'int',
          'isPactCaster': false,
          'cantripsKnown': null,
          'spellsKnown': null,
          'maxSpellLevel': 1,
          'currentCantrips': 0,
          'currentSpells': 0,
          'spellSlots': [2, 0, 0, 0, 0, 0, 0, 0, 0],
          'preparesSpells': true,
        };
      await pumpLevelUp(tester, plan: plan);
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '6');
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-option-subclass-champion');
      await levelUpNext(tester);

      expect(find.byKey(const Key('levelup-review')), findsOneWidget);
      final section = find.byKey(const Key('levelup-new-features'));
      await tester.ensureVisible(section);
      await tester.pumpAndSettle();
      expect(find.text('New features'), findsOneWidget);
      expect(find.byKey(const Key('levelup-new-feature-Martial Archetype')), findsOneWidget);
      expect(find.byKey(const Key('levelup-new-feature-Keen Edge')), findsOneWidget);
      expect(find.byKey(const Key('levelup-new-feature-Drill Master')), findsNothing);
      final note = find.byKey(const Key('levelup-prepare-note'));
      await tester.ensureVisible(note);
      await tester.pumpAndSettle();
      expect(note, findsOneWidget);
    });

    testWidgets('a choice without eligible options shows the server warning', (tester) async {
      const warning = 'Ninguna opción cumple los requisitos ahora mismo.';
      final plan = levelUpPlanJson(
        choices: [
          levelUpChoiceJson('expertise', 'Expertise', 'Expertise', choose: 2, required: 0)
            ..['warning'] = warning,
        ],
      );
      await pumpLevelUp(tester, plan: plan);
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '6');
      await levelUpNext(tester);

      expect(find.byKey(const Key('levelup-choice-expertise')), findsOneWidget);
      expect(find.byKey(const Key('levelup-choice-warning')), findsOneWidget);
      expect(find.text(warning), findsOneWidget);
      await levelUpNext(tester);
      expect(find.byKey(const Key('levelup-review')), findsOneWidget);
      expect(find.text('Nothing (optional)'), findsOneWidget);
    });

    testWidgets('an optional replacement says so instead of a zero count', (tester) async {
      final plan = levelUpPlanJson(
        choices: [
          levelUpChoiceJson(
            'gadgets',
            'One more gadget',
            'Option',
            choose: 0,
            replace: {'policy': 'everyLevel', 'levels': <int>[], 'rest': null, 'count': 1},
            known: [
              {'index': 'spring-trap', 'name': 'Spring trap'},
            ],
          ),
        ],
      );
      await pumpLevelUp(tester, plan: plan);
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '6');
      await levelUpNext(tester);

      expect(find.text('Optional: replace one'), findsOneWidget);
      expect(find.text('0 of 0'), findsNothing);
      await levelUpNext(tester);
      expect(find.text('No replacement (optional)'), findsOneWidget);
      expect(find.text('Nothing (optional)'), findsNothing);
    });

    testWidgets('the improvement with alsoFrom groups feats and class options', (tester) async {
      final plan = levelUpPlanJson(
        targetLevel: 4,
        classLevel: 4,
        choices: [
          levelUpChoiceJson(
            'asi',
            'Mejora o señal',
            'AsiOrFeat',
            options: [
              levelUpOptionJson('sturdy', 'Sturdy')..['setId'] = 'feats',
              levelUpOptionJson('ejemplo-senal-faro', 'Señal de faro')
                ..['setId'] = 'ejemplo-senales',
            ],
          )..['alsoFrom'] = ['ejemplo-senales'],
        ],
      );
      final (:characters, router: _) = await pumpLevelUp(
        tester,
        plan: plan,
        character: levelUpCharacterJson(pendingLevelUpTo: 4),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '5');
      await levelUpNext(tester);
      expect(find.text('Feat or option'), findsOneWidget);
      await levelUpTapKey(tester, 'levelup-tab-feat');

      expect(find.byKey(const Key('levelup-group-feats')), findsOneWidget);
      expect(find.text('Class options'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('levelup-option-asi-ejemplo-senal-faro'))).dy,
        greaterThan(tester.getTopLeft(find.byKey(const Key('levelup-group-ejemplo-senales'))).dy),
      );
      await levelUpTapKey(tester, 'levelup-option-asi-ejemplo-senal-faro');
      await levelUpNext(tester);
      await levelUpTapKey(tester, 'levelup-confirm');
      expect(characters.levelUpBodies.single['choices'], [
        {
          'key': 'asi',
          'selected': {'feat': 'ejemplo-senal-faro'},
        },
      ]);
    });
  });
}
