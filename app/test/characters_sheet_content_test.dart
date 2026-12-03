import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('detailed sheet', () {
    testWidgets('skills show value and proficiency', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-skills');

      expect(find.text('Athletics'), findsOneWidget);
      expect(find.text('Stealth'), findsOneWidget);
      expect(find.text('Proficient'), findsOneWidget);
      expect(find.text('Fue · Proficient'), findsNothing);
    });

    testWidgets('traits show class traits up to the current level and racial ones', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-traits');

      expect(find.text('Second Wind'), findsOneWidget);
      expect(find.text('Second Wind'), findsOneWidget);
      expect(find.text('Extra Attack'), findsNothing);
      expect(find.text('Versatile'), findsOneWidget);
      await tester.tap(find.text('Second Wind'));
      await tester.pumpAndSettle();
      expect(find.text('Heal.'), findsOneWidget);
    });

    testWidgets('spells group by level, mark prepared ones and show slots', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            classes: [
              {'classIndex': 'wizard', 'className': 'Wizard', 'level': 1},
            ],
            spells: [
              {
                'spellIndex': 'magic-missile',
                'classIndex': 'wizard',
                'isPrepared': true,
                'alwaysPrepared': false,
              },
              {
                'spellIndex': 'fire-bolt',
                'classIndex': 'wizard',
                'isPrepared': false,
                'alwaysPrepared': false,
              },
            ],
            spellSlots: [
              {'level': 1, 'max': 2, 'used': 1},
            ],
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-spells');

      expect(find.text('CANTRIP'), findsOneWidget);
      expect(find.text('LEVEL 1'), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.text('Used 1 / 2'), findsOneWidget);
      expect(find.text('Magic Missile'), findsOneWidget);
      expect(find.text('Prepared'), findsOneWidget);
    });
  });

  group('detailed sheet', () {
    testWidgets('inventory, notes and background', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [makeCharacterJson(notes: 'Debe dinero al herrero')],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-inventory');
      expect(find.byKey(const Key('inventory-money')), findsOneWidget);
      expect(find.byKey(const Key('inventory-add')), findsOneWidget);

      await openDetailTab(tester, 'tab-notes');
      expect(find.text('Debe dinero al herrero'), findsOneWidget);
      expect(find.text('No backstory.'), findsOneWidget);
    });
  });
}
