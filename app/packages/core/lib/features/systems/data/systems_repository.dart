import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/cached_result.dart';
import '../../../core/network/api_client.dart';
import '../domain/game_system.dart';

class SystemsRepository {
  SystemsRepository(this._client);

  final ApiClient _client;

  static const path = '/api/v1/systems';

  Future<List<GameSystem>> list() async =>
      (await _client.getCached(path, parse: parseList(GameSystem.fromJson))).data;
}

final systemsRepositoryProvider = Provider<SystemsRepository>(
  (ref) => SystemsRepository(ref.watch(apiClientProvider)),
);

final systemsProvider = FutureProvider<List<GameSystem>>(
  (ref) => ref.watch(systemsRepositoryProvider).list(),
  retry: (retryCount, error) => null,
);
