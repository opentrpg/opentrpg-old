import 'model_parsing.dart';
import 'inventory_models.dart';

enum TransactionType {
  purchase('Purchase'),
  sale('Sale'),
  stashAdd('StashAdd'),
  stashRemove('StashRemove'),
  stashTake('StashTake'),
  stashReturn('StashReturn'),
  stashGoldAdd('StashGoldAdd'),
  stashGoldSplit('StashGoldSplit');

  const TransactionType(this.apiValue);

  final String apiValue;

  static TransactionType fromApi(Object? value) => values.firstWhere(
    (t) => t.apiValue.toLowerCase() == jsonStr(value).toLowerCase(),
    orElse: () => TransactionType.purchase,
  );
}

class Transaction {
  const Transaction({
    required this.id,
    this.shopId,
    this.shopName = '',
    this.characterId,
    this.characterName = '',
    this.actorUserId,
    this.actorDisplayName = '',
    required this.type,
    required this.itemName,
    this.quantity = 1,
    this.totalCp = 0,
    this.at,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: jsonStr(json['id']),
    shopId: jsonStrOrNull(json['shopId']),
    shopName: jsonStr(json['shopName']),
    characterId: jsonStrOrNull(json['characterId']),
    characterName: jsonStr(json['characterName']),
    actorUserId: jsonStrOrNull(json['actorUserId']),
    actorDisplayName: jsonStr(json['actorDisplayName']),
    type: TransactionType.fromApi(json['type']),
    itemName: jsonStr(json['itemName']),
    quantity: jsonInt(json['quantity']) ?? 1,
    totalCp: jsonInt(json['totalCp']) ?? 0,
    at: jsonDate(json['at']),
  );

  final String id;
  final String? shopId;
  final String shopName;
  final String? characterId;
  final String characterName;

  final String? actorUserId;
  final String actorDisplayName;
  final TransactionType type;
  final String itemName;
  final int quantity;
  final int totalCp;
  final DateTime? at;
}

class TradeResult {
  const TradeResult({required this.inventory, required this.transaction});

  factory TradeResult.fromJson(Map<String, dynamic> json) => TradeResult(
    inventory: Inventory.fromJson(jsonMap(json['inventory']) ?? const {}),
    transaction: Transaction.fromJson(jsonMap(json['transaction']) ?? const {}),
  );

  final Inventory inventory;
  final Transaction transaction;
}
