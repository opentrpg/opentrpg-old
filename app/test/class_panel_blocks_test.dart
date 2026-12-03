import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';
import 'package:opentrpg_core/core/theme/use_markers.dart';

import 'class_panel_blocks_fixtures.dart';

void main() {
  test('the new block kinds parse with their fields', () {
    final rows = parsePanels([
      blocksPanel([
        {
          'id': 'b',
          'kind': 'boxes',
          'label': 'Vow',
          'resource': 'vow',
          'uses': blocksUses(3, 1),
          'die': 'd8',
        },
        {
          'id': 's',
          'kind': 'state',
          'label': 'Vigil',
          'available': true,
          'active': true,
          'effects': [
            {'kind': 'state', 'key': 'vigil', 'endsOn': 'turn', 'crit': false},
          ],
        },
        {
          'id': 'r',
          'kind': 'storedRolls',
          'feature': 'omen',
          'rolls': [20, 16],
        },
        {
          'id': 'c',
          'kind': 'hitPointCast',
          'feature': 'casting',
          'levels': [
            {'level': 1, 'hitPoints': 5},
          ],
        },
      ]),
    ]).single.rows;
    expect((rows[0] as BoxesRow).die, 'd8');
    expect((rows[1] as StateRow).endsOn?.name, 'turn');
    expect((rows[2] as StoredRollsRow).rolls, [20, 16]);
    expect((rows[3] as HitPointCastRow).levels.single.hitPoints, 5);
  });

  testWidgets('boxes are crossed out when spent, a tap spends and a long press restores', (
    tester,
  ) async {
    final runner = FakeRunner();
    final restored = await pumpBlocks(tester, [
      {'id': 'vow', 'kind': 'boxes', 'label': 'Vow', 'resource': 'vow', 'uses': blocksUses(3, 1)},
    ], runner);
    final markers = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byKey(const Key('vow-boxes')),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((p) => p.painter)
        .whereType<UseMarkerPainter>();
    expect(markers, hasLength(3));
    expect(markers.where((m) => m.spent), hasLength(1));
    expect(tester.getSize(find.byKey(const Key('vow-boxes'))).height, greaterThanOrEqualTo(48));
    expect(find.text('Short rest'), findsOneWidget);
    await tester.tap(find.byKey(const Key('vow-boxes')));
    expect(runner.calls.single.row.id, 'vow');
    await tester.longPress(find.byKey(const Key('vow-boxes')));
    expect(restored, ['vow']);
  });

  testWidgets('stored rolls are used one by one', (tester) async {
    final runner = FakeRunner();
    await pumpBlocks(tester, [
      {
        'id': 'omen',
        'kind': 'storedRolls',
        'feature': 'omen',
        'rolls': [20, 16],
      },
    ], runner);
    await tester.tap(find.byKey(const Key('omen-roll-1')));
    expect(runner.calls.single.params, {'value': 16});
  });
}
