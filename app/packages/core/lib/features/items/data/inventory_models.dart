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
  const InventoryPatch({this.equipped, this.notes, this.sortOrder, this.charges, this.system});

  final bool? equipped;
  final String? notes;
  final int? sortOrder;
  final int? charges;
  final Map<String, Object?>? system;

  Map<String, dynamic> toJson() => {
    'equipped': ?equipped,
    'notes': ?notes,
    'sortOrder': ?sortOrder,
    'charges': ?charges,
    'system': ?system,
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
