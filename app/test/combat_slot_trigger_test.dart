import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/resources_section.dart' show canRestoreResource;

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';

import 'combat_fixtures.dart';
import 'combat_spell_fixtures.dart';

void main() {
  group('slot-spent triggers in combat', () {
    const table = RollTable(
      key: 'sample-spark-surge-table',
      name: 'Sample Surge Table',
      dice: 'd100',
      classIndex: 'sorcerer',
      subclassIndex: 'sample-spark',
      entries: [
        RollTableEntry(from: 1, to: 50, text: 'Sample low effect.'),
        RollTableEntry(from: 51, to: 100, text: 'Sample high effect.'),
      ],
    );

    Map<String, dynamic> trigger({int minSlotLevel = 1}) => {
      'source': 'Sample Surge',
      'whenText': 'you spend a spell slot of level $minSlotLevel or higher',
      'event': 'slotSpent',
      'minSlotLevel': minSlotLevel,
      'effects': [
        {
          'kind': 'RollTable',
          'text': 'Roll on the table sample-spark-surge-table',
          'table': 'sample-spark-surge-table',
          'expr': '1d20',
          'min': 1,
          'max': 20,
          'compareOp': '<=',
          'compareValue': 1,
        },
        {
          'kind': 'RestoreResource',
          'text': 'Recover 1 use(s) of Sample Tides',
          'resource': 'sample-spark-tides',
          'amount': 1,
        },
      ],
    };

    FakeCharactersRepository sorcerer({List<Map<String, dynamic>>? triggers, int tidesUsed = 1}) {
      final json = makeCharacterJson(
        status: 'Active',
        classes: [
          {
            'classIndex': 'sorcerer',
            'className': 'Sorcerer',
            'subclassIndex': 'sample-spark',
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
              'key': 'sample-spark-tides',
              'name': 'Sample Tides',
              'max': 1,
              'used': tidesUsed,
              'recharge': 'LongRest',
              'isAuto': true,
              'playerRestore': true,
            },
          ],
        ),
      );
      final sheet = json['sheet'] as Map<String, dynamic>;
      sheet['spellcasting'] = [
        {'classIndex': 'sorcerer', 'ability': 'cha', 'saveDc': 13, 'attackBonus': 5},
      ];
      sheet['triggers'] = triggers ?? [trigger()];
      return FakeCharactersRepository(characters: [json]);
    }

    FakeCatalogRepository catalog() => FakeCatalogRepository(
      spellDetails: {
        for (final s in [fireBoltCombat, burningHandsCombat]) s.index: s,
      },
      rollTableList: const [table],
    );

    Future<void> closeDice(WidgetTester tester) =>
        tester.tapAt(const Offset(10, 10)).then((_) => tester.pumpAndSettle());

    testWidgets(
      'spending a slot shows the trigger and a roll within the threshold opens the table',
      (tester) async {
        final repo = sorcerer();
        await pumpCombat(tester, characters: repo, catalog: catalog(), face: 1);
        expect(find.byKey(const Key('slot-trigger-prompt')), findsNothing);

        await tapCombat(tester, 'spell-spend-burning-hands');
        expect(repo.slotSpends, [(level: 1, amount: 1)]);
        expect(find.text('Sample Surge'), findsOneWidget);
        expect(find.text('Roll 1d20'), findsOneWidget);

        await tapCombat(tester, 'slot-trigger-0-roll-0');
        expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '1');
        await closeDice(tester);
        expect(find.byKey(const Key('roll-table-sheet')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('roll-table-sheet')),
            matching: find.text('Sample Surge Table'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('a roll above the threshold does not open the table; the table button does', (
      tester,
    ) async {
      await pumpCombat(tester, characters: sorcerer(), catalog: catalog(), face: 14);
      await tapCombat(tester, 'spell-spend-burning-hands');

      await tapCombat(tester, 'slot-trigger-0-roll-0');
      await closeDice(tester);
      expect(find.byKey(const Key('roll-table-sheet')), findsNothing);

      expect(find.text('Roll on Sample Surge Table'), findsOneWidget);
      await tapCombat(tester, 'slot-trigger-0-table-0');
      expect(find.byKey(const Key('roll-table-sheet')), findsOneWidget);
    });

    testWidgets('the player restores the resource from the prompt and dismisses it', (
      tester,
    ) async {
      final repo = sorcerer();
      await pumpCombat(tester, characters: repo, catalog: catalog());
      await tapCombat(tester, 'spell-spend-burning-hands');

      expect(find.text('Recover Sample Tides'), findsOneWidget);
      await tapCombat(tester, 'slot-trigger-0-restore-1');
      expect(repo.resourceRestores, [(id: 'tides', amount: 1)]);
      expect(
        tester.widget<TextButton>(find.byKey(const Key('slot-trigger-0-restore-1'))).onPressed,
        isNull,
      );

      await tapCombat(tester, 'slot-trigger-dismiss');
      expect(find.byKey(const Key('slot-trigger-prompt')), findsNothing);
    });

    testWidgets('without a slot-spent trigger nothing is shown', (tester) async {
      final repo = sorcerer(triggers: const []);
      await pumpCombat(tester, characters: repo, catalog: catalog());
      await tapCombat(tester, 'spell-spend-burning-hands');
      expect(repo.slotSpends, [(level: 1, amount: 1)]);
      expect(find.byKey(const Key('slot-trigger-prompt')), findsNothing);
    });

    testWidgets('a trigger with a higher minimum level ignores lower slots', (tester) async {
      final repo = sorcerer(triggers: [trigger(minSlotLevel: 2)]);
      await pumpCombat(tester, characters: repo, catalog: catalog());
      await tapCombat(tester, 'spell-spend-burning-hands');
      expect(repo.slotSpends, [(level: 1, amount: 1)]);
      expect(find.byKey(const Key('slot-trigger-prompt')), findsNothing);
    });

    test('playerRestore gates the player and the sheet parses the slot-spent event', () {
      CharacterResource auto({bool playerRestore = false}) => CharacterResource(
        id: 'x',
        key: 'sample-spark-tides',
        name: 'X',
        max: 1,
        used: 1,
        recharge: Recharge.longRest,
        isAuto: true,
        playerRestore: playerRestore,
      );
      expect(canRestoreResource(auto(playerRestore: true), isDm: false), isTrue);
      expect(canRestoreResource(auto(), isDm: false), isFalse);
      expect(canRestoreResource(auto(), isDm: true), isTrue);
      final parsed = SheetTrigger.fromJson(trigger(minSlotLevel: 3));
      expect((parsed.isSlotSpent, parsed.minSlotLevel, parsed.onAttacks), (true, 3, false));
      expect((parsed.firesOnSlot(2), parsed.firesOnSlot(3)), (false, true));
      expect(parsed.effects.first.succeeds(1), isTrue);
      expect(parsed.effects.first.succeeds(2), isFalse);
    });
  });
}
