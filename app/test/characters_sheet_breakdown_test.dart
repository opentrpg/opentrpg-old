import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('detailed sheet', () {
    testWidgets('tapping a value opens the breakdown with its parts and total', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            breakdowns: {
              'ability.str': makeBreakdownJson([('base', 'Base', 15), ('race', 'Humano', 1)]),
              'armorClass': makeBreakdownJson([
                ('base', 'Armadura de cuero', 11),
                ('ability', 'Destreza', 2),
                ('shield', 'Escudo', 2),
                ('override', 'Ajuste manual: bendición', 2),
              ]),
            },
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      expect(find.byKey(const Key('breakdown-sheet')), findsNothing);
      await tester.tap(find.byKey(const Key('stat-ability.str')));
      await tester.pumpAndSettle();

      final sheet = find.byKey(const Key('breakdown-sheet'));
      expect(sheet, findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('Strength')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('Base')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('15')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('Humano')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('+1')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '16');
      expect(find.byKey(const Key('stat-mark-ability.str')), findsNothing);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('breakdown-sheet')), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('stat-armorClass')));
      expect(find.byKey(const Key('breakdown-sheet')), findsOneWidget);
      expect(find.text('Ajuste manual: bendición'), findsOneWidget);
      expect(find.text('Armadura de cuero'), findsOneWidget);
      expect(find.text('Escudo'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '17');
      expect(find.byKey(const Key('stat-mark-armorClass')), findsOneWidget);
    });

    testWidgets('a value affected by an item shows the golden dot', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            itemEffects: [
              {'itemName': 'Guantes ágiles', 'kind': 'AbilityBonus', 'target': 'dex', 'value': 3},
            ],
            breakdowns: {
              'ability.dex': makeBreakdownJson([
                ('base', 'Base', 14),
                ('item', 'Guantes ágiles', 3),
              ]),
              'ability.str': makeBreakdownJson([('base', 'Base', 16)]),
            },
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      expect(find.byKey(const Key('stat-mark-ability.dex')), findsOneWidget);
      expect(find.byKey(const Key('stat-mark-ability.str')), findsNothing);
      expect(find.text('Guantes ágiles: +3 Dexterity'), findsOneWidget);

      await tester.tap(find.byKey(const Key('stat-ability.dex')));
      await tester.pumpAndSettle();
      expect(find.text('Guantes ágiles'), findsOneWidget);
      expect(find.text('+3'), findsWidgets);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '15');
    });

    testWidgets('saves, skills and speed also have a breakdown', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            breakdowns: {
              'save.str': makeBreakdownJson([
                ('ability', 'Fuerza', 3),
                ('proficiency', 'Competencia', 2),
              ]),
              'speed': makeBreakdownJson([('base', 'Humano', 30)]),
              'skill.stealth': makeBreakdownJson([
                ('ability', 'Destreza', 2),
                ('item', 'Botas élficas', 2),
              ]),
            },
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await tapAndSettle(tester, find.byKey(const Key('stat-save.str')));
      expect(find.text('Strength saving throw'), findsWidgets);
      expect(find.text('Competencia'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '+5');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tapAndSettle(tester, find.byKey(const Key('stat-speed')));
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '30 ft');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await openDetailTab(tester, 'tab-skills');
      expect(find.byKey(const Key('stat-mark-skill.stealth')), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('stat-skill.stealth')));
      expect(find.text('Botas élficas'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '+2');
    });

    testWidgets('subclass feature modifiers appear in the breakdown (phase 25)', (tester) async {
      final json = makeCharacterJson(
        breakdowns: {
          'speed': makeBreakdownJson([
            ('base', 'Humano', 30),
            ('feature', 'Pies ligeros (nivel 3)', 10),
          ]),
        },
      );
      (json['sheet'] as Map<String, dynamic>)['speed'] = 40;
      final repository = FakeCharactersRepository(characters: [json]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await tapAndSettle(tester, find.byKey(const Key('stat-speed')));
      expect(find.text('Pies ligeros (nivel 3)'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '40 ft');
    });
  });
}
