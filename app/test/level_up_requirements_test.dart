import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Phase 38: requirements, trigger and Available now', () {
    Map<String, dynamic> req(String label, String state, [String? reason]) => {
      'label': label,
      'state': state,
      'reason': reason,
    };

    List<Map<String, dynamic>> maneuvers() => [
      levelUpOptionJson('ejemplo-libre', 'Paso libre')
        ..['trigger'] = 'Cuando una criatura que ves te impacta',
      levelUpOptionJson(
        'ejemplo-nivel',
        'Golpe de nivel',
        eligible: false,
        reason: 'Requiere nivel 5.',
      )..['requirements'] = [req('Nivel 5 de Guerrero', 'unmet', 'Tienes 3')],
      levelUpOptionJson('ejemplo-fuerza', 'Golpe de fuerza')
        ..['requirements'] = [req('Fuerza 13', 'met')],
      levelUpOptionJson('ejemplo-alterna', 'Golpe alterno')
        ..['requirements'] = [req('Inteligencia 16 o Sabiduría 16', 'met')],
      levelUpOptionJson('ejemplo-narrativa', 'Golpe del mar')
        ..['requirements'] = [req('Haber cruzado el mar de ejemplo.', 'judged')],
      levelUpOptionJson('ejemplo-desconocida', 'Golpe sin datos')
        ..['requirements'] = [req('Fuerza 15', 'unknown')],
      for (var i = 0; i < 3; i++) levelUpOptionJson('ejemplo-relleno-$i', 'Relleno $i'),
    ];

    Future<void> openManeuvers(WidgetTester tester) async {
      await pumpLevelUp(
        tester,
        plan: levelUpPlanJson(
          choices: [levelUpChoiceJson('maniobra', 'Maniobra', 'OptionSet', options: maneuvers())],
        ),
        character: levelUpCharacterJson(),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '5');
      await levelUpNext(tester);
    }

    testWidgets('the options show their requirements in the four states and the trigger', (
      tester,
    ) async {
      await openManeuvers(tester);

      expect(find.text('Missing: Nivel 5 de Guerrero (tienes 3)'), findsOneWidget);
      expect(find.text('Fuerza 13'), findsOneWidget);
      expect(find.text('Haber cruzado el mar de ejemplo. · The DM decides'), findsOneWidget);
      expect(find.text('Fuerza 15 · No data'), findsOneWidget);
      expect(find.byKey(const Key('levelup-trigger-ejemplo-libre')), findsOneWidget);
      expect(find.byKey(const Key('levelup-reason-ejemplo-nivel')), findsNothing);

      await levelUpTapKey(tester, 'levelup-option-maniobra-ejemplo-nivel');
      expect(find.text('0 of 1'), findsOneWidget);
      await levelUpTapKey(tester, 'levelup-option-maniobra-ejemplo-narrativa');
      expect(find.text('1 of 1'), findsOneWidget);
    });

    testWidgets('"Available now" removes what is not met, next to the search', (tester) async {
      await openManeuvers(tester);
      expect(find.byKey(const Key('levelup-search-maniobra')), findsOneWidget);
      expect(find.byKey(const Key('levelup-option-maniobra-ejemplo-nivel')), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-available-maniobra');
      expect(find.byKey(const Key('levelup-option-maniobra-ejemplo-nivel')), findsNothing);
      expect(find.byKey(const Key('levelup-option-maniobra-ejemplo-narrativa')), findsOneWidget);
      expect(find.byKey(const Key('levelup-option-maniobra-ejemplo-desconocida')), findsOneWidget);

      await levelUpTapKey(tester, 'levelup-available-maniobra');
      expect(find.byKey(const Key('levelup-option-maniobra-ejemplo-nivel')), findsOneWidget);
    });

    testWidgets('Features lists the features of the sheet with their state and the filter', (
      tester,
    ) async {
      final characters = FakeCharactersRepository(
        characters: [
          levelUpCharacterJson(pendingLevelUpTo: null)
            ..['features'] = [
              {
                'index': 'second-wind',
                'name': 'Second Wind',
                'classIndex': 'fighter',
                'className': 'Guerrero',
                'level': 1,
                'requirements': [req('Nivel 1 de Guerrero', 'met')],
                'uses': {'current': 1, 'max': 1, 'recharge': 'ShortRest'},
              },
              {
                'index': 'ejemplo-reflejo',
                'name': 'Reflejo de ejemplo',
                'classIndex': 'fighter',
                'className': 'Guerrero',
                'subclassIndex': 'ejemplo-senda',
                'subclassName': 'Senda de ejemplo',
                'level': 3,
                'trigger': 'Cuando una criatura que ves te impacta',
                'requirements': [req('Nivel 3 de Guerrero', 'met')],
              },
              {
                'index': 'ejemplo-maestria',
                'name': 'Maestría de ejemplo',
                'classIndex': 'fighter',
                'className': 'Guerrero',
                'level': 7,
                'requirements': [req('Nivel 7 de Guerrero', 'unmet', 'Tienes 3')],
              },
            ]
            ..['feats'] = [
              {
                'index': 'ejemplo-dote',
                'name': 'Dote de ejemplo',
                'description': ['Texto de ejemplo.'],
                'level': 4,
                'classIndex': 'fighter',
                'requirements': [req('Haber visto el mar.', 'judged')],
              },
            ],
        ],
      );
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        fakes: AppFakes(characters: characters),
      );
      await openDetailTab(tester, 'tab-traits');

      expect(find.byKey(const Key('sheet-features')), findsOneWidget);
      expect(find.text('Missing: Nivel 7 de Guerrero (tienes 3)'), findsOneWidget);
      expect(find.byKey(const Key('feature-ejemplo-reflejo-trigger')), findsOneWidget);
      expect(find.text('Uses: 1 of 1 · Short rest'), findsOneWidget);
      expect(find.text('1 not available yet'), findsOneWidget);

      await levelUpTapKey(tester, 'features-available-now');
      expect(find.byKey(const Key('sheet-feature-ejemplo-maestria')), findsNothing);
      expect(find.byKey(const Key('sheet-feature-second-wind')), findsOneWidget);

      final feat = find.byKey(const Key('sheet-feat-ejemplo-dote'));
      await tester.scrollUntilVisible(
        feat,
        200,
        scrollable: find.descendant(
          of: find.byKey(const Key('sheet-tab-list')),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('Haber visto el mar. · The DM decides'), findsOneWidget);
    });
  });
}
