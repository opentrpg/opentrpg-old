import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart' show RestRequest;
import '../../characters/data/character_refresh.dart';
import '../../characters/data/characters_controller.dart';
import 'rest_requests_repository.dart';
import 'session_retry.dart';

class RestRequestsController extends AsyncNotifier<List<RestRequest>> {
  RestRequestsController(this.campaignId);

  final String campaignId;

  RestRequestsRepository get _repository => ref.read(restRequestsRepositoryProvider);

  @override
  Future<List<RestRequest>> build() => _repository.pending(campaignId);

  Future<void> reload() async {
    state = AsyncData(await _repository.pending(campaignId));
  }

  void _refresh(RestRequest request) {
    ref.invalidate(characterControllerProvider(request.characterId));
    ref.invalidate(campaignCharactersControllerProvider(campaignId));
    ref.invalidate(campaignCharactersChangedProvider(campaignId));
  }

  Future<void> approve(RestRequest request) async {
    await _repository.approve(request.id);
    _refresh(request);
    await reload();
  }

  Future<void> reject(RestRequest request, {String? comment}) async {
    await _repository.reject(request.id, comment: comment);
    _refresh(request);
    await reload();
  }
}

final restRequestsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<RestRequestsController, List<RestRequest>, String>(
      RestRequestsController.new,
      retry: noSessionRetry,
    );

final pendingApprovalsCountProvider = Provider.autoDispose.family<int, String>((ref, campaignId) {
  final rests = ref.watch(restRequestsControllerProvider(campaignId)).value?.length ?? 0;
  return ref.watch(pendingChangeRequestCountProvider(campaignId)) + rests;
});
