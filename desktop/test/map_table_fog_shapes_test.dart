import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';

import '../../app/test/helpers/content_fakes.dart';
import 'map_table_helpers.dart';

Offset _at(WidgetTester tester, double x, double y) {
  final canvas = tester.getRect(find.byKey(const Key('map-canvas')));
  return Offset(canvas.left + canvas.width * x, canvas.top + canvas.height * y);
}

Future<FogMask> _saved(WidgetTester tester, FakeMapsRepository maps) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  return FogMask.tryDecode(maps.fogPuts.last.png)!;
}

void main() {
  group('fog shapes', () {
    testWidgets('Reveal drags a rectangle that clears exactly that area', (tester) async {
      final maps = tableMaps();
      await pumpTable(tester, maps: maps);
      await pressKey(tester, LogicalKeyboardKey.keyR);
      expect(find.byKey(const Key('brush-cursor')), findsNothing);

      final gesture = await tester.startGesture(_at(tester, 0.25, 0.25));
      await gesture.moveTo(_at(tester, 0.75, 0.75));
      await tester.pump();
      expect(find.byKey(const Key('fog-rect-draft')), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(find.byKey(const Key('fog-rect-draft')), findsNothing);

      final sent = await _saved(tester, maps);
      expect(maps.fogPuts.single.ifMatch, MapsRepository.fogETag(3));
      expect(sent.at(100, 50), FogMask.revealed);
      expect(sent.at(60, 30), FogMask.revealed);
      expect(sent.at(30, 50), FogMask.covered);
      expect(sent.at(170, 50), FogMask.covered);
      expect(sent.at(100, 10), FogMask.covered);
      expect(sent.at(100, 90), FogMask.covered);

      await pressKey(tester, LogicalKeyboardKey.keyC);
      await tester.dragFrom(_at(tester, 0.4, 0.4), _at(tester, 0.6, 0.6) - _at(tester, 0.4, 0.4));
      await tester.pumpAndSettle();
      final covered = await _saved(tester, maps);
      expect(covered.at(100, 50), FogMask.covered);
      expect(covered.at(60, 30), FogMask.revealed);
    });

    testWidgets('Cover all covers the whole map again and Undo brings it back', (tester) async {
      final maps = tableMaps();
      await pumpTable(tester, maps: maps);
      await pressKey(tester, LogicalKeyboardKey.keyR);
      await tester.dragFrom(_at(tester, 0.3, 0.3), _at(tester, 0.7, 0.7) - _at(tester, 0.3, 0.3));
      await tester.pumpAndSettle();
      expect((await _saved(tester, maps)).at(100, 50), FogMask.revealed);

      expect(find.text('Cover all'), findsOneWidget);
      await tester.tap(find.byKey(const Key('fog-cover-all')));
      final all = await _saved(tester, maps);
      expect(all.pixels.every((v) => v == FogMask.covered), isTrue);

      await pressKey(tester, LogicalKeyboardKey.keyZ, control: true);
      expect((await _saved(tester, maps)).at(100, 50), FogMask.revealed);
      expect(maps.fogPuts, hasLength(3));
    });
  });
}
