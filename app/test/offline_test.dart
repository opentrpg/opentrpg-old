import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/cache/cache_database.dart';
import 'package:opentrpg_core/core/cache/response_cache.dart';
import 'package:opentrpg_core/core/cache/stale_data.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';

import 'helpers/offline_helpers.dart';

void main() {
  group('cache key', () {
    test('sorts the query and drops the nulls', () {
      expect(responseCacheKey('/api/v1/campaigns'), '/api/v1/campaigns');
      expect(
        responseCacheKey('/api/v1/systems/dnd5e/catalog/spells', {
          'search': 'bola fuego',
          'level': 3,
          'x': null,
        }),
        '/api/v1/systems/dnd5e/catalog/spells?level=3&search=bola+fuego',
      );
      expect(
        responseCacheKey('/a', {'b': 1, 'a': true}),
        responseCacheKey('/a', {'a': true, 'b': 1}),
      );
    });
  });

  group('getCached', () {
    late ScriptedAdapter adapter;
    late InMemoryResponseCache cache;
    late List<(String, DateTime?)> reports;
    late ApiClient client;

    setUp(() {
      adapter = ScriptedAdapter();
      cache = InMemoryResponseCache();
      reports = [];
      client = offlineClient(
        adapter,
        cache,
        onFreshness: (key, since) => reports.add((key, since)),
      );
    });

    test('with network it returns fresh data and stores it', () async {
      adapter.body = [offlineCampaignJson()];
      final result = await client.getCached('/api/v1/campaigns', parse: (json) => json as List);

      expect(result.isStale, isFalse);
      expect(result.data, hasLength(1));
      expect(cache.entries.keys, ['/api/v1/campaigns']);
      expect(reports.single, ('/api/v1/campaigns', null));
    });

    test('offline it returns the stored value marked as stale', () async {
      final fetchedAt = DateTime.utc(2026, 10, 1, 18);
      await cache.write('/api/v1/campaigns', jsonEncode([offlineCampaignJson()]), fetchedAt);
      adapter.offline = true;

      final result = await client.getCached('/api/v1/campaigns', parse: (json) => json as List);

      expect(result.isStale, isTrue);
      expect(result.fetchedAt, fetchedAt);
      expect(reports.single, ('/api/v1/campaigns', fetchedAt));
    });

    test('offline and without cache it propagates the error', () async {
      adapter.offline = true;
      await expectLater(
        client.getCached('/api/v1/campaigns', parse: (json) => json),
        throwsA(
          isA<DioException>().having((e) => e.type, 'type', DioExceptionType.connectionError),
        ),
      );
      expect(reports, isEmpty);
    });

    test('a server error does not use the cache', () async {
      await cache.write(
        '/api/v1/campaigns/c1',
        jsonEncode(offlineCampaignJson()),
        DateTime.utc(2026),
      );
      adapter
        ..status = 404
        ..body = {'title': 'Not found'};
      await expectLater(
        client.getCached('/api/v1/campaigns/c1', parse: (json) => json),
        throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 404)),
      );
    });

    test('the query is part of the key', () async {
      adapter.body = {'items': [], 'total': 0, 'page': 1, 'pageSize': 50};
      await client.getCached(
        '/api/v1/systems/dnd5e/catalog/spells',
        query: {'search': 'luz', 'page': 1, 'level': null},
        parse: (json) => json,
      );
      expect(cache.entries.keys, ['/api/v1/systems/dnd5e/catalog/spells?page=1&search=luz']);
      expect(adapter.requests.single.queryParameters, {'search': 'luz', 'page': 1});
    });
  });

  group('repositorio cacheado', () {
    test('returns the stored value when the network fails and marks isStale', () async {
      final adapter = ScriptedAdapter()..body = [offlineCampaignJson(name: 'Guardada')];
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final repository = CampaignsRepository(
        offlineClient(
          adapter,
          InMemoryResponseCache(),
          onFreshness: (key, since) =>
              container.read(staleDataProvider.notifier).report(key, since),
        ),
      );
      final scope = staleExact(CampaignsRepository.listPath);

      expect((await repository.list()).single.name, 'Guardada');
      expect(container.read(staleSinceProvider(scope)), isNull);

      adapter.offline = true;
      final offline = await repository.list();

      expect(offline.single.name, 'Guardada');
      expect(container.read(staleSinceProvider(scope)), isNotNull);
    });

    test('without cache it propagates the network error', () async {
      final adapter = ScriptedAdapter()..offline = true;
      final repository = CampaignsRepository(offlineClient(adapter, InMemoryResponseCache()));

      await expectLater(repository.get('c1'), throwsA(isA<DioException>()));
    });

    test('a read with network removes the stale mark', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final stale = container.read(staleDataProvider.notifier);
      final at = DateTime.utc(2026, 10, 1);
      stale.report('/api/v1/campaigns/c1', at);
      stale.report('/api/v1/campaigns/c1/lore', at.subtract(const Duration(hours: 1)));
      stale.report('/api/v1/campaigns', at);

      expect(
        container.read(staleSinceProvider(staleTree('/api/v1/campaigns/c1'))),
        at.subtract(const Duration(hours: 1)),
      );
      expect(container.read(staleSinceProvider(staleTree('/api/v1/campaigns/c2'))), isNull);
      expect(container.read(staleSinceProvider(staleExact('/api/v1/campaigns'))), at);

      stale.report('/api/v1/campaigns', null);
      expect(container.read(staleSinceProvider(staleExact('/api/v1/campaigns'))), isNull);
    });
  });

  group('ResponseCache on SQLite', () {
    test('reads, writes, clears by prefix and entirely', () async {
      final cache = DriftResponseCache(CacheDatabase(NativeDatabase.memory()), maxEntries: 2);
      addTearDown(cache.close);
      final at = DateTime.utc(2026, 10, 1, 12);

      await cache.write('/api/v1/campaigns/c1', '{"a":1}', at);
      await cache.write('/api/v1/campaigns/c1', '{"a":2}', at.add(const Duration(minutes: 1)));
      await cache.write('/api/v1/campaigns/C1/lore', '[]', at);
      await cache.write('/api/v1/systems/dnd5e/catalog/spells?level=1', '{}', at);

      final entry = await cache.read('/api/v1/campaigns/c1');
      expect(entry!.body, '{"a":2}');
      expect(entry.fetchedAt, at.add(const Duration(minutes: 1)));

      await cache.clearPrefix('/api/v1/campaigns/c');
      expect(await cache.read('/api/v1/campaigns/c1'), isNull);
      expect(await cache.read('/api/v1/campaigns/C1/lore'), isNotNull);

      await cache.write('/x', '1', at.subtract(const Duration(days: 1)));
      await cache.prune();
      expect(await cache.read('/x'), isNull);
      expect(await cache.read('/api/v1/systems/dnd5e/catalog/spells?level=1'), isNotNull);

      await cache.clear();
      expect(await cache.read('/api/v1/systems/dnd5e/catalog/spells?level=1'), isNull);
    });
  });
}
