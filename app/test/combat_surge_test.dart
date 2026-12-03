import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/resources_section.dart' show canRestoreResource;
import 'package:opentrpg_dnd5e/characters/ui/combat/wild_magic_surge.dart' show isWildMagicSurgeKey;

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';

import 'combat_fixtures.dart';
import 'combat_spell_fixtures.dart';

void main() {
  group('spells in combat', () {
    group('wild magic surge', () {
      const surge = RollTable(
        key: 'pack-caos-wild-magic-surge',
        name: 'Oleada de ejemplo',
        dice: 'd100',
        classIndex: 'sorcerer',
        subclassIndex: 'pack-caos',
        entries: [
          RollTableEntry(from: 1, to: 50, text: 'Efecto ficticio bajo.'),
          RollTableEntry(from: 51, to: 100, text: 'Efecto ficticio alto.'),
        ],
      );

      FakeCharactersRepository sorcerer({String subclass = 'pack-caos', int tidesUsed = 1}) {
        final json = makeCharacterJson(
          status: 'Active',
          classes: [
            {
              'classIndex': 'sorcerer',
              'className': 'Sorcerer',
              'subclassIndex': subclass,
              'level': 3,
            },
          ],
          spells: [
            {'spellIndex': 'fire-bolt', 'classIndex': 'sorcerer'},
            {'spellIndex': 'burning-hands', 'classIndex': 'sorcerer'},
          ],
          combat: makeCombatJson(
            spellSlots: [
              {'level': 1, 'max': 4, 'used': 0},
            ],
            resources: [
              {
                'id': 'tides',
                'key': 'pack-caos-tides-of-chaos',
                'name': 'Mareas de ejemplo',
                'max': 1,
                'used': tidesUsed,
                'recharge': 'LongRest',
                'isAuto': true,
              },
            ],
          ),
        );
        (json['sheet'] as Map<String, dynamic>)['spellcasting'] = [
          {'classIndex': 'sorcerer', 'ability': 'cha', 'saveDc': 13, 'attackBonus': 5},
        ];
        return FakeCharactersRepository(characters: [json]);
      }

      FakeCatalogRepository surgeCatalog() => FakeCatalogRepository(
        spellDetails: {
          for (final s in [fireBoltCombat, burningHandsCombat]) s.index: s,
        },
        rollTableList: const [surge],
      );

      testWidgets('spending a slot offers to roll 1d20 and a 1 opens the table', (tester) async {
        final repo = sorcerer();
        await pumpCombat(tester, characters: repo, catalog: surgeCatalog(), face: 1);
        expect(find.byKey(const Key('wild-magic-surge-prompt')), findsNothing);

        await tapCombat(tester, 'spell-spend-burning-hands');
        expect(repo.slotSpends, [(level: 1, amount: 1)]);
        expect(find.text('Oleada de magia salvaje: tira 1d20'), findsOneWidget);

        await tapCombat(tester, 'wild-magic-surge-d20');
        expect(find.text('Oleada de magia salvaje'), findsOneWidget);
        expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '1');
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('roll-table-sheet')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('roll-table-sheet')),
            matching: find.text('Oleada de ejemplo'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('a d20 other than 1 does not open the table; "Tirar oleada" does', (
        tester,
      ) async {
        await pumpCombat(tester, characters: sorcerer(), catalog: surgeCatalog(), face: 14);
        await tapCombat(tester, 'spell-spend-burning-hands');

        await tapCombat(tester, 'wild-magic-surge-d20');
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('roll-table-sheet')), findsNothing);

        await tapCombat(tester, 'wild-magic-surge-table');
        expect(find.byKey(const Key('roll-table-sheet')), findsOneWidget);
      });

      testWidgets('the player recovers Tides of Chaos along with the notice', (tester) async {
        final repo = sorcerer();
        await pumpCombat(tester, characters: repo, catalog: surgeCatalog());
        await tapCombat(tester, 'spell-spend-burning-hands');

        await tapCombat(tester, 'wild-magic-surge-tides');
        expect(repo.resourceRestores, [(id: 'tides', amount: 1)]);
        expect(
          tester.widget<TextButton>(find.byKey(const Key('wild-magic-surge-tides'))).onPressed,
          isNull,
        );

        await tapCombat(tester, 'wild-magic-surge-dismiss');
        expect(find.byKey(const Key('wild-magic-surge-prompt')), findsNothing);
      });

      testWidgets('without the surge table the notice does not appear', (tester) async {
        final repo = sorcerer(subclass: 'otra-subclase');
        await pumpCombat(tester, characters: repo, catalog: surgeCatalog());
        await tapCombat(tester, 'spell-spend-burning-hands');
        expect(repo.slotSpends, [(level: 1, amount: 1)]);
        expect(find.byKey(const Key('wild-magic-surge-prompt')), findsNothing);
      });

      test('keys of the surge and of Tides of Chaos', () {
        expect(isWildMagicSurgeKey('wild-magic-surge'), isTrue);
        expect(isWildMagicSurgeKey('pack-wild-magic-surge'), isTrue);
        expect(isWildMagicSurgeKey('pack-surge'), isFalse);
        CharacterResource auto(String key) => CharacterResource(
          id: 'x',
          key: key,
          name: 'X',
          max: 1,
          used: 1,
          recharge: Recharge.longRest,
          isAuto: true,
        );
        expect(canRestoreResource(auto('pack-tides-of-chaos'), isDm: false), isTrue);
        expect(canRestoreResource(auto('ki'), isDm: false), isFalse);
      });
    });
  });
}
