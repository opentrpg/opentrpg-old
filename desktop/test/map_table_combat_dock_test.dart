import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'map_table_combat_fixtures.dart';

void main() {
  testWidgets('the pin docks the window on the nearest side and the map shrinks', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await pumpCombatTable(tester, encounter: fightRepository(), prefs: prefs);
    final mapBefore = tester.getRect(find.byKey(const Key('island-maps')));
    final floating = tester.getRect(find.byKey(const Key('encounter-panel')));

    expect(find.byTooltip('Pin to the side'), findsWidgets);
    await tester.tap(find.byKey(const Key('floating-initiative-pin')));
    await tester.pumpAndSettle();
    final dock = tester.getRect(find.byKey(const Key('table-dock-left')));
    final panel = tester.getRect(find.byKey(const Key('encounter-panel')));
    expect(find.byTooltip('Unpin'), findsOneWidget);
    expect(dock.left, 0);
    expect(panel.left, greaterThanOrEqualTo(dock.left));
    expect(panel.right, lessThanOrEqualTo(dock.right));
    expect(
      tester.getRect(find.byKey(const Key('island-maps'))).left,
      greaterThanOrEqualTo(dock.right),
    );
    expect(tester.getRect(find.byKey(const Key('island-maps'))).left, greaterThan(mapBefore.left));
    expect(
      tester.getRect(find.byKey(const Key('tool-rail'))).left,
      greaterThanOrEqualTo(dock.right),
    );
    expect(
      tester.getRect(find.byKey(const Key('island-tools'))).left,
      greaterThanOrEqualTo(dock.right),
    );
    await tester.drag(find.text('Initiative').first, const Offset(200, 100));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const Key('encounter-panel'))), panel);

    await tester.drag(find.byKey(const Key('table-dock-left-width')), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(const Key('table-dock-left'))).width,
      closeTo(dock.width + 60, 1),
    );

    final mapDocked = tester.getRect(find.byKey(const Key('island-maps')));
    await tester.tap(find.byKey(const Key('tool-rail-documents')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('floating-documents-pin')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('table-dock-right')), findsNothing);
    expect(tester.getRect(find.byKey(const Key('island-maps'))), mapDocked);
    final top = tester.getRect(find.byKey(const Key('encounter-panel')));
    final below = tester.getRect(find.byKey(const Key('floating-documents')));
    expect(below.top, greaterThan(top.bottom));
    expect(below.width, top.width);
    await tester.drag(find.byKey(const Key('table-dock-divider-documents')), const Offset(0, 80));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(const Key('encounter-panel'))).height,
      greaterThan(top.height + 40),
    );

    await tester.tap(find.byKey(const Key('tool-rail-characters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('floating-characters-pin')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('table-dock-right')), findsNothing);
    expect(
      tester.getRect(find.byKey(const Key('floating-characters'))).top,
      greaterThan(tester.getRect(find.byKey(const Key('floating-documents'))).bottom),
    );
    await tester.tap(find.byKey(const Key('floating-documents-pin')));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpCombatTable(tester, encounter: fightRepository(), prefs: prefs);
    expect(find.byKey(const Key('table-dock-left')), findsOneWidget);
    expect(find.byKey(const Key('table-dock-right')), findsNothing);
    expect(
      tester.getRect(find.byKey(const Key('table-dock-left'))).width,
      closeTo(dock.width + 60, 1),
    );
    expect(
      tester.getRect(find.byKey(const Key('floating-characters'))).top,
      greaterThan(tester.getRect(find.byKey(const Key('encounter-panel'))).bottom),
    );

    await tester.tap(find.byKey(const Key('floating-characters-pin')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('floating-initiative-pin')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('table-dock-left')), findsNothing);
    expect(tester.getRect(find.byKey(const Key('encounter-panel'))), floating);
    expect(tester.getRect(find.byKey(const Key('island-maps'))).left, mapBefore.left);
  });

  testWidgets('the pinned Quick NPC takes its natural height and the initiative the rest', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await pumpCombatTable(tester, encounter: fightRepository(), prefs: prefs);
    await tester.tap(find.byKey(const Key('floating-initiative-pin')));
    await tester.pumpAndSettle();
    final dock = tester.getRect(find.byKey(const Key('table-dock-left')));
    await tester.tap(find.byKey(const Key('tool-rail-npc')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('floating-npc-pin')));
    await tester.pumpAndSettle();

    final npc = tester.getRect(find.byKey(const Key('floating-npc')));
    final initiative = tester.getRect(find.byKey(const Key('encounter-panel')));
    expect(npc.height, closeTo(340, 1));
    expect(npc.top, greaterThan(initiative.bottom));
    expect(initiative.height, greaterThan(dock.height - 340 - 40));
    expect(find.byKey(const Key('table-dock-right')), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.drag(find.byKey(const Key('table-dock-divider-npc')), const Offset(0, 60));
    await tester.pumpAndSettle();
    final resized = tester.getRect(find.byKey(const Key('floating-npc'))).height;
    expect(resized, lessThan(330));
    expect(prefs.getString('table.c1.window.npc'), contains('"dockHeight":${resized.round()}'));
  });
}
