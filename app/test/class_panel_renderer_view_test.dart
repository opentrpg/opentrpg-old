import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';

import 'class_panel_renderer_fixtures.dart';

void main() {
  testWidgets('barbarian rows render in order with keys', (tester) async {
    await pumpPanel(tester, barbarianJson(), FakeRunner());
    expect(find.text('Feature rage'), findsWidgets);
    expect(find.byKey(const Key('rage-use')), findsOneWidget);
    expect(find.byKey(const Key('rage-active')), findsNothing);
    expect(find.byKey(const Key('rage-end')), findsNothing);
    expect(find.byKey(const Key('rage-damage-text')), findsOneWidget);
    expect(find.byKey(const Key('rage-damage-value-bonus')), findsOneWidget);
    expect(find.text('Damage bonus: 3'), findsOneWidget);
    final first = tester.getTopLeft(find.byKey(const Key('rage-row'))).dy;
    expect(first, lessThan(tester.getTopLeft(find.byKey(const Key('brutal-critical-row'))).dy));
  });

  testWidgets('tapping the action calls the runner with class, row and no params', (tester) async {
    final runner = FakeRunner();
    await pumpPanel(tester, barbarianJson(), runner);
    await tester.tap(find.byKey(const Key('rage-use')));
    final call = runner.calls.single;
    expect(call.classIndex, 'barbarian');
    expect(call.row, isA<ActionRow>());
    expect(call.row.id, 'rage');
    expect(call.params, isEmpty);
  });

  testWidgets('an active state shows End, which sends end true', (tester) async {
    final runner = FakeRunner();
    await pumpPanel(tester, barbarianJson(active: true), runner);
    expect(find.byKey(const Key('rage-active')), findsOneWidget);
    await tester.tap(find.byKey(const Key('rage-end')));
    expect(runner.calls.single.params, {'end': true});
  });

  testWidgets('unavailable or read-only disables the action and the end button', (tester) async {
    final runner = FakeRunner();
    await pumpPanel(tester, barbarianJson(active: true, available: false), runner);
    await tester.tap(find.byKey(const Key('rage-use')), warnIfMissed: false);
    await pumpPanel(tester, barbarianJson(active: true), runner, canEdit: false);
    await tester.tap(find.byKey(const Key('rage-use')), warnIfMissed: false);
    await tester.tap(find.byKey(const Key('rage-end')), warnIfMissed: false);
    expect(runner.calls, isEmpty);
  });

  testWidgets('fighter counter shows remaining uses and the heal action runs bare', (tester) async {
    final runner = FakeRunner();
    await pumpPanel(tester, fighterJson(), runner);
    expect(find.text('1 / 1 uses'), findsOneWidget);
    await tester.tap(find.byKey(const Key('second-wind-use')));
    expect(runner.calls.single.params, isEmpty);
  });

  testWidgets('monk die shows its bonus, ki uses and a cost-only action', (tester) async {
    final runner = FakeRunner();
    await pumpPanel(tester, monkJson(), runner);
    expect(find.text('d6 (3)'), findsOneWidget);
    expect(find.text('4 / 5 uses'), findsOneWidget);
    expect(find.byKey(const Key('martial-arts-roll')), findsOneWidget);
    await tester.tap(find.byKey(const Key('flurry-of-blows-use')));
    expect(runner.calls.single.row.id, 'flurry-of-blows');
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

  testWidgets('list rows draw the server items; roll tables ask the host', (tester) async {
    await pumpPanel(tester, listsJson(), FakeRunner());
    expect(find.byKey(const Key('forms-item-wolf')), findsOneWidget);
    expect(find.text('CR 1/4'), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('Cantrip'), findsOneWidget);
    expect(find.byKey(const Key('roll-table-open-surge')), findsOneWidget);
    expect(find.text('Wild surge (d100)'), findsOneWidget);
  });
}
