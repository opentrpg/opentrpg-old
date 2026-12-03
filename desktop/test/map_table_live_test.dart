import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';

import 'map_table_helpers.dart';

void main() {
  group('the table', () {
    testWidgets('"Bring to the table" is the only thing that changes what it shows', (
      tester,
    ) async {
      final output = FakeProjectorOutput();
      final container = await pumpTable(tester, output: output);
      TableProjectorState state() => container.read(tableProjectorProvider);

      await tester.tap(find.byKey(const Key('table-power')));
      await tester.pumpAndSettle();
      expect(output.opened, 1);
      expect(state().open, isTrue);
      expect(state().live, isNull);

      await tester.dragFrom(
        tester.getRect(find.byKey(const Key('map-canvas'))).center,
        const Offset(-60, 20),
      );
      await tester.pumpAndSettle();
      await pressKey(tester, LogicalKeyboardKey.keyR);
      await strokeAcross(tester);
      await tester.pump(const Duration(seconds: 1));
      await pressKey(tester, LogicalKeyboardKey.keyV);
      expect(output.scenes, isEmpty);
      expect(state().live, isNull);

      await pressKey(tester, LogicalKeyboardKey.keyL);
      expect(output.scenes, hasLength(1));
      final scene = output.scenes.single;
      expect(scene.mapId, 'm1');
      expect(scene.fog, isNotNull);
      expect(FogMask.tryDecode(scene.fog!)!.at(100, 50), FogMask.revealed);
      expect(scene.pins.single.title, 'Puente');
      expect(state().live, same(scene));
      expect(find.byKey(const Key('table-live')), findsOneWidget);
      expect(find.byKey(const Key('table-live-border')), findsOneWidget);

      await tester.tap(find.byKey(const Key('workbench-map-m2')));
      await tester.pumpAndSettle();
      expect(output.scenes, hasLength(1));
      expect(state().live?.mapId, 'm1');
      expect(find.byKey(const Key('table-live')), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(const Key('table-status'))).data,
        contains('not what you see'),
      );

      await pressKey(tester, LogicalKeyboardKey.keyB);
      expect(output.pauses, [true]);
      expect(state().paused, isTrue);
      expect(state().live?.mapId, 'm1');
      await pressKey(tester, LogicalKeyboardKey.keyB);
      expect(output.pauses, [true, false]);
      expect(output.scenes, hasLength(1));
    });

    testWidgets('with the map on the table, the fog and the framing arrive live', (tester) async {
      final output = FakeProjectorOutput();
      final container = await pumpTable(tester, output: output);
      TableProjectorState state() => container.read(tableProjectorProvider);

      await pressKey(tester, LogicalKeyboardKey.keyL);
      expect(output.scenes, hasLength(1));
      final brought = output.scenes.single;
      expect(find.byKey(const Key('table-live-border')), findsOneWidget);

      await pressKey(tester, LogicalKeyboardKey.keyR);
      await strokeAcross(tester);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(output.scenes, hasLength(1));
      expect(output.refreshes, isNotEmpty);
      final refreshed = output.refreshes.last;
      expect(refreshed.view, brought.view);
      expect(refreshed.fog, isNot(brought.fog));
      expect(state().live, same(refreshed));
      expect(find.byKey(const Key('table-live-border')), findsOneWidget);

      await pressKey(tester, LogicalKeyboardKey.keyV);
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
        'Live on the table: ${brought.mapName}',
      );
    });

    testWidgets('with another map open, the zoom does not move the table', (tester) async {
      final output = FakeProjectorOutput();
      final container = await pumpTable(tester, output: output);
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

    testWidgets('the station preferences do not change the table: view as players', (tester) async {
      final output = FakeProjectorOutput();
      final container = await pumpTable(tester, output: output);
      await pressKey(tester, LogicalKeyboardKey.keyJ);
      await pressKey(tester, LogicalKeyboardKey.keyJ);
      expect(output.scenes, isEmpty);
      expect(container.read(tableProjectorProvider).live, isNull);
    });
  });
}
