import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';
import 'package:opentrpg_desktop/projector/projector_app.dart';

import '../../app/test/helpers/content_fakes.dart' show tinyPng;

TableScene _scene() => TableScene(
  mapId: 'm1',
  mapName: 'Costa de las Brumas',
  aspectRatio: 2,
  image: tinyPng,
  fog: FogMask.filled(64, 2, FogMask.covered).encodePng(),
  view: const Rect.fromLTRB(0.25, 0.25, 0.75, 0.75),
  pins: const [TableScenePin(x: 0.5, y: 0.5, title: 'Puente', icon: 'city')],
  signature: 'm1|1',
);

Future<ProjectorScreenState> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.dark(), home: const ProjectorScreen(listen: false)),
  );
  return tester.state<ProjectorScreenState>(find.byType(ProjectorScreen));
}

/// Phase 42: the table window (TV or projector) shows only what the DM's
/// window sends it, and nothing until then.
void main() {
  test('la escena viaja entera por el canal entre ventanas', () {
    final scene = _scene();
    final back = TableScene.fromMap(
      const StandardMessageCodec().decodeMessage(
        const StandardMessageCodec().encodeMessage(scene.toMap()),
      ) as Map<Object?, Object?>,
    );
    expect(back.mapId, 'm1');
    expect(back.mapName, 'Costa de las Brumas');
    expect(back.view, scene.view);
    expect(back.image, scene.image);
    expect(back.fog, scene.fog);
    expect(back.pins.single.title, 'Puente');
    expect(back.signature, 'm1|1');
  });

  testWidgets('sin escena, la mesa espera y no muestra nada del mapa', (tester) async {
    await _pump(tester);
    expect(find.byKey(const Key('table-waiting')), findsOneWidget);
    expect(find.byKey(const Key('table-scene-m1')), findsNothing);
    expect(find.byKey(const Key('table-hint')), findsOneWidget);
  });

  testWidgets('muestra la escena recibida, la pausa y vuelve a la espera al reiniciar', (
    tester,
  ) async {
    final screen = await _pump(tester);
    await screen.handle(MethodCall('scene', _scene().toMap()));
    await tester.pump();
    expect(find.byKey(const Key('table-scene-m1')), findsOneWidget);
    expect(find.text('Puente'), findsOneWidget);
    expect(find.byKey(const Key('table-hint')), findsNothing);

    await screen.handle(const MethodCall('pause', true));
    await tester.pump();
    expect(find.byKey(const Key('table-waiting')), findsOneWidget);
    expect(find.text('Puente'), findsNothing);

    await screen.handle(const MethodCall('pause', false));
    await tester.pump();
    expect(find.byKey(const Key('table-scene-m1')), findsOneWidget);

    await screen.handle(const MethodCall('reset'));
    await tester.pump();
    expect(find.byKey(const Key('table-waiting')), findsOneWidget);
  });

  testWidgets('el contenido en vivo cambia los puntos sin tocar la imagen ni el encuadre', (
    tester,
  ) async {
    final screen = await _pump(tester);
    final scene = _scene();
    await screen.handle(MethodCall('scene', scene.toMap()));
    await tester.pump();
    final updated = scene.withContent(
      fog: scene.fog,
      pins: const [TableScenePin(x: 0.7, y: 0.3, title: 'Faro', icon: 'tower')],
      signature: 'm1|2',
    );
    final message = const StandardMessageCodec().decodeMessage(
      const StandardMessageCodec().encodeMessage(updated.contentMap()),
    );
    await screen.handle(MethodCall('content', message));
    await tester.pump();
    expect(find.text('Faro'), findsOneWidget);
    expect(find.text('Puente'), findsNothing);
    expect(find.byKey(const Key('table-scene-m1')), findsOneWidget);
  });

  testWidgets('el encuadre en vivo acerca el mapa sin cambiar la escena', (tester) async {
    final screen = await _pump(tester);
    await screen.handle(MethodCall('scene', _scene().toMap()));
    await tester.pump();
    final scene = find.byKey(const Key('table-scene-m1'));
    double mapWidth() => tester.getSize(find.descendant(of: scene, matching: find.byType(Positioned)).first).width;
    final before = mapWidth();

    await screen.handle(const MethodCall('view', <Object>[0.4, 0.4, 0.6, 0.6]));
    await tester.pump();
    expect(scene, findsOneWidget);
    expect(mapWidth(), greaterThan(before * 1.5));
  });

  testWidgets('el contenido en vivo sin escena no muestra nada', (tester) async {
    final screen = await _pump(tester);
    await screen.handle(MethodCall('content', _scene().contentMap()));
    await tester.pump();
    expect(find.byKey(const Key('table-waiting')), findsOneWidget);
  });

  testWidgets('F11 pide la pantalla completa y oculta la ayuda', (tester) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('opentrpg/window'),
      (call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('opentrpg/window'),
        null,
      ),
    );
    await _pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.f11);
    await tester.pump();
    expect(calls.single.method, 'setFullScreen');
    expect(calls.single.arguments, isTrue);
    expect(find.byKey(const Key('table-hint')), findsNothing);
  });
}
