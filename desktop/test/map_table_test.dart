import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/fog_brush.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/table_shortcuts.dart';

// The fakes and the real-app pump of the Android host's tests: the desktop
// shares them instead of copying them.
import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/content_fakes.dart';

/// The table as a test sees it: what reached it, in order.
class FakeProjectorOutput implements ProjectorOutput {
  final List<TableScene> scenes = [];
  final List<TableScene> refreshes = [];
  final List<bool> pauses = [];
  int opened = 0;
  int closedCount = 0;
  final _closed = StreamController<void>.broadcast();

  @override
  Stream<void> get closed => _closed.stream;

  @override
  Future<void> open() async => opened++;

  @override
  Future<void> show(TableScene scene) async => scenes.add(scene);

  @override
  Future<void> refresh(TableScene scene) async => refreshes.add(scene);

  final List<Rect> views = [];

  @override
  Future<void> reframe(Rect view) async => views.add(view);

  @override
  Future<void> pause(bool paused) async => pauses.add(paused);

  @override
  Future<void> close() async => closedCount++;
}

const _desktop = Size(1400, 900);

FakeMapsRepository _maps() => FakeMapsRepository(
  isDm: true,
  maps: [
    makeMap(
      fogVersion: 3,
      pins: [
        makePin(x: 0.25, y: 0.5),
        makePin(id: 'p2', x: 0.55, y: 0.5, title: 'Puente'),
      ],
    ),
    makeMap(id: 'm2', name: 'Puerto Sombrío'),
  ],
  fogs: {'m1': MapFogImage(FogMask.filled(200, 2, FogMask.covered).encodePng(), etag: '"fog-3"')},
);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  FakeMapsRepository? maps,
  FakeProjectorOutput? output,
}) async {
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/maps/m1',
    size: _desktop,
    overrides: [
      fakeImageLoaderOverride(),
      mapsRepositoryProvider.overrideWithValue(maps ?? _maps()),
      loreRepositoryProvider.overrideWithValue(FakeLoreRepository(isDm: true)),
      if (output != null) projectorOutputProvider.overrideWithValue(output),
    ],
  );
  return ProviderScope.containerOf(tester.element(find.byKey(const Key('map-workbench'))));
}

