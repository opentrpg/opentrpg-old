import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';

import 'helpers/content_fakes.dart';

import 'lore_maps_library_data_fixtures.dart';
import 'lore_maps_library_fixtures.dart';

void main() {
  group('maps: fog', () {
    testWidgets('the fog is drawn opaque for the player', (tester) async {
      final repository = FakeMapsRepository(maps: [foggyMap], fogs: {'m1': halfFogImage});
      await pumpLoreMapsLibraryApp(tester, location: '/campaigns/c1/maps/m1', maps: repository);

      expect(repository.fogRequests, ['m1']);
      expect(find.byKey(const Key('map-fog')), findsOneWidget);
      expect(fogLayerOf(tester).opacity, 1);
      expect(fogLayerOf(tester).fog.png, halfFogImage.png);
      expect(find.byKey(const Key('map-view-as-players')), findsNothing);
    });

    testWidgets('without fog nothing is requested or drawn', (tester) async {
      final repository = FakeMapsRepository(maps: [makeMap()]);
      await pumpLoreMapsLibraryApp(tester, location: '/campaigns/c1/maps/m1', maps: repository);

      expect(repository.fogRequests, isEmpty);
      expect(find.byKey(const Key('map-fog')), findsNothing);
    });

    testWidgets('the DM sees the fog semi-transparent and can view as the players', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        role: CampaignRole.dm,
        maps: FakeMapsRepository(maps: [foggyMap], fogs: {'m1': halfFogImage}, isDm: true),
      );
      expect(fogLayerOf(tester).opacity, lessThan(1));
      for (final id in ['p1', 'p2', 'p3']) {
        expect(find.byKey(Key('map-pin-$id')), findsOneWidget);
      }

      await tester.tap(find.byKey(const Key('map-view-as-players')));
      await tester.pumpAndSettle();

      expect(fogLayerOf(tester).opacity, 1);
      expect(find.byKey(const Key('map-pin-p1')), findsNothing);
      expect(find.byKey(const Key('map-pin-p2')), findsNothing);
      expect(find.byKey(const Key('map-pin-p3')), findsOneWidget);
      expect(find.byKey(const Key('map-add-pin')), findsNothing);

      await tester.tap(find.byKey(const Key('map-view-as-players')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-pin-p1')), findsOneWidget);
    });

    testWidgets('"Niebla" paints the fog, saves it with If-Match and Undo reverts it', (
      tester,
    ) async {
      final repository = FakeMapsRepository(
        maps: [foggyMap],
        fogs: {'m1': halfFogImage},
        isDm: true,
      );
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        role: CampaignRole.dm,
        maps: repository,
      );
      expect(find.byKey(const Key('map-fog-bar')), findsNothing);

      await tester.tap(find.byKey(const Key('map-fog-mode')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-fog-bar')), findsOneWidget);
      expect(find.byKey(const Key('map-add-pin')), findsNothing);
      await tester.tap(find.byKey(const Key('map-fog-reveal')));
      await tester.tap(find.byKey(const Key('fog-shape-brush')));
      await tester.pumpAndSettle();

      final canvas = tester.getRect(find.byKey(const Key('map-canvas')));
      final from = Offset(canvas.left + canvas.width * 0.2, canvas.center.dy);
      final gesture = await tester.startGesture(from);
      await gesture.moveBy(Offset(canvas.width * 0.1, 0));
      await gesture.up();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final put = repository.fogPuts.single;
      expect(put.mapId, 'm1');
      expect(put.ifMatch, MapsRepository.fogETag(3));
      final sent = FogMask.tryDecode(put.png)!;
      final w = sent.width, h = sent.height;
      expect(sent.at(w ~/ 4, h ~/ 2), lessThan(FogMask.hiddenThreshold));
      expect(sent.at(0, 0), FogMask.covered);
      expect(find.text('Fog saved'), findsOneWidget);

      await tester.tap(find.byKey(const Key('map-fog-undo')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(repository.fogPuts, hasLength(2));
      expect(FogMask.tryDecode(repository.fogPuts.last.png)!.at(w ~/ 4, h ~/ 2), FogMask.covered);

      await tester.ensureVisible(find.byKey(const Key('map-fog-done')));
      await tester.tap(find.byKey(const Key('map-fog-done')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-fog-bar')), findsNothing);
      expect(find.byKey(const Key('map-add-pin')), findsOneWidget);
    });

    testWidgets('the player has no "Niebla"', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        maps: FakeMapsRepository(maps: [foggyMap], fogs: {'m1': halfFogImage}),
      );
      expect(find.byKey(const Key('map-fog-mode')), findsNothing);
    });

    testWidgets('"View as players" closes the fog brush', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        role: CampaignRole.dm,
        maps: FakeMapsRepository(maps: [foggyMap], fogs: {'m1': halfFogImage}, isDm: true),
      );
      await tester.tap(find.byKey(const Key('map-fog-mode')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-fog-bar')), findsOneWidget);
      await tester.tap(find.byKey(const Key('map-view-as-players')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-fog-bar')), findsNothing);
      expect(fogLayerOf(tester).opacity, 1);
    });
  });
}
