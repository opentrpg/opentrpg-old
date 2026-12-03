import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'class_panel_blocks_fixtures.dart';

void main() {
  testWidgets('an active state has a stripe and End; a target asks who and shows Remove', (
    tester,
  ) async {
    final runner = FakeRunner();
    await pumpBlocks(
      tester,
      [
        {
          'id': 'vigil',
          'kind': 'state',
          'label': 'Vigil',
          'available': true,
          'active': true,
          'effects': [
            {'kind': 'state', 'key': 'vigil', 'endsOn': 'turn', 'crit': false},
          ],
        },
        {'id': 'mark', 'kind': 'target', 'label': 'Mark', 'available': true, 'active': false},
      ],
      runner,
      target: 'Ogre',
    );
    expect(find.byKey(const Key('vigil-active')), findsOneWidget);
    expect(find.text('Ends when the turn passes'), findsOneWidget);
    await tester.tap(find.byKey(const Key('vigil-end')));
    await tester.tap(find.byKey(const Key('mark-use')));
    await tester.pump();
    expect(runner.calls.map((c) => c.params), [
      {'end': true},
      {'name': 'Ogre'},
    ]);

    await pumpBlocks(tester, [
      {
        'id': 'mark',
        'kind': 'target',
        'label': 'Mark',
        'available': true,
        'active': true,
        'targetName': 'Ogre',
      },
    ], runner);
    expect(find.text('Ogre'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mark-end')));
    expect(runner.calls.last.params, {'end': true});
  });

  testWidgets('casting paying hit points confirms in a sheet with the hit points and uses', (
    tester,
  ) async {
    final runner = FakeRunner();
    await pumpBlocks(tester, [
      {
        'id': 'cast',
        'kind': 'hitPointCast',
        'feature': 'casting',
        'resource': 'prayers',
        'uses': blocksUses(6, 2),
        'levels': [
          {'level': 1, 'hitPoints': 5},
          {'level': 2, 'hitPoints': 10},
        ],
      },
    ], runner);
    expect(find.text('−10 HP'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cast-level-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cast-spell-0')));
    await tester.pump();
    expect(find.text('Shield of Faith · Level 2'), findsOneWidget);
    expect(find.textContaining('31'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cast-confirm')));
    await tester.pumpAndSettle();
    expect(runner.calls.single.params, {'slotLevel': 2});

    await pumpBlocks(tester, [
      {'id': 'cast', 'kind': 'hitPointCast', 'feature': 'casting', 'levels': [], 'fromLevel': 2},
    ], runner);
    expect(find.text('Your spells arrive at level 2'), findsOneWidget);
  });
}
