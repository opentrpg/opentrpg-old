import 'model_parsing.dart';
import 'item_overrides.dart';

class CharacterItem {
  const CharacterItem({
    required this.id,
    this.templateId,
    this.templateName,
    this.templateIndex,
    this.quantity = 1,
    this.equipped = false,
    this.attuned = false,
    this.charges,
    this.chargesMax,
    this.notes,
    this.sortOrder = 0,
    this.overrides = const ItemOverrides(),
    required this.effective,
    this.isCustom = false,
  });

  factory CharacterItem.fromJson(Map<String, dynamic> json) {
    final overrides = ItemOverrides.fromJson(json['overrides']);
    final templateId = jsonStrOrNull(json['templateId']);
    return CharacterItem(
      id: jsonStr(json['id']),
      templateId: templateId,
      templateName: jsonStrOrNull(json['templateName']),
      templateIndex: jsonStrOrNull(json['templateIndex']),
      quantity: jsonInt(json['quantity']) ?? 1,
      equipped: jsonBool(json['equipped']),
      attuned: jsonBool(json['attuned']),
      charges: jsonInt(json['charges']),
      chargesMax: jsonInt(json['chargesMax']),
      notes: jsonStrOrNull(json['notes']),
      sortOrder: jsonInt(json['sortOrder']) ?? 0,
      overrides: overrides,
      effective: EffectiveItem.fromJson(json['effective']),
      isCustom: jsonBool(json['isCustom'], templateId == null || !overrides.isEmpty),
    );
  }

  final String id;
  final String? templateId;
  final String? templateName;

  final String? templateIndex;
  final int quantity;
  final bool equipped;
  final bool attuned;
  final int? charges;
  final int? chargesMax;
  final String? notes;
  final int sortOrder;

  final ItemOverrides overrides;
  final EffectiveItem effective;

  final bool isCustom;

  bool get hasOverrides => !overrides.isEmpty;

  bool get isMarked => isCustom || hasOverrides;

  CharacterItem copyWith({
    int? quantity,
    bool? equipped,
    bool? attuned,
    int? charges,
    String? notes,
  }) => CharacterItem(
    id: id,
    templateId: templateId,
    templateName: templateName,
    templateIndex: templateIndex,
    quantity: quantity ?? this.quantity,
    equipped: equipped ?? this.equipped,
    attuned: attuned ?? this.attuned,
    charges: charges ?? this.charges,
    chargesMax: chargesMax,
    notes: notes ?? this.notes,
    sortOrder: sortOrder,
    overrides: overrides,
    effective: effective,
    isCustom: isCustom,
  );
}
