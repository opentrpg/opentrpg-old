import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'map_table_combat_fixtures.dart';

void main() {
  testWidgets(
    'every window remembers where it was left, its size and whether it was open, without the pin',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await pumpCombatTable(tester, encounter: fightRepository(), prefs: prefs);

      await tester.tap(find.byKey(const Key('tool-rail-characters')));
      await tester.pumpAndSettle();
      await tester.drag(find.text('Characters').last, const Offset(120, 30));
      await tester.pumpAndSettle();
      final moved = tester.getRect(find.byKey(const Key('floating-characters')));
      expect(prefs.getString('table.c1.window.characters'), contains('"open":true'));
      expect(prefs.getString('table.c1.window.characters'), isNot(contains('dock')));

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpCombatTable(tester, encounter: fightRepository(), prefs: prefs);
      expect(find.byKey(const Key('floating-characters')), findsOneWidget);
      expect(tester.getRect(find.byKey(const Key('floating-characters'))), moved);

      await tester.tap(find.byKey(const Key('floating-characters-close')));
      await tester.pumpAndSettle();
      expect(prefs.getString('table.c1.window.characters'), contains('"open":false'));
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpCombatTable(tester, encounter: fightRepository(), prefs: prefs);
      expect(find.byKey(const Key('floating-characters')), findsNothing);
    },
  );

  testWidgets('panels saved on both sides merge into the one of the initiative', (tester) async {
    SharedPreferences.setMockInitialValues({
      'table.c1.window.initiative': '{"open":true,"dock":"right"}',
      'table.c1.window.characters': '{"open":true,"dock":"left"}',
      'table.c1.dock': '{"left":360,"right":360,"order":["characters","initiative"]}',
    });
    final prefs = await SharedPreferences.getInstance();
    await pumpCombatTable(tester, encounter: fightRepository(), prefs: prefs);

    expect(find.byKey(const Key('table-dock-left')), findsNothing);
    final dock = tester.getRect(find.byKey(const Key('table-dock-right')));
    for (final key in ['encounter-panel', 'floating-characters']) {
      final rect = tester.getRect(find.byKey(Key(key)));
      expect(rect.left, greaterThanOrEqualTo(dock.left));
      expect(rect.right, lessThanOrEqualTo(dock.right));
    }
    expect(prefs.getString('table.c1.window.characters'), contains('"dock":"right"'));
  });
}
