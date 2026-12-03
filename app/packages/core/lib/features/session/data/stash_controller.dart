import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../characters/data/characters_controller.dart';
import '../../items/data/items_controllers.dart';
import '../../items/data/models.dart' show ItemOverrides;
import 'models.dart';
import 'session_retry.dart';
import 'stash_repository.dart';

class StashController extends AsyncNotifier<PartyStash> {
  StashController(this.campaignId);

  final String campaignId;

  StashRepository get _repository => ref.read(stashRepositoryProvider);

  @override
  Future<PartyStash> build() => _repository.get(campaignId);

  Future<void> reload() async {
    state = AsyncData(await _repository.get(campaignId));
    ref.invalidate(transactionsControllerProvider(campaignId));
  }

  void _refreshCharacter(String? characterId) {
    if (characterId == null) {
      ref.invalidate(inventoryControllerProvider);
      ref.invalidate(characterControllerProvider);
    } else {
      ref.invalidate(inventoryControllerProvider(characterId));
      ref.invalidate(characterControllerProvider(characterId));
    }
    ref.invalidate(transactionsControllerProvider(campaignId));
  }

  Future<void> addItem({
    String? templateId,
    ItemOverrides overrides = const ItemOverrides(),
    int quantity = 1,
    String? notes,
  }) async {
    await _repository.addItem(
      campaignId,
      templateId: templateId,
      overrides: overrides,
      quantity: quantity,
      notes: notes,
    );
    await reload();
  }

  Future<void> updateItem(String itemId, {required int quantity, required String notes}) async {
    final trimmed = notes.trim();
    await _repository.updateItem(
      campaignId,
      itemId,
      quantity: quantity,
      notes: trimmed.isEmpty ? null : trimmed,
      clearNotes: trimmed.isEmpty,
    );
    await reload();
  }

  Future<void> removeItem(String itemId) async {
    await _repository.removeItem(campaignId, itemId);
    await reload();
  }

  Future<void> take(String itemId, {required String characterId, int quantity = 1}) async {
    state = AsyncData(
      await _repository.take(campaignId, itemId, characterId: characterId, quantity: quantity),
    );
    _refreshCharacter(characterId);
  }

  Future<void> giveBack({
    required String characterId,
    required String characterItemId,
    int quantity = 1,
  }) async {
    state = AsyncData(
      await _repository.giveBack(
        campaignId,
        characterId: characterId,
        characterItemId: characterItemId,
        quantity: quantity,
      ),
    );
    _refreshCharacter(characterId);
  }

  Future<void> adjustMoney(int delta) async {
    state = AsyncData(await _repository.adjustMoney(campaignId, delta));
    ref.invalidate(transactionsControllerProvider(campaignId));
  }

  Future<void> splitMoney({List<String>? characterIds}) async {
    state = AsyncData(
      await _repository.splitMoney(
        campaignId,
        characterIds: characterIds == null || characterIds.isEmpty ? null : characterIds,
      ),
    );
    _refreshCharacter(null);
  }
}

final stashControllerProvider = AsyncNotifierProvider.autoDispose
    .family<StashController, PartyStash, String>(StashController.new, retry: noSessionRetry);
