import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/floating_panel.dart';

import '../../app/test/helpers/encounter_fakes.dart';
import 'map_table_combat_fixtures.dart';

void main() {
  testWidgets('with a fight, the initiative floats over the map and the sheet stays on the right', (
    tester,
  ) async {
    await pumpCombatTable(tester, encounter: fightRepository());

    expect(find.byKey(const Key('map-workbench')), findsOneWidget);
    expect(find.byKey(const Key('encounter-bar')), findsOneWidget);
    expect(find.textContaining('Turn of'), findsOneWidget);
    final panel = tester.getRect(find.byKey(const Key('encounter-panel')));
    final canvas = tester.getRect(find.byKey(const Key('map-canvas')));
    final islands = tester.getRect(find.byKey(const Key('island-maps')));
    expect(canvas.left, lessThanOrEqualTo(panel.left));
    expect(panel.top, greaterThan(islands.top));
    expect(find.byKey(const Key('encounter-toggle-panel')), findsNothing);
    expect(find.byKey(const Key('encounter-dock')), findsNothing);

    await tester.tap(find.byKey(const Key('combatant-row-jefe')));
    await tester.pumpAndSettle();
    final dock = tester.getRect(find.byKey(const Key('encounter-dock')));
    final table = tester.getRect(find.byKey(const Key('island-table')));
    expect(table.right, lessThan(dock.left));
    expect(dock.width, panel.width);
    expect(find.byKey(const Key('sheet-name-jefe')), findsOneWidget);
    expect(find.byKey(const Key('map-canvas')), findsOneWidget);
  });

  testWidgets('without a fight nothing of it shows; Start combat opens it', (tester) async {
    await pumpCombatTable(
      tester,
      encounter: FakeEncounterRepository(
        party: [makeCharacterCombatant(id: 'mirela', name: 'Mirela')],
      ),
    );

    expect(find.byKey(const Key('encounter-panel')), findsNothing);
    expect(find.byKey(const Key('encounter-toggle-panel')), findsNothing);
    expect(tester.widget<Text>(find.byKey(const Key('encounter-title'))).data, 'Combat and map');
    expect(find.byKey(const Key('island-table')), findsOneWidget);

    expect(find.byKey(const Key('encounter-start')), findsNothing);
    final bar = tester.getRect(find.byKey(const Key('encounter-bar')));
    final title = tester.getRect(find.byKey(const Key('encounter-title')));
    expect((title.center.dx - bar.center.dx).abs(), lessThan(1));
    final rail = tester.getRect(find.byKey(const Key('tool-rail')));
    expect(rail.top, greaterThan(tester.getRect(find.byKey(const Key('island-maps'))).bottom));
    expect(rail.left, lessThan(40));
    expect(
      rail.bottom,
      greaterThan(tester.view.physicalSize.height / tester.view.devicePixelRatio - 40),
    );
    expect(rail.right, lessThan(tester.getRect(find.byKey(const Key('island-tools'))).left));
    for (final tool in ['initiative', 'characters', 'documents', 'npc']) {
      expect(tester.getSize(find.byKey(Key('tool-rail-$tool'))).width, greaterThanOrEqualTo(40));
    }
    await tester.tap(find.byKey(const Key('tool-rail-initiative')));
    await tester.pumpAndSettle();
    final panel = find.byKey(const Key('encounter-panel'));
    expect(find.byKey(const Key('encounter-next')), findsNothing);
    await tester.tap(
      find.descendant(of: panel, matching: find.byKey(const Key('encounter-start'))),
    );
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);
    expect(find.byKey(const Key('combatant-row-mirela')), findsOneWidget);
    expect(
      find.descendant(of: panel, matching: find.byKey(const Key('encounter-next'))),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panel, matching: find.byKey(const Key('encounter-previous'))),
      findsOneWidget,
    );
    expect(find.byKey(const Key('encounter-add-creature')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('encounter-title'))).data, 'Combat');
  });

  testWidgets('on a laptop (1280×800) with the sheet open, the islands do not overlap', (
    tester,
  ) async {
    await pumpCombatTable(tester, encounter: fightRepository(), size: const Size(1280, 800));
    expect(tester.widget<Text>(find.byKey(const Key('encounter-title'))).data, 'Combat');
    await tester.tap(find.byKey(const Key('combatant-row-jefe')));
    await tester.pumpAndSettle();

    final maps = tester.getRect(find.byKey(const Key('island-maps')));
    final table = tester.getRect(find.byKey(const Key('island-table')));
    final tools = tester.getRect(find.byKey(const Key('island-tools')));
    final center = tester.getRect(find.byKey(const Key('map-canvas'))).expandToInclude(maps);
    expect(maps.overlaps(table), isFalse);
    expect(maps.right, lessThan(table.left));
    expect(
      tools.right,
      lessThanOrEqualTo(tester.getRect(find.byKey(const Key('encounter-dock'))).left),
    );
    expect(center.width, greaterThan(0));
  });

  testWidgets('the focused window has the arcane border and opens without covering the islands', (
    tester,
  ) async {
    await pumpCombatTable(tester, encounter: fightRepository());
    final panel = tester.getRect(find.byKey(const Key('encounter-panel')));
    expect(panel.top, greaterThan(tester.getRect(find.byKey(const Key('island-maps'))).bottom));
    expect(panel.bottom, lessThan(tester.getRect(find.byKey(const Key('island-tools'))).top));
    expect(panel.left, greaterThan(tester.getRect(find.byKey(const Key('tool-rail'))).right));

    FloatingPanel window() =>
        tester.widget<FloatingPanel>(find.byKey(const Key('encounter-panel')));
    expect(window().focused, isFalse);
    await tester.tap(find.byKey(const Key('tool-rail-initiative')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('encounter-panel')), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyI);
    await tester.pumpAndSettle();
    expect(window().focused, isTrue);
  });
}
