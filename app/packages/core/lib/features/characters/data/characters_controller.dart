import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart';
import '../../../core/realtime/character_delta.dart';
import 'character_list_entries.dart';
import 'characters_repository.dart';

Duration? _noRetry(int retryCount, Object error) => null;

class CampaignCharactersController extends AsyncNotifier<List<CharacterSummary>>
    with CharacterListEntries {
  CampaignCharactersController(this.campaignId);

  @override
  final String campaignId;

  CharactersRepository get _repository => ref.read(charactersRepositoryProvider);

  @override
  Future<List<CharacterSummary>> build() {
    resetEntries();
    return _repository.listByCampaign(campaignId);
  }

  Future<void> reload() async {
    state = await AsyncValue.guard(() => _repository.listByCampaign(campaignId));
  }

  Future<CharacterDetail> create(
    String name, {
    ({String? userId})? owner,
    Map<String, Object?>? system,
  }) async {
    final created = await _repository.create(campaignId, name: name, owner: owner, system: system);
    await reload();
    return created;
  }
}

final campaignCharactersControllerProvider = AsyncNotifierProvider.autoDispose
    .family<CampaignCharactersController, List<CharacterSummary>, String>(
      CampaignCharactersController.new,
      retry: _noRetry,
    );

class CharacterController extends AsyncNotifier<CharacterDetail> {
  CharacterController(this.id);

  final String id;

  CharactersRepository get _repository => ref.read(charactersRepositoryProvider);

  @override
  Future<CharacterDetail> build() => _repository.get(id);

  void _invalidateLists(String campaignId) {
    ref.invalidate(campaignCharactersControllerProvider(campaignId));
    ref.invalidate(changeRequestsControllerProvider);
  }

  Future<void> reload() async {
    final detail = await _repository.get(id);
    state = AsyncData(detail);
    _invalidateLists(detail.campaignId);
  }

  void apply(CharacterDetail detail) {
    state = AsyncData(detail);
    _invalidateLists(detail.campaignId);
  }

  bool applyDelta(CharacterDelta delta, CharacterDeltaPatch? patch) {
    final current = state.value;
    if (patch == null || current == null) return false;
    if (delta.held(current.raw['version'])) return true;
    if (state.isLoading || !delta.isFull || !delta.follows(current.raw['version'])) return false;
    final raw = patch.detail(current.raw, delta);
    if (raw == null) return false;
    state = AsyncData(CharacterDetail.fromJson(raw));
    return true;
  }

  Future<ChangeRequest> submit() async {
    final request = await _repository.submit(id);
    await reload();
    return request;
  }

  Future<void> activate() async => apply(await _repository.activate(id));

  Future<void> setPortrait(String? fileId) async =>
      apply(await _repository.setPortrait(id, fileId));

  Future<void> setOwner(String? ownerUserId) async =>
      apply(await _repository.setOwner(id, ownerUserId));

  Future<void> delete() async {
    final campaignId = state.value?.campaignId;
    await _repository.delete(id);
    if (campaignId != null) _invalidateLists(campaignId);
  }

  Future<void> requestRest(String kind, {Map<String, Object?> payload = const {}}) async {
    await _repository.requestRest(id, kind, payload: payload);
    await reload();
  }

  Future<void> cancelRestRequest() async {
    await _repository.cancelRestRequest(id);
    await reload();
  }
}

final characterControllerProvider = AsyncNotifierProvider.autoDispose
    .family<CharacterController, CharacterDetail, String>(CharacterController.new, retry: _noRetry);

typedef ChangeRequestsKey = ({String campaignId, ChangeRequestStatus? status});

class ChangeRequestsController extends AsyncNotifier<List<ChangeRequest>> {
  ChangeRequestsController(this.key);

  final ChangeRequestsKey key;

  CharactersRepository get _repository => ref.read(charactersRepositoryProvider);

  @override
  Future<List<ChangeRequest>> build() =>
      _repository.changeRequests(key.campaignId, status: key.status);

  void _refreshAll() {
    ref.invalidate(changeRequestsControllerProvider);
    ref.invalidate(characterControllerProvider);
    ref.invalidate(campaignCharactersControllerProvider(key.campaignId));
  }

  Future<void> approve(String id, {String? comment}) async {
    await _repository.approve(id, comment: comment);
    _refreshAll();
  }

  Future<void> reject(String id, {required String comment}) async {
    await _repository.reject(id, comment: comment);
    _refreshAll();
  }

  Future<void> cancel(String id) async {
    await _repository.cancel(id);
    _refreshAll();
  }
}

final changeRequestsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ChangeRequestsController, List<ChangeRequest>, ChangeRequestsKey>(
      ChangeRequestsController.new,
      retry: _noRetry,
    );

final pendingChangeRequestCountProvider = Provider.autoDispose.family<int, String>((
  ref,
  campaignId,
) {
  final pending = ref.watch(
    changeRequestsControllerProvider((campaignId: campaignId, status: ChangeRequestStatus.pending)),
  );
  return pending.value?.length ?? 0;
});
