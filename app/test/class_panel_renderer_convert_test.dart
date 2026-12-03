import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'class_panel_renderer_fixtures.dart';

const _slots = [SpellSlot(level: 1, max: 4, used: 1), SpellSlot(level: 2, max: 2, used: 0)];

Finder _arrow(String text) => find.byWidgetPredicate((w) => w is ArrowText && w.text == text);

ActionChip _chip(WidgetTester tester, String key) =>
    tester.widget<ActionChip>(find.byKey(Key(key)));

void main() {
  group('convert', () {
    testWidgets('slot to points offers the slots with uses left and sends the level', (
      tester,
    ) async {
      final runner = FakeRunner();
      await pumpPanel(tester, sorcererJson(used: 1), runner, slots: _slots);
      await tester.tap(find.byKey(const Key('convert-spell-slot-use')));
      await tester.pumpAndSettle();
      expect(_arrow('Level 1 → +1'), findsOneWidget);
      expect(_arrow('Level 2 → +2'), findsOneWidget);
      expect(_chip(tester, 'convert-spell-slot-level-2').onPressed, isNull);
      await tester.tap(find.byKey(const Key('convert-spell-slot-level-1')));
      await tester.pumpAndSettle();
      expect(runner.calls.single.row.id, 'convert-spell-slot');
      expect(runner.calls.single.params, {'slotLevel': 1});
    });

    testWidgets('slot to points is blocked when the points would overflow', (tester) async {
      await pumpPanel(tester, sorcererJson(used: 0), FakeRunner(), slots: _slots);
      await tester.tap(find.byKey(const Key('convert-spell-slot-use')));
      await tester.pumpAndSettle();
      expect(_chip(tester, 'convert-spell-slot-level-1').onPressed, isNull);
      expect(find.byKey(const Key('convert-spell-slot-convert-none')), findsOneWidget);
    });

    testWidgets('points to slot needs a spent slot of that level and enough points', (
      tester,
    ) async {
      final runner = FakeRunner();
      await pumpPanel(tester, sorcererJson(used: 0), runner, slots: _slots);
      await tester.tap(find.byKey(const Key('create-spell-slot-use')));
      await tester.pumpAndSettle();
      expect(_arrow('2 → level 1'), findsOneWidget);
      expect(_arrow('3 → level 2'), findsOneWidget);
      expect(_chip(tester, 'create-spell-slot-level-2').onPressed, isNull);
      await tester.tap(find.byKey(const Key('create-spell-slot-level-1')));
      await tester.pumpAndSettle();
      expect(runner.calls.single.params, {'slotLevel': 1});
    });

    testWidgets('points to slot is blocked without enough points', (tester) async {
      await pumpPanel(tester, sorcererJson(used: 2), FakeRunner(), slots: _slots);
      await tester.tap(find.byKey(const Key('create-spell-slot-use')));
      await tester.pumpAndSettle();
      expect(_chip(tester, 'create-spell-slot-level-1').onPressed, isNull);
    });

    testWidgets('cancelling the dialog runs nothing', (tester) async {
      final runner = FakeRunner();
      await pumpPanel(tester, sorcererJson(), runner, slots: _slots);
      await tester.tap(find.byKey(const Key('convert-spell-slot-use')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(runner.calls, isEmpty);
    });
  });
}
