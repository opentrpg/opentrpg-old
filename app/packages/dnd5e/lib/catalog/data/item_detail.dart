import 'package:opentrpg_core/features/items/data/models.dart' show ItemSummary;

import '../../i18n/glossary.dart';

import 'item_modifier.dart';
import 'json_readers.dart';

extension Dnd5eItemSummary on ItemSummary {
  String? get rarity => jsonStrOrNull(raw['rarity']);
  bool get requiresAttunement => jsonBool(raw['requiresAttunement']);

  String? get localizedName => localizedNameOf(raw);

  String get displayName => localizedTerm(
    GlossaryGroup.items,
    name,
    index: index,
    localized: localizedName,
    capitalize: true,
  );
}

class ItemDamage {
  const ItemDamage({required this.dice, this.type, this.versatileDice});

  final String dice;
  final String? type;
  final String? versatileDice;
}

class ItemArmor {
  const ItemArmor({
    this.baseAc,
    this.addDexModifier,
    this.maxDexBonus,
    this.strengthMinimum,
    this.stealthDisadvantage = false,
  });

  final int? baseAc;
  final bool? addDexModifier;
  final int? maxDexBonus;
  final int? strengthMinimum;
  final bool stealthDisadvantage;
}

class ItemDetail extends ItemSummary {
  const ItemDetail({
    required super.id,
    required super.name,
    super.index,
    super.category,
    super.subcategory,
    this.rarity,
    this.requiresAttunement = false,
    super.costCp,
    super.weightLb,
    super.source,
    super.raw,
    this.damage,
    this.armor,
    this.rangeNormal,
    this.rangeLong,
    this.properties = const [],
    this.description = const [],
    this.effects = const [],
    this.modifiers = const [],
    this.systemData = const {},
  });

  factory ItemDetail.fromJson(Map<String, dynamic> json) {
    final summary = ItemSummary.fromJson(json);

    final damageJson = jsonMap(json['damage']);
    final dice = jsonStrOrNull(damageJson?['dice'] ?? json['damageDice']);
    final versatile = jsonStrOrNull(damageJson?['versatileDice'] ?? json['versatileDice']);
    final damage = dice == null
        ? null
        : ItemDamage(
            dice: dice,
            type: jsonStrOrNull(jsonName(damageJson?['type'] ?? json['damageType'])),
            versatileDice: versatile,
          );

    final armorJson = jsonMap(json['armor']) ?? jsonMap(json['armorClass']) ?? const {};
    final baseAc = jsonInt(
      armorJson['base'] ??
          armorJson['armorClassBase'] ??
          json['armorClassBase'] ??
          (json['armorClass'] is Map ? null : json['armorClass']),
    );
    final armor = baseAc == null
        ? null
        : ItemArmor(
            baseAc: baseAc,
            addDexModifier: jsonBoolOrNull(armorJson['addDexModifier'] ?? json['addDexModifier']),
            maxDexBonus: jsonInt(armorJson['maxDexBonus'] ?? json['maxDexBonus']),
            strengthMinimum: jsonInt(armorJson['strengthMinimum'] ?? json['strengthMinimum']),
            stealthDisadvantage: jsonBool(
              armorJson['stealthDisadvantage'] ?? json['stealthDisadvantage'],
            ),
          );

    final rangeJson = jsonMap(json['range']);
    return ItemDetail(
      id: summary.id,
      index: summary.index,
      name: summary.name,
      category: summary.category,
      subcategory: summary.subcategory,
      rarity: jsonStrOrNull(json['rarity']),
      requiresAttunement: jsonBool(json['requiresAttunement']),
      costCp: summary.costCp,
      weightLb: summary.weightLb,
      source: summary.source,
      raw: json,
      damage: damage,
      armor: armor,
      rangeNormal: jsonInt(rangeJson?['normal'] ?? json['rangeNormal']),
      rangeLong: jsonInt(rangeJson?['long'] ?? json['rangeLong']),
      properties: jsonNameList(json['properties']),
      description: jsonStrList(json['description']),
      effects: jsonStrList(json['effects']),
      modifiers: ItemModifier.listFromJson(json['modifiers']),
      systemData: jsonMap(json['systemData']) ?? const {},
    );
  }

  final String? rarity;

  final Map<String, dynamic> systemData;

  String? get special => jsonStrOrNull(systemData['special']);

  bool get isTool => jsonBool(systemData['tool']);

  bool get isAmmunition => jsonBool(systemData['ammunition']);

  int? get firearmReload => jsonInt(jsonMap(systemData['firearm'])?['reload']);

  int? get firearmMisfire => jsonInt(jsonMap(systemData['firearm'])?['misfire']);

  final bool requiresAttunement;

  final ItemDamage? damage;
  final ItemArmor? armor;
  final int? rangeNormal;
  final int? rangeLong;

  final List<String> properties;
  final List<String> description;

  final List<String> effects;

  final List<ItemModifier> modifiers;
}
