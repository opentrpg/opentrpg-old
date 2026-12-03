import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';

import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/content_fakes.dart';
import '../../app/test/helpers/encounter_fakes.dart';
import 'map_table_combat_fixtures.dart';

void main() {
  testWidgets('with a sheet open, L still takes only the map to the table', (tester) async {
    final output = RecordingProjector();
    await pumpCombatTable(tester, encounter: fightRepository(), output: output);
    await tester.tap(find.byKey(const Key('combatant-row-jefe')));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.pumpAndSettle();

    expect(output.scenes, hasLength(1));
    expect(output.scenes.single.mapId, 'm1');
  });

  testWidgets('on the desktop, Table opens the table with the last map, skipping the combat', (
    tester,
  ) async {
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/dm',
      size: const Size(1600, 900),
      desktop: true,
      overrides: [
        fakeImageLoaderOverride(),
        mapsRepositoryProvider.overrideWithValue(
          FakeMapsRepository(
            isDm: true,
            maps: [
              makeMap(),
              makeMap(id: 'm2', name: 'Puerto'),
            ],
          ),
        ),
        loreRepositoryProvider.overrideWithValue(FakeLoreRepository(isDm: true)),
        encounterRepositoryProvider.overrideWithValue(FakeEncounterRepository()),
      ],
    );

    await tester.tap(find.byKey(const Key('desktop-nav-table')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('map-workbench')), findsOneWidget);
    expect(find.byKey(const Key('island-table')), findsOneWidget);
    expect(find.byKey(const Key('encounter-panel')), findsNothing);
    expect(tester.widget<Text>(find.byKey(const Key('workbench-map-name'))).data, makeMap().name);

    await tester.tap(find.byKey(const Key('desktop-nav-maps')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Puerto'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('section-maps')), findsOneWidget);
    expect(find.byKey(const Key('map-workbench')), findsNothing);
  });

  testWidgets('the shortcut sheet also lists the keys of the combat', (tester) async {
    final fight = fightRepository();
    await pumpCombatTable(tester, encounter: fight);
    await tester.sendKeyEvent(LogicalKeyboardKey.f1);
    await tester.pumpAndSettle();
    for (var i = 0; i < 8; i++) {
      expect(find.byKey(Key('table-shortcut-hint-$i')), findsOneWidget);
    }
    expect(find.text('Open or close Documents'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pumpAndSettle();
    expect(fight.activeId, 'mirela');
  });

  testWidgets('in a desktop tab, the table keys come back with it', (tester) async {
    final output = RecordingProjector();
    final fight = fightRepository();
    await pumpCombatTable(tester, encounter: fight, output: output, desktop: true);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(find.byKey(const Key('desktop-nav-dice')));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.pumpAndSettle();
    expect(output.scenes, isEmpty);

    await tester.tap(find.byKey(const Key('desktop-tab-0')));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.pumpAndSettle();
    expect(output.scenes.single.mapId, 'm1');
    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pumpAndSettle();
    expect(fight.activeId, 'mirela');
  });

  testWidgets('on the desktop, the arrow of the maps panel hides it instead of leaving', (
    tester,
  ) async {
    await pumpCombatTable(tester, encounter: fightRepository(), desktop: true);

    await tester.tap(find.byKey(const Key('workbench-maps-hide')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('map-workbench')), findsOneWidget);
    expect(find.byKey(const Key('island-maps')), findsNothing);
    expect(find.byKey(const Key('workbench-back')), findsNothing);

    await tester.tap(find.byKey(const Key('workbench-maps-show')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('island-maps')), findsOneWidget);
  });
}
