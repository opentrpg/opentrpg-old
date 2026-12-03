import '../../../core/requirements/requirement.dart';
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
    this.charges,
    this.chargesMax,
    this.notes,
    this.sortOrder = 0,
    this.overrides = const ItemOverrides(),
    required this.effective,
    this.isCustom = false,
    this.system = const {},
    this.uses,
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
      charges: jsonInt(json['charges']),
      chargesMax: jsonInt(json['chargesMax']),
      notes: jsonStrOrNull(json['notes']),
      sortOrder: jsonInt(json['sortOrder']) ?? 0,
      overrides: overrides,
      effective: EffectiveItem.fromJson(json['effective']),
      isCustom: jsonBool(json['isCustom'], templateId == null || !overrides.isEmpty),
      system: jsonMap(json['system']) ?? const {},
      uses: ElementUses.maybeFromJson(json['uses']),
    );
  }

  final String id;
  final String? templateId;
  final String? templateName;

  final String? templateIndex;
  final int quantity;
  final bool equipped;
  final int? charges;
  final int? chargesMax;
  final String? notes;
  final int sortOrder;

  final ItemOverrides overrides;
  final EffectiveItem effective;

  final bool isCustom;

  final Map<String, dynamic> system;

  final ElementUses? uses;

  bool get hasOverrides => !overrides.isEmpty;

  bool get isMarked => isCustom || hasOverrides;

  CharacterItem copyWith({
    int? quantity,
    bool? equipped,
    int? charges,
    String? notes,
    Map<String, dynamic>? system,
  }) => CharacterItem(
    id: id,
    templateId: templateId,
    templateName: templateName,
    templateIndex: templateIndex,
    quantity: quantity ?? this.quantity,
    equipped: equipped ?? this.equipped,
    charges: charges ?? this.charges,
    chargesMax: chargesMax,
    notes: notes ?? this.notes,
    sortOrder: sortOrder,
    overrides: overrides,
    effective: effective,
    isCustom: isCustom,
    system: system ?? this.system,
    uses: uses,
  );
}
