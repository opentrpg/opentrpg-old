import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('detailed sheet', () {
    testWidgets('spells show the race section with its DC, attack and uses', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            spells: [
              {
                'spellIndex': 'glimmer',
                'classIndex': 'race',
                'isPrepared': true,
                'alwaysPrepared': true,
                'spellName': 'Glimmer',
                'spellLevel': 0,
              },
              {
                'spellIndex': 'veil-of-dusk',
                'classIndex': 'race',
                'isPrepared': true,
                'alwaysPrepared': true,
                'spellName': 'Veil of Dusk',
                'spellLevel': 1,
              },
            ],
            spellcasting: [
              {'classIndex': 'race', 'ability': 'cha', 'saveDc': 11, 'attackBonus': 3},
            ],
            breakdowns: {
              'spellSaveDc.race': {
                'total': 11,
                'parts': [
                  {'source': 'base', 'label': 'Base', 'value': 8},
                  {'source': 'proficiency', 'label': 'Competencia', 'value': 2},
                  {'source': 'ability', 'label': 'Carisma', 'value': 1},
                ],
              },
            },
            resources: [
              {
                'id': 'r1',
                'key': 'race.veil-of-dusk',
                'name': 'Veil of Dusk',
                'max': 1,
                'used': 0,
                'recharge': 'LongRest',
                'isAuto': true,
              },
            ],
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-spells');

      final section = find.byKey(const Key('spells-race'));
      expect(section, findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('Raza')), findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('Raza: ')), findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('11')), findsOneWidget);
      expect(find.descendant(of: section, matching: find.text('+3')), findsOneWidget);
      expect(find.byKey(const Key('spell-race-glimmer')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('spell-race-veil-of-dusk')),
          matching: find.text('Level 1 · 1 de 1 uso por descanso largo'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('spell-glimmer')), findsNothing);
      expect(find.text('Siempre preparado'), findsNWidgets(2));

      await tapAndSettle(tester, find.descendant(of: section, matching: find.text('11')));
      expect(find.text('Carisma'), findsOneWidget);
    });

    testWidgets('spells show the maximum known spells of a casting class by subclass', (
      tester,
    ) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            spellcasting: [
              {
                'classIndex': 'fighter',
                'ability': 'int',
                'saveDc': 12,
                'attackBonus': 4,
                'spellsKnownMax': 3,
                'cantripsKnownMax': 2,
              },
            ],
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-spells');

      expect(find.text('Guerrero: '), findsOneWidget);
      expect(find.text(' · Conocidos máx. 3'), findsOneWidget);
      expect(find.text(' · Trucos máx. 2'), findsOneWidget);
    });

    testWidgets('without racial spells there is no race section', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            spells: [
              {
                'spellIndex': 'fire-bolt',
                'classIndex': 'wizard',
                'isPrepared': true,
                'alwaysPrepared': false,
              },
            ],
          ),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-spells');

      expect(find.byKey(const Key('spells-race')), findsNothing);
      expect(find.byKey(const Key('spell-fire-bolt')), findsOneWidget);
    });
  });
}
