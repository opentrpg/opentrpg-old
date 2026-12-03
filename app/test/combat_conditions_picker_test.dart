import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';

void main() {
  group('conditions', () {
    testWidgets('casting a concentration spell marks the condition', (tester) async {
      final spells = FakeCatalogRepository(
        conditionList: conditionsCatalogCombat.conditionList,
        spellDetails: const {
          'bless': SpellDetail(index: 'bless', name: 'Bless', level: 1, concentration: true),
        },
      );
      final repo = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            status: 'Active',
            combat: makeCombatJson(
              spellSlots: [
                {'level': 1, 'max': 2, 'used': 0},
              ],
            ),
            spells: [
              {'spellIndex': 'bless', 'classIndex': 'cleric', 'isPrepared': true},
            ],
            spellcasting: const [
              {'classIndex': 'cleric', 'ability': 'wis', 'saveDc': 13, 'attackBonus': 5},
            ],
          ),
        ],
      );
      await pumpCombat(tester, characters: repo, catalog: spells);
      await tapCombat(tester, 'spell-spend-bless');
      expect(repo.concentrationCalls, ['bless']);
      expect(repo.combatPatches.last.conditions?.map((c) => c.index), ['concentration']);
      expect(statesCombat(tester), 'Concentración: Bless');
    });

    testWidgets('the picker sorts them by their Spanish name', (tester) async {
      await pumpCombat(tester, characters: repoCombat(), catalog: conditionsCatalogCombat);
      await openCombatSection(tester, 'status');
      await tapCombat(tester, 'condition-add');

      final titles = [
        for (final key in ['exhaustion', 'poisoned', 'prone'])
          tester.getTopLeft(find.byKey(Key('pick-condition-$key'))).dy,
      ];
      expect(find.text('Agotamiento'), findsOneWidget);
      expect(find.text('Derribado'), findsOneWidget);
      expect(find.text('Envenenado'), findsOneWidget);
      expect(titles[0] < titles[2], isTrue);
      expect(titles[2] < titles[1], isTrue);
    });

    testWidgets('the picker offers all the catalog conditions alike', (tester) async {
      final repo = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            status: 'Active',
            combat: makeCombatJson(),
            spells: [
              {'spellIndex': 'bless', 'classIndex': 'cleric', 'isPrepared': true},
            ],
          ),
        ],
      );
      final withSpells = FakeCatalogRepository(
        conditionList: conditionsCatalogCombat.conditionList,
        spellDetails: const {
          'bless': SpellDetail(index: 'bless', name: 'Bless', level: 1, concentration: true),
        },
      );
      await pumpCombat(tester, characters: repo, catalog: withSpells);
      await openCombatSection(tester, 'status');
      await tapCombat(tester, 'condition-add');

      expect(find.byKey(const Key('pick-concentration')), findsNothing);
      expect(find.byKey(const Key('concentration-picker')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('condition-picker-list')),
          matching: find.byType(ListTile),
        ),
        findsNWidgets(conditionsCatalogCombat.conditionList.length),
      );
      final tops = [
        for (final key in ['exhaustion', 'prone', 'poisoned'])
          tester.getTopLeft(find.byKey(Key('pick-condition-$key'))).dy,
      ];
      expect(tops[0] < tops[1] && tops[1] < tops[2], isTrue);
      for (final cond in conditionsCatalogCombat.conditionList) {
        expect(find.byKey(Key('condition-info-${cond.index}')), findsOneWidget, reason: cond.index);
      }
      expect(
        find.descendant(
          of: find.byKey(const Key('condition-picker')),
          matching: find.text('Concentración'),
        ),
        findsNothing,
      );
    });

    testWidgets('exhaustion asks for the level', (tester) async {
      final repo = repoCombat();
      await pumpCombat(tester, characters: repo, catalog: conditionsCatalogCombat);
      await openCombatSection(tester, 'status');
      await tapCombat(tester, 'condition-add');
      await tapCombat(tester, 'pick-condition-exhaustion');
      await tapCombat(tester, 'exhaustion-level-2');
      expect(repo.combatPatches.last.exhaustionLevel, 2);
      expect(repo.combatPatches.last.conditions, isNull);
      expect(
        find.descendant(
          of: chipCombat('condition-exhaustion'),
          matching: find.text('Agotamiento 2'),
        ),
        findsOneWidget,
      );
      expect(statesCombat(tester), 'Agotamiento 2');

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('condition-exhaustion')),
          matching: find.byTooltip('Remove'),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.combatPatches.last.exhaustionLevel, 0);
      expect(find.byKey(const Key('condition-exhaustion')), findsNothing);
      expect(statesCombat(tester), 'No states');
    });
  });
}
