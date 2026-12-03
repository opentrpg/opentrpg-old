import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/files/file_disk_cache.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/core/realtime/realtime_provider.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_core/features/maps/data/models.dart' show PinDraft;
import 'package:opentrpg_core/features/maps/ui/map_viewer_page.dart';

import 'helpers/content_fakes.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';

import 'lore_maps_library_adapters_fixtures.dart';
import 'lore_maps_library_data_fixtures.dart';
import 'lore_maps_library_fixtures.dart';

void main() {
  group('maps: events and data', () {
    testWidgets('map.updated and map.fog.updated request the map and its fog again', (
      tester,
    ) async {
      final hub = FakeRealtimeHub();
      final repository = FakeMapsRepository(maps: [mapWithPins]);
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/maps/m1',
        maps: repository,
        hub: hub,
      );
      final container = ProviderScope.containerOf(tester.element(find.byType(MapViewerPage)));
      final link = container.listen(campaignRealtimeProvider('c1'), (_, _) {});
      addTearDown(link.close);
      await tester.pumpAndSettle();
      final before = repository.requested.length;

      repository.maps[0] = mapWithPins.withPins([
        ...mapWithPins.pins,
        makePin(id: 'p9', title: 'Nuevo'),
      ]);
      hub.emitJson({'type': 'map.updated', 'campaignId': 'c1', 'entityId': 'm1'});
      await tester.pumpAndSettle();

      expect(repository.requested.length, greaterThan(before));
      expect(find.byKey(const Key('map-pin-p9')), findsOneWidget);

      repository.maps[0] = makeMap(fogVersion: 1, pins: mapWithPins.pins);
      repository.fogs['m1'] = halfFogImage;
      hub.emitJson({'type': 'map.fog.updated', 'campaignId': 'c1', 'entityId': 'm1'});
      await tester.pumpAndSettle();

      expect(repository.fogRequests, ['m1']);
      expect(find.byKey(const Key('map-fog')), findsOneWidget);
    });

    test('map events belong to the core', () {
      expect(
        CampaignEvent.fromJson({'type': 'map.updated', 'campaignId': 'c1', 'entityId': 'm1'}),
        isA<MapUpdated>().having((e) => e.entityId, 'entityId', 'm1'),
      );
      expect(
        CampaignEvent.fromJson({'type': 'map.fog.updated', 'campaignId': 'c1'}),
        isA<MapFogUpdated>(),
      );
    });

    test('FogMask decodes the five filters and applies the threshold of 140', () {
      final mask = FogMask.tryDecode(grayPng(13, 7, (x, y) => (x * 37 + y * 101) % 256))!;
      expect((mask.width, mask.height), (13, 7));
      for (var y = 0; y < 7; y++) {
        for (var x = 0; x < 13; x++) {
          expect(mask.at(x, y), (x * 37 + y * 101) % 256);
        }
      }

      final threshold = FogMask.tryDecode(grayPng(2, 1, (x, _) => x == 0 ? 140 : 139))!;
      expect(threshold.hides(0.25, 0.5), isTrue);
      expect(threshold.hides(0.75, 0.5), isFalse);
      expect(threshold.hides(1, 1), isFalse);

      expect(FogMask.tryDecode(grayPng(4, 4, (_, _) => 0, colorType: 6)), isNull);
      expect(FogMask.tryDecode(tinyPng), isNull);
    });

    test(
      'getFog revalidates with the ETag, uses the copy on 304 and offline, and 404 means no fog',
      () async {
        final adapter = FogAdapter();
        final dir = await Directory.systemTemp.createTemp('fog_cache_test');
        addTearDown(() => dir.delete(recursive: true));
        final repository = MapsRepository(
          ApiClient(
            baseUrl: testServerUrl,
            dio: Dio(BaseOptions(baseUrl: testServerUrl))..httpClientAdapter = adapter,
          ),
          FileDiskCache(directory: () async => dir),
        );
        final png = grayPng(4, 2, (_, _) => 255);

        adapter.next = (200, png, '"fog-1"');
        final first = await repository.getFog('m1');
        expect(first!.png, png);
        expect(first.etag, '"fog-1"');
        expect(adapter.requests.single.path, '/api/v1/maps/m1/fog');
        expect(adapter.requests.single.headers['If-None-Match'], isNull);

        adapter.next = (304, Uint8List(0), null);
        final revalidated = await repository.getFog('m1');
        expect(adapter.requests.last.headers['If-None-Match'], '"fog-1"');
        expect(revalidated!.png, png);

        adapter.next = null; // No network.
        expect((await repository.getFog('m1'))!.png, png);

        adapter.next = (404, Uint8List(0), null);
        expect(await repository.getFog('m1'), isNull);
        adapter.next = (200, png, '"fog-5"');
        expect((await repository.getFog('m1'))!.etag, '"fog-5"');
        expect(adapter.requests.last.headers['If-None-Match'], isNull);
      },
    );

    test('PinDraft sends linkedMapId (null removes it)', () {
      final draft = PinDraft.of(makePin(linkedMapId: 'm2'));
      expect(draft.toJson()['linkedMapId'], 'm2');
      expect(PinDraft.of(makePin()).toJson().containsKey('linkedMapId'), isTrue);
    });
  });
}
