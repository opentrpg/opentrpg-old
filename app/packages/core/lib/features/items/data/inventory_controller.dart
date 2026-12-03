import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../characters/data/characters_controller.dart';
import 'inventory_repository.dart';
import 'models.dart';
import 'controller_common.dart';

class InventoryController extends AsyncNotifier<Inventory> {
  InventoryController(this.characterId);

  final String characterId;

  InventoryRepository get _repository => ref.read(inventoryRepositoryProvider);

  @override
  Future<Inventory> build() => _repository.get(characterId);

  void _refreshSheet() {
    ref.invalidate(characterControllerProvider(characterId));
    ref.invalidate(changeRequestsControllerProvider);
  }

  Future<void> reload() async {
    state = AsyncData(await _repository.get(characterId));
    _refreshSheet();
  }

  Future<InventoryWriteResult> add({
    String? templateId,
    int quantity = 1,
    ItemOverrides overrides = const ItemOverrides(),
  }) async {
    final result = await _repository.add(
      characterId,
      templateId: templateId,
      quantity: quantity,
      overrides: overrides,
    );
    await reload();
    return result;
  }

  Future<void> patch(String itemId, InventoryPatch patch) async {
    await _repository.patch(characterId, itemId, patch);
    await reload();
  }

  Future<void> use(String itemId, {int amount = 1}) async {
    await _repository.use(characterId, itemId, amount: amount);
    await reload();
  }

  Future<InventoryWriteResult> remove(String itemId, {int? quantity}) async {
    final result = await _repository.remove(characterId, itemId, quantity: quantity);
    await reload();
    return result;
  }

  Future<InventoryWriteResult> adjustMoney({required int deltaCp, required String reason}) async {
    final result = await _repository.adjustMoney(characterId, deltaCp: deltaCp, reason: reason);
    await reload();
    return result;
  }
}

final inventoryControllerProvider = AsyncNotifierProvider.autoDispose
    .family<InventoryController, Inventory, String>(InventoryController.new, retry: noRetry);
