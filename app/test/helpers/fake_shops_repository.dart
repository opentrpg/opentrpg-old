import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_core/features/items/data/shops_repository.dart';
import 'package:opentrpg_core/features/items/domain/items_format.dart';

import 'fake_shops_state.dart';
import 'fakes.dart';
import 'item_fake_models.dart';

class FakeShopsRepository extends FakeShopsState implements ShopsRepository {
  FakeShopsRepository({required super.inventory, super.shops, super.isDm, super.costByTemplate});

  @override
  Future<List<ShopSummary>> list(String campaignId) async => [
    for (final s in shops)
      if (isDm || s.isOpen)
        ShopSummary(
          id: s.id,
          name: s.name,
          description: s.description,
          isOpen: s.isOpen,
          buybackPercent: s.buybackPercent,
          itemCount: s.items.length,
        ),
  ];

  @override
  Future<ShopSummary> create(
    String campaignId, {
    required String name,
    String? description,
    int? buybackPercent,
  }) async {
    final shop = Shop(
      id: 's${shops.length + 1}',
      name: name,
      description: description,
      buybackPercent: buybackPercent ?? 50,
    );
    shops.add(shop);
    return shop;
  }

  @override
  Future<Shop> get(String shopId) async {
    final shop = shopById(shopId);
    if (!isDm && !shop.isOpen) throw dioError(404);
    return shop;
  }

  @override
  Future<ShopSummary> update(String shopId, ShopPatch patch) async {
    final shop = shopById(shopId);
    if (patch.isOpen != null) toggles.add((shopId: shopId, isOpen: patch.isOpen!));
    final updated = Shop(
      id: shop.id,
      name: patch.name ?? shop.name,
      description: patch.description ?? shop.description,
      isOpen: patch.isOpen ?? shop.isOpen,
      buybackPercent: patch.buybackPercent ?? shop.buybackPercent,
      items: shop.items,
    );
    replaceShop(updated);
    return updated;
  }

  @override
  Future<void> delete(String shopId) async => shops.removeWhere((s) => s.id == shopId);

  @override
  Future<ShopItem> addItem(String shopId, ShopItemInput input) async {
    final shop = shopById(shopId);
    final item = ShopItem(
      id: 'si${shop.items.length + 1}',
      templateId: input.templateId,
      price: input.price,
      stock: input.stock,
      effective: makeEffective(name: input.overrides.name ?? 'Objeto'),
    );
    replaceShop(withItems(shop, [...shop.items, item]));
    return item;
  }

  @override
  Future<Shop> addItemsBulk(String shopId, List<BulkShopItem> items) async {
    bulkAdds.add(items);
    final shop = shopById(shopId);
    final added = [
      for (final (i, entry) in items.indexed)
        ShopItem(
          id: 'si${shop.items.length + i + 1}',
          templateId: entry.templateId,
          price: entry.price ?? costByTemplate[entry.templateId] ?? 0,
          stock: entry.stock,
          effective: makeEffective(name: entry.templateId),
        ),
    ];
    final updated = withItems(shop, [...shop.items, ...added]);
    replaceShop(updated);
    return updated;
  }

  @override
  Future<ShopItem> updateItem(String shopId, String shopItemId, ShopItemPatch patch) =>
      throw UnimplementedError();

  @override
  Future<void> removeItem(String shopId, String shopItemId) async {
    final shop = shopById(shopId);
    replaceShop(
      withItems(shop, [
        for (final i in shop.items)
          if (i.id != shopItemId) i,
      ]),
    );
  }

  @override
  Future<TradeResult> buy(
    String shopId, {
    required String characterId,
    required String shopItemId,
    int quantity = 1,
  }) async {
    if (buyError != null) throw buyError!;
    buys.add((shopId: shopId, shopItemId: shopItemId, quantity: quantity));
    final shop = shopById(shopId);
    if (!shop.isOpen) throw dioError(409);
    final item = shop.items.firstWhere((i) => i.id == shopItemId);
    if (item.stock != null && item.stock! < quantity) {
      throw dioProblem(400, 'No hay stock suficiente');
    }
    final total = item.price * quantity;
    if ((inventory.money[characterId] ?? 0) < total) {
      throw dioProblem(400, 'No tienes suficiente dinero');
    }
    inventory.money[characterId] = inventory.money[characterId]! - total;
    inventory.give(
      characterId,
      makeCharacterItem(
        id: 'bought${history.length + 1}',
        templateId: item.templateId,
        quantity: quantity,
        effective: item.effective,
      ),
    );
    if (item.stock != null) {
      replaceShop(
        withItems(shop, [
          for (final i in shop.items) i.id == item.id ? i.copyWith(stock: i.stock! - quantity) : i,
        ]),
      );
    }
    final t = record(
      shop,
      'Thorin',
      TransactionType.purchase,
      item.effective.name,
      quantity,
      total,
    );
    return TradeResult(inventory: inventory.snapshot(characterId), transaction: t);
  }

  @override
  Future<TradeResult> sell(
    String shopId, {
    required String characterId,
    required String itemId,
    int quantity = 1,
  }) async {
    final shop = shopById(shopId);
    if (!shop.isOpen) throw dioError(409);
    final list = inventory.items[characterId]!;
    final item = list.firstWhere((i) => i.id == itemId);
    final attuned = item.system['attuned'] == true;
    if (attuned) throw dioProblem(400, 'No puedes vender un objeto sintonizado');
    final unit = costByTemplate[item.templateId] ?? 0;
    final total = sellPayoutCp(
      unitCp: unit,
      quantity: quantity,
      buybackPercent: shop.buybackPercent,
    );
    inventory.money[characterId] = (inventory.money[characterId] ?? 0) + total;
    await inventory.remove(characterId, itemId, quantity: quantity);
    final t = record(shop, 'Thorin', TransactionType.sale, item.effective.name, quantity, total);
    return TradeResult(inventory: inventory.snapshot(characterId), transaction: t);
  }

  @override
  Future<Page<Transaction>> transactions(
    String campaignId, {
    String? characterId,
    int page = 1,
    int pageSize = 30,
  }) async => Page(items: history, total: history.length, page: page, pageSize: pageSize);
}
