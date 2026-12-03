import 'model_parsing.dart';
import 'item_overrides.dart';

class ShopSummary {
  const ShopSummary({
    required this.id,
    required this.name,
    this.description,
    this.isOpen = false,
    this.buybackPercent = 50,
    this.itemCount,
  });

  factory ShopSummary.fromJson(Map<String, dynamic> json) => ShopSummary(
    id: jsonStr(json['id']),
    name: jsonStr(json['name']),
    description: jsonStrOrNull(json['description']),
    isOpen: jsonBool(json['isOpen']),
    buybackPercent: jsonInt(json['buybackPercent']) ?? 50,
    itemCount: jsonInt(json['itemCount']),
  );

  final String id;
  final String name;
  final String? description;
  final bool isOpen;
  final int buybackPercent;

  final int? itemCount;
}

class ShopItem {
  const ShopItem({
    required this.id,
    this.templateId,
    required this.priceCp,
    this.stock,
    required this.effective,
  });

  factory ShopItem.fromJson(Map<String, dynamic> json) => ShopItem(
    id: jsonStr(json['id']),
    templateId: jsonStrOrNull(json['templateId']),
    priceCp: jsonInt(json['priceCp']) ?? 0,
    stock: jsonInt(json['stock']),
    effective: EffectiveItem.fromJson(json['effective']),
  );

  final String id;
  final String? templateId;
  final int priceCp;

  final int? stock;
  final EffectiveItem effective;

  bool get isUnlimited => stock == null;
  bool get soldOut => stock != null && stock! <= 0;

  ShopItem copyWith({int? stock}) => ShopItem(
    id: id,
    templateId: templateId,
    priceCp: priceCp,
    stock: stock ?? this.stock,
    effective: effective,
  );
}

class Shop extends ShopSummary {
  const Shop({
    required super.id,
    required super.name,
    super.description,
    super.isOpen,
    super.buybackPercent,
    this.items = const [],
  }) : super(itemCount: null);

  factory Shop.fromJson(Map<String, dynamic> json) {
    final summary = ShopSummary.fromJson(json);
    return Shop(
      id: summary.id,
      name: summary.name,
      description: summary.description,
      isOpen: summary.isOpen,
      buybackPercent: summary.buybackPercent,
      items: jsonObjects(json['items'], ShopItem.fromJson),
    );
  }

  final List<ShopItem> items;
}

class ShopPatch {
  const ShopPatch({this.name, this.description, this.isOpen, this.buybackPercent});

  final String? name;
  final String? description;
  final bool? isOpen;
  final int? buybackPercent;

  Map<String, dynamic> toJson() => {
    'name': ?name,
    'description': ?description,
    'isOpen': ?isOpen,
    'buybackPercent': ?buybackPercent,
  };
}

class ShopItemInput {
  const ShopItemInput({
    this.templateId,
    this.overrides = const ItemOverrides(),
    required this.priceCp,
    this.stock,
  });

  final String? templateId;
  final ItemOverrides overrides;
  final int priceCp;

  final int? stock;

  Map<String, dynamic> toJson() => {
    'templateId': ?templateId,
    if (!overrides.isEmpty) 'overrides': overrides.toJson(),
    'priceCp': priceCp,
    'stock': ?stock,
  };
}

class BulkShopItem {
  const BulkShopItem({required this.templateId, this.priceCp, this.stock});

  final String templateId;
  final int? priceCp;
  final int? stock;

  Map<String, dynamic> toJson() => {'templateId': templateId, 'priceCp': ?priceCp, 'stock': ?stock};
}

class ShopItemPatch {
  const ShopItemPatch({this.priceCp, this.stock, this.unlimitedStock = false, this.sortOrder});

  final int? priceCp;
  final int? stock;
  final bool unlimitedStock;
  final int? sortOrder;

  Map<String, dynamic> toJson() => {
    'priceCp': ?priceCp,
    if (unlimitedStock) 'stock': null else 'stock': ?stock,
    'sortOrder': ?sortOrder,
  };
}
