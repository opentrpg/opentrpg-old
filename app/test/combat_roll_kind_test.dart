import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import 'helpers/icon_expect.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';

void main() {
  group('roll kind (RollKind)', () {
    testWidgets('a 1 on initiative is not a fumble and shows the natural d20', (tester) async {
      await pumpCombat(tester, characters: repoCombat(), face: 1);
      await openCombatSection(tester, 'status');
      await tapCombat(tester, 'roll-initiative');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '3');
      expect(find.text('Natural d20: 1'), findsOneWidget);
      expect(find.byKey(const Key('dice-fumble')), findsNothing);
      expect(find.byKey(const Key('dice-critical')), findsNothing);
    });

    testWidgets('a 1 on an attack is a fumble', (tester) async {
      await pumpCombat(tester, characters: repoCombat(), face: 1);
      await tapCombat(tester, 'attack-roll-0');
      expect(find.byKey(const Key('dice-fumble')), findsOneWidget);
      expect(find.text('Natural d20: 1'), findsOneWidget);
    });

    testWidgets('"Tirar" on death saving throws applies a success with 10 or more', (tester) async {
      final down = repoCombat(hp: 0, temp: 0);
      await pumpCombat(tester, characters: down, face: 12);
      final button = find.byKey(const Key('roll-death-save'));
      expectIconBefore(
        tester,
        find.descendant(of: button, matching: find.byType(AppIcon)),
        find.descendant(of: button, matching: find.byType(Text)),
        expected: AppIcons.dice,
      );
      await tapCombat(tester, 'roll-death-save');
      expect(down.combatPatches.last.deathSaveSuccesses, 1);
      expect(down.combatPatches.last.deathSaveFailures, 0);
      expect(down.combatPatches.last.hitPointsCurrent, isNull);
      expect(find.byKey(const Key('dice-death-save-revive')), findsNothing);
    });

    testWidgets('a natural 1 on the death saving throw is two failures', (tester) async {
      final down = repoCombat(hp: 0, temp: 0);
      await pumpCombat(tester, characters: down, face: 1);
      await tapCombat(tester, 'roll-death-save');
      expect(find.byKey(const Key('dice-death-save-double-failure')), findsOneWidget);
      expect(find.byKey(const Key('dice-fumble')), findsNothing);
      expect(down.combatPatches.last.deathSaveFailures, 2);
    });

    testWidgets('a natural 20 on the death saving throw recovers 1 HP', (tester) async {
      final down = repoCombat(hp: 0, temp: 0);
      await pumpCombat(tester, characters: down, face: 20);
      await tapCombat(tester, 'roll-death-save');
      expect(find.byKey(const Key('dice-death-save-revive')), findsOneWidget);
      expect(down.combatPatches.last.hitPointsCurrent, 1);
      expect(down.combatPatches.last.deathSaveSuccesses, 0);
      expect(down.combatPatches.last.deathSaveFailures, 0);
    });

    FakeCharactersRepository concentrating(int dc) => FakeCharactersRepository(
      characters: [
        makeCharacterJson(
          status: 'Active',
          temporaryHitPoints: 0,
          combat: makeCombatJson(),
          concentratingOnSpellIndex: 'bless',
        ),
      ],
    )..nextConcentrationDc = dc;

    testWidgets('"Roll save" of concentration passes it with d20 + CON against the DC', (
      tester,
    ) async {
      final repo = concentrating(12);
      await pumpCombat(tester, characters: repo, face: 8);
      await openHpSheet(tester);
      await tapCombat(tester, 'hp-minus');
      await tapCombat(tester, 'concentration-save-roll');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '12');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(repo.concentrationCalls, isEmpty);
      expect(
        find.text('−1 HP to Thorin · 12 against DC 12: you keep concentrating on Bless.'),
        findsOneWidget,
      );
    });

    testWidgets('"Roll save" of concentration fails it below the DC', (tester) async {
      final repo = concentrating(12);
      await pumpCombat(tester, characters: repo, face: 7);
      await openHpSheet(tester);
      await tapCombat(tester, 'hp-minus');
      await tapCombat(tester, 'concentration-save-roll');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(repo.concentrationCalls, [null]);
      expect(statesCombat(tester), 'No states');
    });
  });
}
