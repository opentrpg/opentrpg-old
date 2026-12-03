import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'combat_undo_fixtures.dart';
import 'helpers/combat_tabs.dart';

void main() {
  group('on the sheet', () {
    testWidgets('damage warns for 5 s and Undo restores it with one write', (tester) async {
      final repo = await pumpUndo(tester);
      expect(currentHp(tester), '20');

      await damageBy(tester, 7);
      expect(currentHp(tester), '16');
      expect(find.text('−7 HP to Thorin'), findsOneWidget);
      final snack = tester.widget<SnackBar>(find.byKey(const Key('combat-undo-message')));
      expect(snack.duration, const Duration(seconds: 5));
      expect(snack.persist, isFalse);
      expect(repo.combatPatches, isEmpty);

      await pressUndo(tester);
      expect(currentHp(tester), '20');
      expect(serverSheet(tester).temporaryHitPoints, 3);
      expect(repo.combatPatches, hasLength(1));
      expect(repo.combatPatches.single.toJson(), {'hitPointsCurrent': 20, 'temporaryHitPoints': 3});
      expect(find.text('Undone: −7 HP to Thorin.'), findsOneWidget);
    });

    testWidgets('the message goes away by itself after 5 s', (tester) async {
      await pumpUndo(tester);
      await damageBy(tester, 2);
      expect(find.byKey(const Key('combat-undo-message')), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      expect(find.byKey(const Key('combat-undo-message')), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('combat-undo-message')), findsNothing);
    });

    testWidgets('healing says how much it rises and can be undone', (tester) async {
      final repo = await pumpUndo(tester);
      await openHpSheet(tester);
      await tester.enterText(find.byKey(const Key('hp-amount')), '5');
      await tester.tap(find.byKey(const Key('hp-plus')));
      await tester.pumpAndSettle();
      expect(currentHp(tester), '25');
      expect(find.text('+5 HP to Thorin'), findsOneWidget);

      await pressUndo(tester);
      expect(currentHp(tester), '20');
      expect(repo.combatPatches.last.toJson(), {'hitPointsCurrent': 20});
    });

    testWidgets('undoing after another change does not overwrite the most recent', (tester) async {
      final repo = await pumpUndo(tester);
      await damageBy(tester, 7);
      await repo.patchCombat('ch1', const CombatPatch(hitPointsCurrent: 9));
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(const Key('combat-view'))),
      );
      await container.read(characterControllerProvider('ch1').notifier).reload();
      await tester.pumpAndSettle();
      expect(currentHp(tester), '9');
      final writes = repo.combatPatches.length;

      await pressUndo(tester);
      expect(currentHp(tester), '9');
      expect(repo.combatPatches, hasLength(writes));
      expect(find.text('Thorin has changed since: it cannot be undone.'), findsOneWidget);
    });

    testWidgets('each message undoes only its own change', (tester) async {
      final repo = await pumpUndo(tester);
      await damageBy(tester, 7);
      await openHpSheet(tester);
      await tester.enterText(find.byKey(const Key('hp-amount')), '2');
      await tester.tap(find.byKey(const Key('hp-plus')));
      await tester.pumpAndSettle();
      expect(currentHp(tester), '18');

      await pressUndo(tester);
      expect(currentHp(tester), '16');
      expect(repo.combatPatches.last.toJson(), {'hitPointsCurrent': 16});
    });

    testWidgets('adding a state can be undone', (tester) async {
      final repo = await pumpUndo(tester);
      await tester.tap(find.byKey(const Key('states-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Envenenado').last);
      await tester.pumpAndSettle();
      expect(find.text('Envenenado added'), findsOneWidget);
      expect(serverSheet(tester).conditions.map((c) => c.index), ['poisoned']);

      await pressUndo(tester);
      expect(serverSheet(tester).conditions, isEmpty);
      expect(repo.combatPatches.last.toJson(), {'conditions': <Object>[]});
    });

    testWidgets('removing exhaustion can be undone', (tester) async {
      final repo = await pumpUndo(tester);
      await openCombatSection(tester, 'status');
      await tester.tap(find.byKey(const Key('condition-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pick-condition-exhaustion')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exhaustion-level-2')));
      await tester.pumpAndSettle();
      expect(serverSheet(tester).exhaustionLevel, 2);

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('condition-exhaustion')),
          matching: find.byTooltip('Remove'),
        ),
      );
      await tester.pumpAndSettle();
      expect(serverSheet(tester).exhaustionLevel, 0);
      expect(find.text('Agotamiento removed'), findsOneWidget);

      await pressUndo(tester);
      expect(serverSheet(tester).exhaustionLevel, 2);
      expect(repo.combatPatches.last.toJson(), {'exhaustionLevel': 2});
    });
  });
}
