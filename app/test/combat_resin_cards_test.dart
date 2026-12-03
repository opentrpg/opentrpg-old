import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/combat_rows.dart';
import 'package:opentrpg_dnd5e/ui/action_type.dart';

import 'combat_resin_fixtures.dart';

void main() {
  group('cards and header', () {
    testWidgets('at 1.3x on 400 dp the "Bonus action" chip is shown whole', (tester) async {
      await tester.runAsync(resinLoadFonts);
      await resinPump(tester, scale: 1.3, theme: AppTheme.dark());
      final chip = find.byKey(const Key('action-kind-bonusAction')).first;
      await tester.scrollUntilVisible(chip, 200, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final label = find.descendant(of: chip, matching: find.text('Acción adicional'));
      expect(label, findsOneWidget);
      expect(resinFullyShown(tester, label), isTrue);
    });

    testWidgets('with large text or little width the action moves down to the button row', (
      tester,
    ) async {
      Future<void> pumpRow(double scale, double width) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: width,
                  child: CombatActionRow(
                    title: 'Segundo aliento',
                    actionKind: ActionKind.bonusAction,
                    action: FilledButton.tonal(
                      key: const Key('row-action'),
                      onPressed: () {},
                      child: const Text('Usar'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      Rect rect(String key) => tester.getRect(find.byKey(Key(key)));
      await pumpRow(1, 340);
      expect(
        (rect('row-action').center.dy - rect('action-kind-bonusAction').center.dy).abs(),
        lessThan(24),
      );
      await pumpRow(1.3, 340);
      expect(rect('row-action').top, greaterThan(rect('action-kind-bonusAction').bottom));
      await pumpRow(1, 180);
      expect(rect('row-action').top, greaterThan(rect('action-kind-bonusAction').bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the attack card has a single filled button', (tester) async {
      await resinPump(tester);
      final card = find.byKey(const Key('attack-0'));
      final buttons = find.descendant(of: card, matching: find.byType(FilledButton));
      expect(buttons, findsNWidgets(2));
      final primary = Theme.of(tester.element(card)).colorScheme.primary;
      Color fill(Finder button) => tester
          .widget<Material>(find.descendant(of: button, matching: find.byType(Material)).first)
          .color!;
      final filled = [
        for (var i = 0; i < 2; i++)
          if (fill(buttons.at(i)) == primary) i,
      ];
      expect(filled, hasLength(1));
      expect(
        find.descendant(of: buttons.at(filled.single), matching: find.text('Roll attack')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('attack-versatile-0')), findsOneWidget);
      expect(tester.widget<FilterChip>(find.byKey(const Key('attack-crit-0'))).selected, isFalse);
    });

    testWidgets('the card of a versatile weapon does not exceed 260 dp at 1.0 on 400 dp', (
      tester,
    ) async {
      await tester.runAsync(resinLoadFonts);
      await resinPump(tester, theme: AppTheme.dark());
      final card = find.byKey(const Key('attack-0'));
      await tester.scrollUntilVisible(card, 200, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      final group = find.descendant(
        of: find.byKey(const Key('combat-attacks')),
        matching: find.byType(RuneCard),
      );
      expect(tester.getSize(group.first).height, lessThanOrEqualTo(260));
      final tops = {
        for (final k in ['attack-versatile-0', 'attack-crit-0', 'attack-damage-0'])
          tester.getRect(find.byKey(Key(k))).top,
      };
      expect(tops, hasLength(1));
      expect(
        tester.getRect(find.byKey(const Key('attack-damage-0'))).right,
        closeTo(tester.getRect(card).right, 0.5),
      );
    });

    testWidgets('the subtitle uses the Spanish names of the class and the race', (tester) async {
      await resinPump(tester);
      expect(find.text('Guerrero (level 3)'), findsOneWidget);
      final subtitle = tester.widget<Text>(find.byKey(const Key('character-compact-subtitle')));
      expect(subtitle.data, 'Guerrero 3 · Humano');
      expect(find.textContaining('Fighter'), findsNothing);
      expect(find.text('Human'), findsNothing);
    });

    testWidgets('Detail does not repeat the name and the portrait has a resin ring', (
      tester,
    ) async {
      await resinPump(tester);
      await tester.tap(find.byKey(const Key('tab-detail')));
      await tester.pumpAndSettle();
      expect(find.text('Thorin'), findsOneWidget);
      expect(find.byKey(const Key('character-avatar-ring')), findsOneWidget);
      expect(find.byKey(const Key('character-status')), findsOneWidget);
      expect(find.byKey(const Key('character-edit')), findsOneWidget);
    });

    testWidgets('the dice button is a resin die without a shadow', (tester) async {
      await resinPump(tester);
      final fab = find.byKey(const Key('dice-fab'));
      expect(find.descendant(of: fab, matching: find.byType(ResinSurface)), findsOneWidget);
      expect(tester.widget<FloatingActionButton>(fab).elevation, 0);
    });
  });
}
