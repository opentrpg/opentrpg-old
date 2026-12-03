import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/cached_result.dart';
import '../../../core/network/api_client.dart';
import '../../../core/characters/models.dart' show ChangeRequest;
import 'models.dart';

class InventoryRepository {
  InventoryRepository(this._client);

  final ApiClient _client;

  static const _api = '/api/v1/characters';

  Future<Inventory> get(String characterId) async => (await _client.getCached(
    '$_api/$characterId/inventory',
    parse: parseObject(Inventory.fromJson),
  )).data;

  Future<InventoryWriteResult> add(
    String characterId, {
    String? templateId,
    int quantity = 1,
    ItemOverrides overrides = const ItemOverrides(),
  }) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '$_api/$characterId/inventory',
      data: {
        'templateId': ?templateId,
        'quantity': quantity,
        if (!overrides.isEmpty) 'overrides': overrides.toJson(),
      },
    );
    return _result(response.statusCode, response.data);
  }

  Future<CharacterItem> patch(String characterId, String itemId, InventoryPatch patch) async {
    final response = await _client.dio.patch<Map<String, dynamic>>(
      '$_api/$characterId/inventory/$itemId',
      data: patch.toJson(),
    );
    return CharacterItem.fromJson(response.data!);
  }

  Future<void> use(String characterId, String itemId, {int amount = 1}) async {
    await _client.dio.post<void>(
      '$_api/$characterId/inventory/$itemId/use',
      data: {'amount': amount},
    );
  }

  Future<InventoryWriteResult> remove(String characterId, String itemId, {int? quantity}) async {
    final response = await _client.dio.delete<Map<String, dynamic>>(
      '$_api/$characterId/inventory/$itemId',
      data: {'quantity': ?quantity},
    );
    return _result(response.statusCode, response.data);
  }

  Future<InventoryWriteResult> adjustMoney(
    String characterId, {
    required int deltaCp,
    required String reason,
  }) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '$_api/$characterId/money',
      data: {'deltaCp': deltaCp, 'reason': reason},
    );
    return _result(response.statusCode, response.data);
  }

  InventoryWriteResult _result(int? status, Map<String, dynamic>? body) {
    if (status == 202 && body != null) return InventoryPending(ChangeRequest.fromJson(body));
    return const InventoryApplied();
  }
}

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InventoryRepository(ref.watch(apiClientProvider)),
);
