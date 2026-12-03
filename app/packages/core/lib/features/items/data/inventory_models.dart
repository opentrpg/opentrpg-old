import '../../../core/characters/models.dart' show ChangeRequest;
import 'model_parsing.dart';
import 'character_item.dart';

class Inventory {
  const Inventory({
    this.items = const [],
    this.copperPieces = 0,
    this.totalWeightLb = 0,
    this.carryCapacityLb = 0,
    this.attunedCount = 0,
  });

  factory Inventory.fromJson(Map<String, dynamic> json) {
    final items = jsonObjects(json['items'], CharacterItem.fromJson);
    return Inventory(
      items: items,
      copperPieces: jsonInt(json['copperPieces']) ?? 0,
      totalWeightLb: jsonDouble(json['totalWeightLb']) ?? 0,
      carryCapacityLb: jsonDouble(json['carryCapacityLb']) ?? 0,
      attunedCount: jsonInt(json['attunedCount']) ?? items.where((i) => i.attuned).length,
    );
  }

  final List<CharacterItem> items;
  final int copperPieces;
  final double totalWeightLb;
  final double carryCapacityLb;
  final int attunedCount;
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
