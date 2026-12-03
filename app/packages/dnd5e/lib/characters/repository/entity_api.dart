import 'package:dio/dio.dart' show Options;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_client.dart';

import '../data/entity_models.dart';
import '../models/json_support.dart';
import 'repository_base.dart';

enum EntityHpKind { heal, repair }

class EntityRepository {
  EntityRepository(this.client);

  final ApiClient client;

  String _root(String characterId) => '$dnd5eRoot/characters/$characterId/entities';

  Future<void> _send(String method, String path, [Object? data]) async {
    await client.dio.request<Object?>(
      path,
      data: data,
      options: Options(method: method),
    );
  }

  Future<void> create(String ownerId, String key) => _send('POST', _root(ownerId), {'key': key});

  Future<void> enterForm(String ownerId, String key, {String? formIndex}) => _send(
    'POST',
    '${_root(ownerId)}/${Uri.encodeComponent(key)}/enter',
    {'formIndex': ?formIndex},
  );

  Future<List<OpenSeatVehicle>> openSeats(String campaignId) async {
    final response = await client.dio.get<List<Object?>>(
      '$dnd5eRoot/campaigns/$campaignId/entities/open-seats',
    );
    return jsonObjects(response.data, OpenSeatVehicle.fromJson);
  }

  Future<void> enterSeat(String occupantId, String entityId, String seatKey) =>
      _send('POST', '${_root(occupantId)}/$entityId/seats/${Uri.encodeComponent(seatKey)}/enter');

  Future<void> exit(String occupantId) => _send('POST', '${_root(occupantId)}/exit');

  Future<void> unseat(String ownerId, String entityId, String occupantId) =>
      _send('POST', '${_root(ownerId)}/$entityId/unseat', {'characterId': occupantId});

  Future<void> damage(String ownerId, String entityId, int amount) =>
      _send('POST', '${_root(ownerId)}/$entityId/damage', {'amount': amount});

  Future<void> restore(String ownerId, String entityId, EntityHpKind kind, int delta) =>
      _send('POST', '${_root(ownerId)}/$entityId/hp', {'kind': kind.name, 'delta': delta});

  Future<void> quickRepair(String ownerId, String entityId) =>
      _send('POST', '${_root(ownerId)}/$entityId/repair/quick');

  Future<void> lost(String ownerId, String entityId) =>
      _send('POST', '${_root(ownerId)}/$entityId/lost');

  Future<void> replace(String ownerId, String entityId) =>
      _send('POST', '${_root(ownerId)}/$entityId/replace');

  Future<void> order(String ownerId, String entityId, String order, {int? distance}) =>
      _send('PUT', '${_root(ownerId)}/$entityId/order', {'order': order, 'distance': ?distance});

  Future<void> attackAbility(String pilotId, String ability) =>
      _send('PUT', '${_root(pilotId)}/attack-ability', {'ability': ability});

  Future<void> install(String ownerId, String entityId, String slotKey, String itemId) => _send(
    'POST',
    '${_root(ownerId)}/$entityId/slots/${Uri.encodeComponent(slotKey)}/install',
    {'itemId': itemId},
  );

  Future<void> uninstall(String ownerId, String entityId, String slotKey, String itemId) => _send(
    'DELETE',
    '${_root(ownerId)}/$entityId/slots/${Uri.encodeComponent(slotKey)}/items/$itemId',
  );

  Future<void> enhance(
    String ownerId,
    String entityId,
    String slotKey,
    String itemId,
    String upgradeIndex,
  ) => _send(
    'PUT',
    '${_root(ownerId)}/$entityId/slots/${Uri.encodeComponent(slotKey)}/items/$itemId/enhancement',
    {'upgradeIndex': upgradeIndex},
  );

  Future<void> closeWindow(String ownerId, String entityId) =>
      _send('POST', '${_root(ownerId)}/$entityId/slots/close');

  Future<void> toggle(String ownerId, String entityId, String key, {required bool on}) =>
      _send('PUT', '${_root(ownerId)}/$entityId/toggles/${Uri.encodeComponent(key)}', {'on': on});
}

final entityRepositoryProvider = Provider<EntityRepository>(
  (ref) => EntityRepository(ref.watch(apiClientProvider)),
);

final entityOpenSeatsProvider = FutureProvider.autoDispose.family<List<OpenSeatVehicle>, String>(
  (ref, campaignId) => ref.watch(entityRepositoryProvider).openSeats(campaignId),
  retry: (_, _) => null,
);
