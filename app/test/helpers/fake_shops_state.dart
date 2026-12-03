import 'package:opentrpg_core/features/items/data/models.dart';

import 'fakes.dart';
import 'fake_inventory_repository.dart';

class FakeShopsState {
  FakeShopsState({
    required this.inventory,
    List<Shop> shops = const [],
    this.isDm = false,
    this.costByTemplate = const {},
  }) : shops = [...shops];

  final FakeInventoryRepository inventory;
  final List<Shop> shops;
  final bool isDm;
  final Map<String, int> costByTemplate;
  Object? buyError;
  final List<Transaction> history = [];
  final List<({String shopId, bool isOpen})> toggles = [];
  final List<({String shopId, String shopItemId, int quantity})> buys = [];
  final List<List<BulkShopItem>> bulkAdds = [];

  Shop shopById(String id) =>
      shops.firstWhere((s) => s.id == id, orElse: () => throw dioError(404));

  void replaceShop(Shop shop) => shops[shops.indexWhere((s) => s.id == shop.id)] = shop;

  Shop withItems(Shop shop, List<ShopItem> items) => Shop(
    id: shop.id,
    name: shop.name,
    description: shop.description,
    isOpen: shop.isOpen,
    buybackPercent: shop.buybackPercent,
    items: items,
  );

  Transaction record(
    Shop shop,
    String characterName,
    TransactionType type,
    String item,
    int q,
    int total,
  ) {
    final t = Transaction(
      id: 'tx${history.length + 1}',
      shopName: shop.name,
      characterName: characterName,
      type: type,
      itemName: item,
      quantity: q,
      totalCp: total,
      at: DateTime.utc(2026, 10, 1, 12),
    );
    history.insert(0, t);
    return t;
  }
}
