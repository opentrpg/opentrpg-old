import '../../../core/characters/models.dart' show ChangeRequest;
import 'model_parsing.dart';
import 'character_item.dart';

class Inventory {
  const Inventory({
    this.items = const [],
    this.money = 0,
    this.totalWeight = 0,
    this.system = const {},
  });

  factory Inventory.fromJson(Map<String, dynamic> json) => Inventory(
    items: jsonObjects(json['items'], CharacterItem.fromJson),
    money: jsonInt(json['money']) ?? 0,
    totalWeight: jsonDouble(json['totalWeight']) ?? 0,
    system: jsonMap(json['system']) ?? const {},
  );

  final List<CharacterItem> items;
  final int money;
  final double totalWeight;

  final Map<String, dynamic> system;
}

class InventoryPatch {
  const InventoryPatch({
    this.equipped,
    this.attuned,
    this.replaceAttunedItemId,
    this.notes,
    this.sortOrder,
    this.charges,
  });

  final bool? equipped;
  final bool? attuned;

  final String? replaceAttunedItemId;
  final String? notes;
  final int? sortOrder;
  final int? charges;

  Map<String, dynamic> toJson() => {
    'equipped': ?equipped,
    'attuned': ?attuned,
    'replaceAttunedItemId': ?replaceAttunedItemId,
    'notes': ?notes,
    'sortOrder': ?sortOrder,
    'charges': ?charges,
  };
}

sealed class InventoryWriteResult {
  const InventoryWriteResult();
}

class InventoryApplied extends InventoryWriteResult {
  const InventoryApplied();
}

class InventoryPending extends InventoryWriteResult {
  const InventoryPending(this.changeRequest);

  final ChangeRequest changeRequest;
}
