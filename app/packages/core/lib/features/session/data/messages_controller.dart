import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'messages_repository.dart';
import 'models.dart';
import 'session_retry.dart';

const messagesPageSize = 50;

class MessagesController extends AsyncNotifier<List<DirectMessage>> {
  MessagesController(this.campaignId);

  final String campaignId;

  MessagesRepository get _repository => ref.read(messagesRepositoryProvider);

  @override
  Future<List<DirectMessage>> build() => _repository.list(campaignId, limit: messagesPageSize);

  Future<void> reload() async {
    state = AsyncData(await _repository.list(campaignId, limit: messagesPageSize));
  }

  Future<void> send({required List<String> characterIds, required String body}) async {
    await _repository.send(campaignId, characterIds: characterIds, body: body);
    try {
      await reload();
    } catch (_) {
      return;
    }
  }

  Future<void> markRead(String messageId) async {
    final read = await _repository.markRead(messageId);
    final current = state.value;
    if (current != null) {
      state = AsyncData([for (final m in current) m.id == read.id ? read : m]);
    }
    ref.invalidate(unreadMessagesCountProvider(campaignId));
  }
}

final messagesControllerProvider = AsyncNotifierProvider.autoDispose
    .family<MessagesController, List<DirectMessage>, String>(
      MessagesController.new,
      retry: noSessionRetry,
    );

final unreadMessagesCountProvider = FutureProvider.autoDispose.family<int, String>(
  (ref, campaignId) => ref.watch(messagesRepositoryProvider).unreadCount(campaignId),
  retry: noSessionRetry,
);
