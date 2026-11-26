import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';

import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/content_fakes.dart';
import '../../app/test/helpers/encounter_fakes.dart';

class _Table implements ProjectorOutput {
  final List<TableScene> scenes = [];

  @override
  Stream<void> get closed => const Stream.empty();

  @override
  Future<void> open() async {}

  @override
  Future<void> show(TableScene scene) async => scenes.add(scene);

  @override
  Future<void> refresh(TableScene scene) async {}

  @override
  Future<void> pause(bool paused) async {}

  @override
  Future<void> close() async {}
}

Future<void> _pump(WidgetTester tester, {required FakeEncounterRepository encounter, _Table? output}) async {
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/maps/m1',
    size: const Size(1600, 900),
    overrides: [
      fakeImageLoaderOverride(),
      mapsRepositoryProvider.overrideWithValue(
        FakeMapsRepository(isDm: true, maps: [makeMap(pins: [makePin(x: 0.5, y: 0.5)])]),
      ),
      loreRepositoryProvider.overrideWithValue(FakeLoreRepository(isDm: true)),
      encounterRepositoryProvider.overrideWithValue(encounter),
      if (output != null) projectorOutputProvider.overrideWithValue(output),
    ],
  );
}

FakeEncounterRepository _fight() => FakeEncounterRepository(
  activeId: 'jefe',
  combatants: [
    makeCreatureCombatant(id: 'jefe', name: 'Jefe goblin', initiative: 17, hitPointsMax: 21),
    makeCharacterCombatant(id: 'mirela', name: 'Mirela', initiative: 15),
  ],
);

/// Phase 45: the fight is run on the map table, with the map in the middle.
void main() {
  testWidgets('con combate, la iniciativa y la hoja quedan a los lados del mapa', (tester) async {
    await _pump(tester, encounter: _fight());

    expect(find.byKey(const Key('map-workbench')), findsOneWidget);
    expect(find.byKey(const Key('encounter-bar')), findsOneWidget);
    expect(find.textContaining('Turno de'), findsOneWidget);
    final panel = tester.getRect(find.byKey(const Key('encounter-panel')));
    final islands = tester.getRect(find.byKey(const Key('island-maps')));
    expect(islands.left, greaterThan(panel.right));
    expect(find.byKey(const Key('encounter-dock')), findsNothing);

    await tester.tap(find.byKey(const Key('combatant-row-jefe')));
    await tester.pumpAndSettle();
    final dock = tester.getRect(find.byKey(const Key('encounter-dock')));
    final table = tester.getRect(find.byKey(const Key('island-table')));
    expect(table.right, lessThan(dock.left));
    // Same width on both sides.
    expect(dock.width, panel.width);
    expect(find.byKey(const Key('sheet-name-jefe')), findsOneWidget);
    expect(find.byKey(const Key('map-canvas')), findsOneWidget);
  });

  testWidgets('con una hoja abierta, L sigue llevando solo el mapa a la mesa', (tester) async {
    final output = _Table();
    await _pump(tester, encounter: _fight(), output: output);
    await tester.tap(find.byKey(const Key('combatant-row-jefe')));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.pumpAndSettle();

    expect(output.scenes, hasLength(1));
    expect(output.scenes.single.mapId, 'm1');
  });

  testWidgets('sin combate la iniciativa está plegada y se abre desde la barra', (tester) async {
    await _pump(tester, encounter: FakeEncounterRepository());

    expect(find.byKey(const Key('encounter-panel')), findsNothing);
    expect(find.byKey(const Key('encounter-start')), findsOneWidget);

    await tester.tap(find.byKey(const Key('encounter-toggle-panel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('encounter-panel')), findsOneWidget);
    expect(find.text('Nadie en combate'), findsOneWidget);
    expect(find.byKey(const Key('encounter-add-creature')), findsOneWidget);
  });
}
