import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/fog_brush.dart';
import 'package:flutter/services.dart';

import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/content_fakes.dart';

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

const desktopSize = Size(1400, 900);

FakeMapsRepository tableMaps() => FakeMapsRepository(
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

Future<ProviderContainer> pumpTable(
  WidgetTester tester, {
  FakeMapsRepository? maps,
  FakeProjectorOutput? output,
}) async {
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/maps/m1',
    size: desktopSize,
    overrides: [
      fakeImageLoaderOverride(),
      mapsRepositoryProvider.overrideWithValue(maps ?? tableMaps()),
      loreRepositoryProvider.overrideWithValue(FakeLoreRepository(isDm: true)),
      if (output != null) projectorOutputProvider.overrideWithValue(output),
    ],
  );
  return ProviderScope.containerOf(tester.element(find.byKey(const Key('map-workbench'))));
}

MapTool currentTool(WidgetTester tester) =>
    tester.widget<SegmentedButton<MapTool>>(find.byType(SegmentedButton<MapTool>)).selected.single;

Future<void> pressKey(WidgetTester tester, LogicalKeyboardKey key, {bool control = false}) async {
  if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

Future<void> useBrush(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('fog-shape-brush')));
  await tester.pumpAndSettle();
}

Future<void> strokeAcross(WidgetTester tester) async {
  await useBrush(tester);
  final canvas = tester.getRect(find.byKey(const Key('map-canvas')));
  await tester.dragFrom(canvas.center, const Offset(120, 0));
  await tester.pumpAndSettle();
}
