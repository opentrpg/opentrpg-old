import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';

import 'map_table_helpers.dart';

void main() {
  group('fog brush', () {
    testWidgets('painting sends the mask with If-Match and [ ] change the brush', (tester) async {
      final maps = tableMaps();
      await pumpTable(tester, maps: maps);
      await pressKey(tester, LogicalKeyboardKey.keyR);
      await useBrush(tester);
      final size = tester.widget<Text>(find.byKey(const Key('brush-size'))).data;
      await pressKey(tester, LogicalKeyboardKey.bracketRight);
      expect(tester.widget<Text>(find.byKey(const Key('brush-size'))).data, isNot(size));

      await strokeAcross(tester);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final put = maps.fogPuts.single;
      expect(put.mapId, 'm1');
      expect(put.ifMatch, MapsRepository.fogETag(3));
      final sent = FogMask.tryDecode(put.png)!;
      expect((sent.width, sent.height), (200, 100));
      expect(sent.at(100, 50), FogMask.revealed);
      expect(sent.at(2, 2), FogMask.covered);
      expect(find.text('Fog saved'), findsOneWidget);

      await pressKey(tester, LogicalKeyboardKey.keyZ, control: true);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(maps.fogPuts, hasLength(2));
      expect(maps.fogPuts.last.ifMatch, MapsRepository.fogETag(4));
      expect(FogMask.tryDecode(maps.fogPuts.last.png)!.at(100, 50), FogMask.covered);
    });

    testWidgets('a 412 reloads the map and warns', (tester) async {
      final maps = tableMaps()..conflictNextFog = true;
      await pumpTable(tester, maps: maps);
      final before = maps.requested.length;
      await pressKey(tester, LogicalKeyboardKey.keyC);
      await strokeAcross(tester);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(maps.fogPuts.single.ifMatch, MapsRepository.fogETag(3));
      expect(find.byKey(const Key('fog-conflict')), findsOneWidget);
      expect(maps.requested.length, greaterThan(before));
    });
  });
}