MapTool _tool(WidgetTester tester) =>
    tester.widget<SegmentedButton<MapTool>>(find.byType(SegmentedButton<MapTool>)).selected.single;

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key, {bool control = false}) async {
  if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

/// A stroke across the middle of the map.
Future<void> _stroke(WidgetTester tester) async {
  final canvas = tester.getRect(find.byKey(const Key('map-canvas')));
  await tester.dragFrom(canvas.center, const Offset(120, 0));
  await tester.pumpAndSettle();
}

/// Phase 42: on the desktop the map takes the window, with its tools in
/// islands, single-key shortcuts, the fog brush and the table.
void main() {
  group('mapa con islas', () {
    testWidgets('el DM a 1400 dp ve el mapa a pantalla completa con sus islas', (tester) async {
      await _pump(tester, output: FakeProjectorOutput());
      expect(find.byKey(const Key('map-workbench')), findsOneWidget);
      expect(find.byKey(const Key('island-maps')), findsOneWidget);
      expect(find.byKey(const Key('island-tools')), findsOneWidget);
      expect(find.byKey(const Key('island-table')), findsOneWidget);
      for (final tool in ['move', 'pin', 'reveal', 'cover', 'undo']) {
        expect(find.byKey(Key('tool-$tool')), findsOneWidget);
      }
      // The list of maps switches the map in the same window.
      await tester.tap(find.byKey(const Key('workbench-map-m2')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('workbench-map-name'))).data,
        'Puerto Sombrío',
      );
    });

    testWidgets('sin mesa en el dispositivo no hay "Llevar a la mesa"', (tester) async {
      await _pump(tester);
      expect(find.byKey(const Key('table-bring')), findsNothing);
      expect(find.byKey(const Key('map-view-as-players')), findsOneWidget);
    });
  });

  group('atajos', () {
    testWidgets('una letra cambia de herramienta', (tester) async {
      await _pump(tester);
      expect(_tool(tester), MapTool.move);
      await _key(tester, LogicalKeyboardKey.keyR);
      expect(_tool(tester), MapTool.reveal);
      expect(find.byKey(const Key('brush-size')), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.keyC);
      expect(_tool(tester), MapTool.cover);
      await _key(tester, LogicalKeyboardKey.keyV);
      expect(_tool(tester), MapTool.move);
    });

    testWidgets('con el foco en un campo las letras escriben y no cambian la herramienta', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('workbench-map-search')));
      await tester.pumpAndSettle();
      expect(textFieldHasFocus(), isTrue);
      await _key(tester, LogicalKeyboardKey.keyR);
      await _key(tester, LogicalKeyboardKey.keyC);
      expect(_tool(tester), MapTool.move);

      // A click on the map takes the keys back.
      await tester.tapAt(
        tester.getRect(find.byKey(const Key('map-canvas'))).topRight - const Offset(40, -40),
      );
      await tester.pumpAndSettle();
      expect(textFieldHasFocus(), isFalse);
      await _key(tester, LogicalKeyboardKey.keyR);
      expect(_tool(tester), MapTool.reveal);
    });

    testWidgets('mantener B pausa la mesa una sola vez; ] sí se repite', (tester) async {
      final output = FakeProjectorOutput();
      final container = await _pump(tester, output: output);
      await tester.tap(find.byKey(const Key('table-power')));
      await tester.pumpAndSettle();

      // Holding B: one key down and the key repeats of the system.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyB);
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyB);
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyB);
      await tester.pumpAndSettle();
      expect(output.pauses, [true]);
      expect(container.read(tableProjectorProvider).paused, isTrue);

      // The brush size does follow the held key.
      await _key(tester, LogicalKeyboardKey.keyR);
      String brush() => tester.widget<Text>(find.byKey(const Key('brush-size'))).data!;
      final sizes = {brush()};
      await tester.sendKeyDownEvent(LogicalKeyboardKey.bracketRight);
      await tester.pump();
      sizes.add(brush());
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.bracketRight);
      await tester.pump();
      sizes.add(brush());
      await tester.sendKeyUpEvent(LogicalKeyboardKey.bracketRight);
      await tester.pumpAndSettle();
      expect(sizes, hasLength(3));
    });

    testWidgets('"?" abre la hoja de atajos generada desde el registro', (tester) async {
      await _pump(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.f1);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('table-shortcuts-sheet')), findsOneWidget);
      for (final shortcut in tableShortcuts) {
        expect(find.byKey(Key('table-shortcut-${shortcut.command.name}')), findsOneWidget);
      }
    });
  });

  group('pincel de niebla', () {
    testWidgets('pintar envía la máscara con If-Match y [ ] cambian el pincel', (tester) async {
      final maps = _maps();
      await _pump(tester, maps: maps);
      await _key(tester, LogicalKeyboardKey.keyR);
      final size = tester.widget<Text>(find.byKey(const Key('brush-size'))).data;
      await _key(tester, LogicalKeyboardKey.bracketRight);
      expect(tester.widget<Text>(find.byKey(const Key('brush-size'))).data, isNot(size));

      await _stroke(tester);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final put = maps.fogPuts.single;
      expect(put.mapId, 'm1');
      expect(put.ifMatch, MapsRepository.fogETag(3));
      final sent = FogMask.tryDecode(put.png)!;
      expect((sent.width, sent.height), (200, 100));
      // The middle of the map (where the stroke went) is revealed; a corner is not.
      expect(sent.at(100, 50), FogMask.revealed);
      expect(sent.at(2, 2), FogMask.covered);
      expect(find.text('Niebla guardada'), findsOneWidget);

      // Ctrl+Z undoes the stroke and saves again, on the new revision.
      await _key(tester, LogicalKeyboardKey.keyZ, control: true);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(maps.fogPuts, hasLength(2));
      expect(maps.fogPuts.last.ifMatch, MapsRepository.fogETag(4));
      expect(FogMask.tryDecode(maps.fogPuts.last.png)!.at(100, 50), FogMask.covered);
    });

    testWidgets('un 412 recarga el mapa y avisa', (tester) async {
      final maps = _maps()..conflictNextFog = true;
      await _pump(tester, maps: maps);
      final before = maps.requested.length;
      await _key(tester, LogicalKeyboardKey.keyC);
      await _stroke(tester);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(maps.fogPuts.single.ifMatch, MapsRepository.fogETag(3));
      expect(find.byKey(const Key('fog-conflict')), findsOneWidget);
      expect(maps.requested.length, greaterThan(before));
    });
  });

  group('la mesa', () {
    testWidgets('"Llevar a la mesa" es lo único que cambia lo que muestra', (tester) async {
      final output = FakeProjectorOutput();
      final container = await _pump(tester, output: output);
      TableProjectorState state() => container.read(tableProjectorProvider);

      // Turning it on shows the waiting screen: no scene.
      await tester.tap(find.byKey(const Key('table-power')));
      await tester.pumpAndSettle();
      expect(output.opened, 1);
      expect(state().open, isTrue);
      expect(state().live, isNull);

      // Moving the camera, painting fog, switching maps: nothing reaches it.
      await tester.dragFrom(
        tester.getRect(find.byKey(const Key('map-canvas'))).center,
        const Offset(-60, 20),
      );
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.keyR);
      await _stroke(tester);
      await tester.pump(const Duration(seconds: 1));
      await _key(tester, LogicalKeyboardKey.keyV);
      expect(output.scenes, isEmpty);
      expect(state().live, isNull);

      // L brings exactly what the DM sees.
      await _key(tester, LogicalKeyboardKey.keyL);
      expect(output.scenes, hasLength(1));
      final scene = output.scenes.single;
      expect(scene.mapId, 'm1');
      expect(scene.fog, isNotNull);
      expect(FogMask.tryDecode(scene.fog!)!.at(100, 50), FogMask.revealed);
      // Only the pins the players would get: the one still under the fog stays
      // in the DM's window.
      expect(scene.pins.single.title, 'Puente');
      expect(state().live, same(scene));
      expect(find.byKey(const Key('table-live')), findsOneWidget);
      expect(find.byKey(const Key('table-live-border')), findsOneWidget);

      // Another map in the DM's window: the table keeps the first one.
      await tester.tap(find.byKey(const Key('workbench-map-m2')));
      await tester.pumpAndSettle();
      expect(output.scenes, hasLength(1));
      expect(state().live?.mapId, 'm1');
      expect(find.byKey(const Key('table-live')), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(const Key('table-status'))).data,
        contains('no es lo que ves'),
      );

      // B covers the table without changing the scene, and uncovers it.
      await _key(tester, LogicalKeyboardKey.keyB);
      expect(output.pauses, [true]);
      expect(state().paused, isTrue);
      expect(state().live?.mapId, 'm1');
      await _key(tester, LogicalKeyboardKey.keyB);
      expect(output.pauses, [true, false]);
      expect(output.scenes, hasLength(1));
    });

    testWidgets('con el mapa en la mesa, la niebla y el encuadre llegan en vivo', (tester) async {
      final output = FakeProjectorOutput();
      final container = await _pump(tester, output: output);
      TableProjectorState state() => container.read(tableProjectorProvider);

      await _key(tester, LogicalKeyboardKey.keyL);
      expect(output.scenes, hasLength(1));
      final brought = output.scenes.single;
      expect(find.byKey(const Key('table-live-border')), findsOneWidget);

      // Painting on the map that is on the TV reaches it at once, with the
      // framing that was brought and without sending the image again.
      await _key(tester, LogicalKeyboardKey.keyR);
      await _stroke(tester);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(output.scenes, hasLength(1));
      expect(output.refreshes, isNotEmpty);
      final refreshed = output.refreshes.last;
      expect(refreshed.view, brought.view);
      expect(refreshed.fog, isNot(brought.fog));
      expect(state().live, same(refreshed));
      expect(find.byKey(const Key('table-live-border')), findsOneWidget);

      // Zooming and panning reach the TV at once, without sending the image
      // or the fog again: the DM sees what the table shows.
      await _key(tester, LogicalKeyboardKey.keyV);
      final sent = output.refreshes.length;
      final center = tester.getRect(find.byKey(const Key('map-canvas'))).center;
      tester.binding.handlePointerEvent(
        PointerScrollEvent(position: center, scrollDelta: const Offset(0, -400)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(output.views, isNotEmpty);
      final zoomed = output.views.last;
      expect(zoomed.width, lessThan(brought.view.width));
      await tester.dragFrom(
        tester.getRect(find.byKey(const Key('map-canvas'))).center,
        const Offset(-80, 30),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(output.views.last, isNot(zoomed));
      expect(state().live!.view, output.views.last);
      expect(output.refreshes, hasLength(sent));
      expect(output.scenes, hasLength(1));
      expect(
        tester.widget<Text>(find.byKey(const Key('table-status'))).data,
        'En vivo en la mesa: ${brought.mapName}',
      );
    });

    testWidgets('con otro mapa abierto, el zoom no mueve la mesa', (tester) async {
      final output = FakeProjectorOutput();
      final container = await _pump(tester, output: output);
      await container.read(tableProjectorProvider.notifier).open();
      await tester.pumpAndSettle();

      final center = tester.getRect(find.byKey(const Key('map-canvas'))).center;
      tester.binding.handlePointerEvent(
        PointerScrollEvent(position: center, scrollDelta: const Offset(0, -400)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(output.views, isEmpty);
      expect(output.scenes, isEmpty);
    });

    testWidgets('las preferencias del puesto no cambian la mesa: ver como jugadores', (
      tester,
    ) async {
      final output = FakeProjectorOutput();
      final container = await _pump(tester, output: output);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(output.scenes, isEmpty);
      expect(container.read(tableProjectorProvider).live, isNull);
    });
  });

  group('árbol de mapas', () {
    FakeMapsRepository tree() => FakeMapsRepository(
      isDm: true,
      maps: [
        makeMap(id: 'mundo', name: 'Thar', pins: [makePin(id: 'a', x: 0.3, y: 0.3, linkedMapId: 'ciudad')]),
        makeMap(id: 'ciudad', name: 'Puerto Sombrío', pins: [
          makePin(id: 'b', x: 0.5, y: 0.5, linkedMapId: 'taberna'),
          makePin(id: 'c', x: 0.6, y: 0.6, linkedMapId: 'mundo'),
        ]),
        makeMap(id: 'taberna', name: 'El Ancla'),
        makeMap(id: 'suelto', name: 'Bosque'),
      ],
    );

    Future<void> pumpTree(WidgetTester tester, String mapId) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/maps/$mapId',
        size: _desktop,
        overrides: [
          fakeImageLoaderOverride(),
          mapsRepositoryProvider.overrideWithValue(tree()),
          loreRepositoryProvider.overrideWithValue(FakeLoreRepository(isDm: true)),
        ],
      );
    }

    double indent(WidgetTester tester, String id) =>
        tester.getTopLeft(find.descendant(of: find.byKey(Key('workbench-map-$id')), matching: find.text(
          {'mundo': 'Thar', 'ciudad': 'Puerto Sombrío', 'taberna': 'El Ancla', 'suelto': 'Bosque'}[id]!,
        ))).dx;

    testWidgets('la lista sale en árbol y arriba la ruta del mapa abierto', (tester) async {
      await pumpTree(tester, 'taberna');

      expect(indent(tester, 'ciudad'), greaterThan(indent(tester, 'mundo')));
      expect(indent(tester, 'taberna'), greaterThan(indent(tester, 'ciudad')));
      expect(indent(tester, 'suelto'), indent(tester, 'mundo'));
      expect(
        tester.getTopLeft(find.byKey(const Key('workbench-map-taberna'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('workbench-map-suelto'))).dy),
      );

      expect(find.byKey(const Key('workbench-path-mundo')), findsOneWidget);
      expect(find.byKey(const Key('workbench-path-ciudad')), findsOneWidget);
      await tester.tap(find.byKey(const Key('workbench-path-mundo')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('workbench-map-name'))).data, 'Thar');
      expect(find.byKey(const Key('workbench-path')), findsNothing);
    });

    testWidgets('clic derecho elige de qué mapa cuelga, y se puede volver a lo automático', (tester) async {
      await pumpTree(tester, 'mundo');

      await tester.tap(find.byKey(const Key('workbench-map-suelto')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-parent-dialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('map-parent-taberna')));
      await tester.pumpAndSettle();
      expect(indent(tester, 'suelto'), greaterThan(indent(tester, 'taberna')));

      // A map cannot hang from one below it: the city is not offered for the world.
      await tester.tap(find.byKey(const Key('workbench-map-mundo')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-parent-ciudad')), findsNothing);
      await tester.tap(find.byKey(const Key('map-parent-auto')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('workbench-map-suelto')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map-parent-auto')));
      await tester.pumpAndSettle();
      expect(indent(tester, 'suelto'), indent(tester, 'mundo'));
    });

    testWidgets('el clic derecho también oculta un mapa a los jugadores y lo vuelve a mostrar, '
        'con advertencia', (tester) async {
      await pumpTree(tester, 'mundo');
      Finder badge(String id) =>
          find.descendant(of: find.byKey(Key('workbench-map-$id')), matching: find.text('DM only'));
      expect(badge('suelto'), findsNothing);

      await tester.tap(find.byKey(const Key('workbench-map-suelto')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Ocultar a los jugadores'), findsOneWidget);
      await tester.tap(find.byKey(const Key('map-visibility-toggle')));
      await tester.pumpAndSettle();
      // The warning first: cancelling leaves it as it was.
      expect(find.text('Ocultar «Bosque» a los jugadores'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(badge('suelto'), findsNothing);

      await tester.tap(find.byKey(const Key('workbench-map-suelto')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map-visibility-toggle')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();
      expect(badge('suelto'), findsOneWidget);

      await tester.tap(find.byKey(const Key('workbench-map-suelto')), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Mostrar a los jugadores'), findsOneWidget);
      await tester.tap(find.byKey(const Key('map-visibility-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Mostrar «Bosque» a los jugadores'), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();
      expect(badge('suelto'), findsNothing);
    });
  });
}
