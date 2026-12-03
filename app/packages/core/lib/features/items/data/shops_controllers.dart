import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../characters/data/characters_controller.dart';
import 'models.dart';
import 'shops_repository.dart';
import 'controller_common.dart';
import 'inventory_controller.dart';
import 'transactions_controller.dart';

class ShopsController extends AsyncNotifier<List<ShopSummary>> {
  ShopsController(this.campaignId);

  final String campaignId;

  ShopsRepository get _repository => ref.read(shopsRepositoryProvider);

  @override
  Future<List<ShopSummary>> build() => _repository.list(campaignId);

  Future<void> reload() async {
    state = await AsyncValue.guard(() => _repository.list(campaignId));
  }

  Future<void> create({required String name, String? description, int? buybackPercent}) async {
    await _repository.create(
      campaignId,
      name: name,
      description: description,
      buybackPercent: buybackPercent,
    );
    await reload();
  }

  Future<void> setOpen(String shopId, bool isOpen) async {
    await _repository.update(shopId, ShopPatch(isOpen: isOpen));
    ref.invalidate(shopControllerProvider(shopId));
    await reload();
  }
}

final shopsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ShopsController, List<ShopSummary>, String>(ShopsController.new, retry: noRetry);

class ShopController extends AsyncNotifier<Shop> {
  ShopController(this.shopId);

  final String shopId;

  ShopsRepository get _repository => ref.read(shopsRepositoryProvider);

  @override
  Future<Shop> build() => _repository.get(shopId);

  Future<void> reload() async {
    state = AsyncData(await _repository.get(shopId));
  }

  void _refreshLists() {
    ref.invalidate(shopsControllerProvider);
    ref.invalidate(transactionsControllerProvider);
  }

  Future<void> edit(ShopPatch patch) async {
    await _repository.update(shopId, patch);
    await reload();
    _refreshLists();
  }

  Future<void> delete() async {
    await _repository.delete(shopId);
    _refreshLists();
  }

  Future<void> addItem(ShopItemInput input) async {
    await _repository.addItem(shopId, input);
    await reload();
  }

  Future<void> addItemsBulk(List<BulkShopItem> items) async {
    state = AsyncData(await _repository.addItemsBulk(shopId, items));
  }

  Future<void> updateItem(String shopItemId, ShopItemPatch patch) async {
    await _repository.updateItem(shopId, shopItemId, patch);
    await reload();
  }

  Future<void> removeItem(String shopItemId) async {
    await _repository.removeItem(shopId, shopItemId);
    await reload();
  }

  Future<void> _afterTrade(String characterId) async {
    ref.invalidate(inventoryControllerProvider(characterId));
    ref.invalidate(characterControllerProvider(characterId));
    ref.invalidate(transactionsControllerProvider);
    try {
      await reload();
    } catch (_) {}
  }

  Future<TradeResult> buy({
    required String characterId,
    required String shopItemId,
    int quantity = 1,
  }) async {
    final result = await _repository.buy(
      shopId,
      characterId: characterId,
      shopItemId: shopItemId,
      quantity: quantity,
    );
    await _afterTrade(characterId);
    return result;
  }

  Future<TradeResult> sell({
    required String characterId,
    required String itemId,
    int quantity = 1,
  }) async {
    final result = await _repository.sell(
      shopId,
      characterId: characterId,
      itemId: itemId,
      quantity: quantity,
    );
    await _afterTrade(characterId);
    return result;
  }
}

final shopControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ShopController, Shop, String>(ShopController.new, retry: noRetry);
