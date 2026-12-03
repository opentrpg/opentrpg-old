import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';
import 'package:opentrpg_core/features/items/data/models.dart' show ItemSummary;

import '../../i18n/glossary.dart';

import 'item_modifier.dart';
import 'json_readers.dart';

extension Dnd5eItemSummary on ItemSummary {
  String? get rarity => jsonStrOrNull(system['rarity']);
  bool get requiresAttunement => jsonBool(system['requiresAttunement']);

  String get displayName => elementTerm(
    GlossaryGroup.items,
    name,
    index: index,
    contentLanguage: language,
    original: original,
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
    super.cost,
    super.weight,
    super.source,
    super.system,
    super.raw,
    super.language,
    super.original,
    this.damage,
    this.armor,
    this.rangeNormal,
    this.rangeLong,
    this.properties = const [],
    this.description = const [],
    this.effects = const [],
    this.modifiers = const [],
    this.provenance,
  });

  factory ItemDetail.fromJson(Map<String, dynamic> json) {
    final summary = ItemSummary.fromJson(json);

    final system = summary.system;
    final damageJson = jsonMap(system['damage']);
    final dice = jsonStrOrNull(damageJson?['dice']);
    final damage = dice == null
        ? null
        : ItemDamage(
            dice: dice,
            type: jsonStrOrNull(damageJson?['type']),
            versatileDice: jsonStrOrNull(damageJson?['versatile']),
          );

    final armorJson = jsonMap(system['armor']) ?? const {};
    final baseAc = jsonInt(armorJson['base']);
    final armor = baseAc == null
        ? null
        : ItemArmor(
            baseAc: baseAc,
            addDexModifier: jsonBoolOrNull(armorJson['addDex']),
            maxDexBonus: jsonInt(armorJson['maxDex']),
            strengthMinimum: jsonInt(armorJson['strengthMinimum']),
            stealthDisadvantage: jsonBool(armorJson['stealthDisadvantage']),
          );

    final rangeJson = jsonMap(system['range']);
    return ItemDetail(
      provenance: CatalogProvenance.fromJson(json['provenance']),
      id: summary.id,
      index: summary.index,
      name: summary.name,
      category: summary.category,
      subcategory: summary.subcategory,
      rarity: jsonStrOrNull(system['rarity']),
      requiresAttunement: jsonBool(system['requiresAttunement']),
      cost: summary.cost,
      weight: summary.weight,
      source: summary.source,
      system: system,
      raw: json,
      language: summary.language,
      original: summary.original,
      damage: damage,
      armor: armor,
      rangeNormal: jsonInt(rangeJson?['normal']),
      rangeLong: jsonInt(rangeJson?['long']),
      properties: jsonStrList(system['properties']),
      description: jsonStrList(json['description']),
      effects: jsonStrList(system['effects']),
      modifiers: ItemModifier.listFromJson(system['modifiers']),
    );
  }

  final String? rarity;

  String? get special => jsonStrOrNull(system['special']);

  bool get isTool => jsonBool(system['tool']);

  bool get isAmmunition => jsonBool(system['ammunition']);

  int? get firearmReload => jsonInt(jsonMap(system['firearm'])?['reload']);

  int? get firearmMisfire => jsonInt(jsonMap(system['firearm'])?['misfire']);

  final bool requiresAttunement;

  final ItemDamage? damage;
  final ItemArmor? armor;
  final int? rangeNormal;
  final int? rangeLong;

  final List<String> properties;
  final List<String> description;

  final List<String> effects;

  final List<ItemModifier> modifiers;

  final CatalogProvenance? provenance;
}
