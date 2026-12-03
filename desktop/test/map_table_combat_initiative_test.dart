import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/test/helpers/encounter_fakes.dart';
import 'map_table_combat_fixtures.dart';

void main() {
  const saved = '{"left":100,"top":100,"width":360,"height":300,"open":true';

  Future<Rect> panelIn(WidgetTester tester, Size size, String json) async {
    SharedPreferences.setMockInitialValues({'table.c1.window.initiative': json});
    final prefs = await SharedPreferences.getInstance();
    await pumpCombatTable(tester, encounter: fightRepository(), prefs: prefs, size: size);
    return tester.getRect(find.byKey(const Key('encounter-panel')));
  }

  testWidgets('the initiative window takes the height there is and grows with the window', (
    tester,
  ) async {
    final small = await panelIn(tester, const Size(1600, 800), '$saved}');
    expect(small.height, greaterThan(400));

    await tester.pumpWidget(const SizedBox.shrink());
    final tall = await panelIn(tester, const Size(1600, 1100), '$saved}');
    expect(tall.height, greaterThan(small.height + 250));
  });

  testWidgets('a height the DM chose by hand is kept', (tester) async {
    const json = '{"left":100,"top":100,"width":360,"height":480,"open":true,"fixedHeight":true}';
    final kept = await panelIn(tester, const Size(1600, 1100), json);
    expect(kept.height, 480);
  });

  testWidgets('the active turn stays in view when the turn moves on', (tester) async {
    final encounter = FakeEncounterRepository(
      activeId: 'k12',
      combatants: [
        for (var i = 0; i < 16; i++)
          makeCreatureCombatant(id: 'k$i', name: 'Goblin $i', initiative: 40 - i),
      ],
    );
    await pumpCombatTable(tester, encounter: encounter);
    final list = find.byKey(const Key('initiative-list'));

    bool shown(String id) {
      final area = tester.getRect(list);
      final row = tester.getRect(find.byKey(Key('combatant-row-$id')));
      return row.top >= area.top - 0.5 && row.bottom <= area.bottom + 0.5;
    }

    expect(shown('k12'), isTrue);
    expect(shown('k0'), isFalse);
    for (final id in ['k13', 'k14', 'k15']) {
      await tester.tap(find.byKey(const Key('encounter-next')));
      await tester.pumpAndSettle();
      expect(shown(id), isTrue, reason: id);
    }
    await tester.tap(find.byKey(const Key('encounter-next')));
    await tester.pumpAndSettle();
    expect(shown('k0'), isTrue);
  });

  testWidgets('the controls stay compact so seven rows fit at 1600x900', (tester) async {
    final encounter = FakeEncounterRepository(
      activeId: 'k0',
      combatants: [
        for (var i = 0; i < 16; i++)
          makeCreatureCombatant(id: 'k$i', name: 'Goblin $i', initiative: 40 - i),
      ],
    );
    await pumpCombatTable(tester, encounter: encounter);
    final panel = tester.getRect(find.byKey(const Key('encounter-panel')));
    final list = tester.getRect(find.byKey(const Key('initiative-list')));
    expect(panel.height - list.height, lessThanOrEqualTo(140));
    final shown = [
      for (var i = 0; i < 16; i++)
        if (tester.getRect(find.byKey(Key('combatant-row-k$i'))) case final row
            when row.top >= list.top - 0.5 && row.bottom <= list.bottom + 0.5)
          i,
    ];
    expect(shown.length, greaterThanOrEqualTo(7));
  });
}
