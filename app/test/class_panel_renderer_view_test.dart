import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';

import 'class_panel_renderer_fixtures.dart';

void main() {
  testWidgets('barbarian rows render in order with keys', (tester) async {
    await pumpPanel(tester, barbarianJson(), FakeRunner());
    expect(find.byKey(const Key('rage-count-uses')), findsOneWidget);
    expect(find.text('2 / 3 uses'), findsWidgets);
    expect(find.text('Feature rage'), findsWidgets);
    expect(find.byKey(const Key('rage-use')), findsOneWidget);
    expect(find.byKey(const Key('rage-active')), findsNothing);
    expect(find.byKey(const Key('danger-text')), findsOneWidget);
    final first = tester.getTopLeft(find.byKey(const Key('rage-count-row'))).dy;
    expect(first, lessThan(tester.getTopLeft(find.byKey(const Key('danger-row'))).dy));
  });

  testWidgets('tapping the action calls the runner with class, row and params', (tester) async {
    final runner = FakeRunner();
    await pumpPanel(tester, barbarianJson(), runner);
    await tester.tap(find.byKey(const Key('rage-use')));
    final call = runner.calls.single;
    expect(call.classIndex, 'barbarian');
    expect(call.row, isA<ActionRow>());
    expect(call.row.id, 'rage');
    expect(call.params, isEmpty);
  });

  testWidgets('active state shows and unavailable or read-only disables', (tester) async {
    final runner = FakeRunner();
    await pumpPanel(tester, barbarianJson(active: true, available: false), runner);
    expect(find.byKey(const Key('rage-active')), findsOneWidget);
    await tester.tap(find.byKey(const Key('rage-use')), warnIfMissed: false);
    await pumpPanel(tester, barbarianJson(), runner, canEdit: false);
    await tester.tap(find.byKey(const Key('rage-use')), warnIfMissed: false);
    expect(runner.calls, isEmpty);
  });

  testWidgets('paladin pool sends amount and target', (tester) async {
    final runner = FakeRunner();
    await pumpPanel(tester, paladinJson(), runner);
    expect(find.byKey(const Key('loh-slider')), findsOneWidget);
    await tester.tap(find.byKey(const Key('loh-use-self')));
    await tester.tap(find.byKey(const Key('loh-use-other')));
    expect(runner.calls[0].classIndex, 'paladin');
    expect(runner.calls[0].params, {'amount': 1, 'target': 'self'});
    expect(runner.calls[1].params, {'amount': 1, 'target': 'other'});
    expect(runner.calls[1].row, isA<PoolRow>());
  });

  testWidgets('bard die, note values and list render; roll sends the die', (tester) async {
    final runner = FakeRunner();
    await pumpPanel(tester, bardJson(), runner);
    expect(find.byKey(const Key('inspiration-die')), findsOneWidget);
    expect(find.text('d8'), findsOneWidget);
    expect(find.text('dc: 14'), findsOneWidget);
    expect(find.byKey(const Key('forms-list')), findsOneWidget);
    await tester.tap(find.byKey(const Key('inspiration-roll')));
    expect(runner.calls.single.params, {'die': 'd8', 'crit': false});
  });
}
