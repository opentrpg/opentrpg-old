import 'package:opentrpg_core/features/session/data/messages_repository.dart';
import 'package:opentrpg_core/features/session/data/models.dart';
import 'package:opentrpg_core/features/session/data/rest_requests_repository.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'fakes.dart';

DirectMessage makeMessage({
  String id = 'm1',
  String characterId = 'ch1',
  String characterName = 'Thorin',
  String body = 'Escuchas pasos tras la puerta.',
  bool read = false,
  DateTime? sentAt,
}) => DirectMessage(
  id: id,
  campaignId: 'c1',
  senderUserId: 'owner',
  senderDisplayName: 'Dueña Demo',
  recipientUserId: 'u1',
  characterId: characterId,
  characterName: characterName,
  body: body,
  sentAt: sentAt ?? DateTime.utc(2026, 10, 1, 20),
  readAt: read ? DateTime.utc(2026, 10, 1, 21) : null,
);

class FakeMessagesRepository implements MessagesRepository {
  FakeMessagesRepository({List<DirectMessage> messages = const []}) : messages = [...messages];

  final List<DirectMessage> messages;
  Object? error;
  final List<({List<String> characterIds, String body})> sent = [];
  final List<String> marked = [];

  @override
  Future<List<DirectMessage>> send(
    String campaignId, {
    required List<String> characterIds,
    required String body,
  }) async {
    if (error != null) throw error!;
    sent.add((characterIds: characterIds, body: body));
    return [
      for (final id in characterIds)
        DirectMessage(id: 'sent-$id', campaignId: campaignId, characterId: id, body: body),
    ];
  }

  @override
  Future<List<DirectMessage>> list(String campaignId, {bool? unreadOnly, int? limit}) async {
    if (error != null) throw error!;
    return [
      for (final m in messages)
        if (unreadOnly != true || !m.isRead) m,
    ];
  }

  @override
  Future<int> unreadCount(String campaignId) async => messages.where((m) => !m.isRead).length;

  @override
  Future<DirectMessage> markRead(String messageId) async {
    if (error != null) throw error!;
    marked.add(messageId);
    final i = messages.indexWhere((m) => m.id == messageId);
    final m = messages[i];
    final read = DirectMessage(
      id: m.id,
      campaignId: m.campaignId,
      senderUserId: m.senderUserId,
      senderDisplayName: m.senderDisplayName,
      recipientUserId: m.recipientUserId,
      characterId: m.characterId,
      characterName: m.characterName,
      body: m.body,
      sentAt: m.sentAt,
      readAt: DateTime.utc(2026, 10, 2),
    );
    messages[i] = read;
    return read;
  }
}

RestRequest makeRestRequest({
  String id = 'rr1',
  String characterId = 'ch1',
  String characterName = 'Thorin',
  String kind = 'short',
  Map<String, int> hitDice = const {'fighter': 2},
  DateTime? requestedAt,
  String status = 'Pending',
}) => RestRequest(
  id: id,
  campaignId: 'c1',
  characterId: characterId,
  characterName: characterName,
  requestedByDisplayName: 'Usuario Demo',
  kind: kind,
  payload: {'hitDice': hitDice},
  requestedAt: requestedAt,
  status: status,
);

class FakeRestRequestsRepository implements RestRequestsRepository {
  FakeRestRequestsRepository({List<RestRequest> requests = const []}) : requests = [...requests];

  final List<RestRequest> requests;
  Object? error;
  final List<String> approved = [];
  final List<({String id, String? comment})> rejected = [];

  @override
  Future<List<RestRequest>> pending(String campaignId) async {
    if (error != null) throw error!;
    return [
      for (final r in requests)
        if (r.isPending) r,
    ];
  }

  final Map<String, RestRequest> resolved = {};

  @override
  Future<RestRequest> get(String requestId) async {
    for (final r in requests) {
      if (r.id == requestId) return r;
    }
    return resolved[requestId] ?? (throw dioError(404));
  }

  RestRequest _take(String id) {
    final index = requests.indexWhere((r) => r.id == id);
    if (index < 0) throw dioError(404);
    return requests.removeAt(index);
  }

  @override
  Future<RestRequest> approve(String requestId) async {
    if (error != null) throw error!;
    approved.add(requestId);
    return _take(requestId);
  }

  @override
  Future<RestRequest> reject(String requestId, {String? comment}) async {
    if (error != null) throw error!;
    rejected.add((id: requestId, comment: comment));
    return _take(requestId);
  }
}
