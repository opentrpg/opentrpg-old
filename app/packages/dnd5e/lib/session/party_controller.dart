import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/characters/data/character_refresh.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/characters/data/characters_repository.dart';

import '../characters/models.dart' show DamageOutcome;
import 'data/party_repository.dart';
import 'dnd5e_delta_patch.dart';
import 'level_grants.dart';
import 'party_models.dart';

Duration? _noRetry(int retryCount, Object error) => null;

class PartyController extends AsyncNotifier<List<PartyMember>> {
  PartyController(this.campaignId);

  final String campaignId;

  PartyRepository get _repository => ref.read(partyRepositoryProvider);

  @override
  Future<List<PartyMember>> build() {
    ref.watch(campaignCharactersChangedProvider(campaignId));
    ref.listen(characterDeltaFeedProvider(campaignId), (_, event) {
      if (event != null && !_applyDelta(event)) ref.invalidateSelf();
    });
    return _repository.party(campaignId);
  }

  bool _applyDelta(CharacterDeltaEvent event) {
    final current = state.value;
    final index = current?.indexWhere((m) => m.id == event.characterId) ?? -1;
    if (current == null || index < 0) return false;
    final delta = event.delta;
    if (delta.held(current[index].version)) return true;
    if (state.isLoading || !delta.follows(current[index].version)) return false;
    final raw = const Dnd5eDeltaPatch().partyMember(current[index].raw, delta);
    if (raw == null) return false;
    state = AsyncData([...current]..[index] = PartyMember.fromJson(raw));
    return true;
  }

  Future<void> reload() async {
    state = AsyncData(await _repository.party(campaignId));
  }

  void _refreshSheets() {
    ref.invalidate(characterControllerProvider);
    ref.invalidate(campaignCharactersControllerProvider(campaignId));
  }

  Future<void> rest(PartyRestKind kind, {List<String>? characterIds}) async {
    state = AsyncData(
      await _repository.rest(
        campaignId,
        kind,
        characterIds: characterIds == null || characterIds.isEmpty ? null : characterIds,
      ),
    );
    _refreshSheets();
  }

  Future<List<DamageOutcome>> adjust(List<PartyAdjustment> adjustments) async {
    final result = await _repository.adjust(campaignId, adjustments);
    state = AsyncData(result.members);
    _refreshSheets();
    return result.damage;
  }

  Future<void> setOwner(String characterId, String? ownerUserId) async {
    await ref.read(charactersRepositoryProvider).setOwner(characterId, ownerUserId);
    _refreshSheets();
    await reload();
  }

  Future<void> newDay({List<String>? characterIds}) async {
    state = AsyncData(
      await _repository.newDay(
        campaignId,
        characterIds: characterIds == null || characterIds.isEmpty ? null : characterIds,
      ),
    );
    _refreshSheets();
  }

  Future<void> grantLevel({List<String>? characterIds}) async {
    state = AsyncData(
      await _repository.grantLevel(
        campaignId,
        characterIds: characterIds == null || characterIds.isEmpty ? null : characterIds,
      ),
    );
    _refreshSheets();
    ref.invalidate(levelGrantsProvider(campaignId));
  }

  Future<void> revokeLevel({List<String>? characterIds}) async {
    state = AsyncData(
      await _repository.revokeLevel(
        campaignId,
        characterIds: characterIds == null || characterIds.isEmpty ? null : characterIds,
      ),
    );
    _refreshSheets();
    ref.invalidate(levelGrantsProvider(campaignId));
  }
}

final partyControllerProvider = AsyncNotifierProvider.autoDispose
    .family<PartyController, List<PartyMember>, String>(PartyController.new, retry: _noRetry);
