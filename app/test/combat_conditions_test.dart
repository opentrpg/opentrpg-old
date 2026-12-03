import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';
import 'helpers/icon_expect.dart';

void main() {
  group('conditions', () {
    testWidgets('is added from the catalog and removed', (tester) async {
      final repo = repoCombat();
      await pumpCombat(tester, characters: repo, catalog: conditionsCatalogCombat);
      expect(statesCombat(tester), 'No states');
      expect(find.byKey(const Key('condition-add')), findsNothing);
      await openCombatSection(tester, 'status');
      expect(find.text('Condition'), findsOneWidget);

      await tapCombat(tester, 'condition-add');
      await tapCombat(tester, 'pick-condition-poisoned');
      expect(repo.combatPatches.last.conditions?.map((c) => c.index), ['poisoned']);
      expect(chipCombat('condition-poisoned'), findsOneWidget);
      expect(
        find.descendant(of: chipCombat('condition-poisoned'), matching: find.text('Envenenado')),
        findsOneWidget,
      );
      expect(statesCombat(tester), 'Envenenado');
      expectIconBefore(
        tester,
        find.descendant(
          of: chipCombat('condition-poisoned'),
          matching: find.byKey(const Key('condition-icon-poisoned')),
        ),
        find.descendant(of: chipCombat('condition-poisoned'), matching: find.text('Envenenado')),
        expected: AppIcons.conditionPoisoned,
      );

      await tapCombat(tester, 'condition-add');
      expect(find.byKey(const Key('pick-condition-poisoned')), findsNothing);
      expect(find.byKey(const Key('pick-condition-prone')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('pick-condition-prone')),
          matching: find.byKey(const Key('condition-row-icon-prone')),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('condition-poisoned')),
          matching: find.byTooltip('Remove'),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.combatPatches.last.conditions, isEmpty);
      expect(find.byKey(const Key('condition-poisoned')), findsNothing);
      expect(statesCombat(tester), 'No states');
    });

    testWidgets('the header summary opens the Status tab', (tester) async {
      final repo = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
              status: 'Active',
              combat: makeCombatJson(),
              concentratingOnSpellIndex: 'bless',
            )
            ..['conditions'] = [
              {'index': 'poisoned'},
            ],
        ],
      );
      await pumpCombat(tester, characters: repo, catalog: conditionsCatalogCombat);
      expect(statesCombat(tester), 'Concentración: Bless · Envenenado');
      expect(find.byKey(const Key('condition-add')), findsNothing);
      expect(find.byKey(const Key('combat-section-actions')), findsOneWidget);

      await tapCombat(tester, 'states-summary');
      expect(find.byKey(const Key('combat-section-status')), findsOneWidget);
      expect(find.byKey(const Key('condition-add')), findsOneWidget);
      expect(chipCombat('concentration-chip'), findsOneWidget);
      expect(chipCombat('condition-poisoned'), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byKey(const Key('combat-conditions'))).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byKey(const Key('combat-stats-grid'))).dy),
      );
    });

    testWidgets(
      'with concentration and no conditions the card shows the chip and "Perder" removes it',
      (tester) async {
        final repo = FakeCharactersRepository(
          characters: [
            makeCharacterJson(
              status: 'Active',
              combat: makeCombatJson(),
              concentratingOnSpellIndex: 'bless',
            ),
          ],
        );
        await pumpCombat(tester, characters: repo, catalog: conditionsCatalogCombat);
        await openCombatSection(tester, 'status');

        expect(chipCombat('concentration-chip'), findsOneWidget);
        expect(chipCombat('concentration-lose'), findsOneWidget);
        expect(find.text('Condition'), findsNothing);

        await tapCombat(tester, chipCombat('concentration-lose'));
        expect(repo.concentrationCalls, [null]);
        expect(find.byKey(const Key('concentration-chip')), findsNothing);
        expect(find.text('Condition'), findsOneWidget);
      },
    );

    testWidgets('concentration is one more condition: the chip removes it along with the spell', (
      tester,
    ) async {
      final withConcentration = FakeCatalogRepository(
        conditionList: [
          ...conditionsCatalogCombat.conditionList,
          const Condition(index: 'concentration', name: 'Concentration'),
        ],
      );
      final repo = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
              status: 'Active',
              combat: makeCombatJson(),
              concentratingOnSpellIndex: 'bless',
            )
            ..['conditions'] = [
              {'index': 'concentration'},
              {'index': 'prone'},
            ],
        ],
      );
      await pumpCombat(tester, characters: repo, catalog: withConcentration);
      expect(statesCombat(tester), 'Concentración: Bless · Derribado');
      await openCombatSection(tester, 'status');
      expect(
        find.descendant(
          of: chipCombat('concentration-chip'),
          matching: find.text('Concentración: Bless'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('condition-concentration')), findsNothing);
      expect(chipCombat('condition-prone'), findsOneWidget);

      await tapCombat(tester, 'concentration-lose');
      expect(repo.concentrationCalls, [null]);
      expect(repo.combatPatches.last.conditions?.map((c) => c.index), ['prone']);
      expect(find.byKey(const Key('concentration-chip')), findsNothing);

      await tapCombat(tester, 'condition-add');
      await tapCombat(tester, 'pick-condition-concentration');
      expect(repo.concentrationCalls, [null]);
      expect(repo.combatPatches.last.conditions?.map((c) => c.index), ['prone', 'concentration']);
      expect(
        find.descendant(of: chipCombat('concentration-chip'), matching: find.text('Concentración')),
        findsOneWidget,
      );
      expect(statesCombat(tester), 'Concentración · Derribado');
      await tapCombat(tester, 'concentration-lose');
      expect(repo.concentrationCalls, [null]);
      expect(repo.combatPatches.last.conditions?.map((c) => c.index), ['prone']);
    });
  });
}
