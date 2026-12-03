import 'package:opentrpg_core/features/items/data/models.dart';

import '../catalog/data/json_readers.dart';
import '../catalog/data/models.dart' show ItemArmor, ItemDamage, ItemModifier;

export '../catalog/data/models.dart' show ItemArmor, ItemDamage, ItemModifier;
export 'dnd5e_item_overrides.dart';
export 'dnd5e_item_template.dart';

const maxAttunedItems = 3;

class Dnd5eItem {
  const Dnd5eItem({
    this.rarity,
    this.requiresAttunement = false,
    this.damage,
    this.properties = const [],
    this.rangeNormal,
    this.rangeLong,
    this.armor,
    this.attackBonus = 0,
    this.damageBonus = 0,
    this.modifiers = const [],
  });

  factory Dnd5eItem.fromJson(Map<String, dynamic> json) {
    final damageJson = jsonMap(json['damage']);
    final dice = jsonStrOrNull(damageJson?['dice']);
    final armorJson = jsonMap(json['armor']);
    final base = jsonInt(armorJson?['base']);
    final rangeJson = jsonMap(json['range']);
    return Dnd5eItem(
      rarity: jsonStrOrNull(json['rarity']),
      requiresAttunement: jsonBool(json['requiresAttunement']),
      damage: dice == null
          ? null
          : ItemDamage(
              dice: dice,
              type: jsonStrOrNull(damageJson?['type']),
              versatileDice: jsonStrOrNull(
                damageJson?['versatile'] ?? damageJson?['versatileDice'],
              ),
            ),
      properties: jsonStrItems(json['properties']),
      rangeNormal: jsonInt(rangeJson?['normal']),
      rangeLong: jsonInt(rangeJson?['long']),
      armor: base == null
          ? null
          : ItemArmor(
              baseAc: base,
              addDexModifier: jsonBoolOrNull(armorJson?['addDex']),
              maxDexBonus: jsonInt(armorJson?['maxDex']),
              strengthMinimum: jsonInt(armorJson?['strengthMinimum']),
              stealthDisadvantage: jsonBool(armorJson?['stealthDisadvantage']),
            ),
      attackBonus: jsonInt(json['attackBonus']) ?? 0,
      damageBonus: jsonInt(json['damageBonus']) ?? 0,
      modifiers: ItemModifier.listFromJson(json['modifiers']),
    );
  }

  static final _cache = Expando<Dnd5eItem>('dnd5eItem');

  static Dnd5eItem of(EffectiveItem item) => _cache[item] ??= Dnd5eItem.fromJson(item.raw);

  final String? rarity;
  final bool requiresAttunement;
  final ItemDamage? damage;
  final List<String> properties;
  final int? rangeNormal;
  final int? rangeLong;
  final ItemArmor? armor;
  final int attackBonus;
  final int damageBonus;

  final List<ItemModifier> modifiers;

  Map<String, dynamic> toJson() => {
    'rarity': ?rarity,
    'requiresAttunement': requiresAttunement,
    if (damage != null)
      'damage': {'dice': damage!.dice, 'type': ?damage!.type, 'versatile': ?damage!.versatileDice},
    'properties': properties,
    if (rangeNormal != null || rangeLong != null)
      'range': {'normal': ?rangeNormal, 'long': ?rangeLong},
    if (armor != null)
      'armor': {
        'base': ?armor!.baseAc,
        'addDex': ?armor!.addDexModifier,
        'maxDex': ?armor!.maxDexBonus,
        'strengthMinimum': ?armor!.strengthMinimum,
        'stealthDisadvantage': armor!.stealthDisadvantage,
      },
    'attackBonus': attackBonus,
    'damageBonus': damageBonus,
    'modifiers': [for (final m in modifiers) m.toJson()],
  };
}

EffectiveItem dnd5eEffectiveItem({
  required String name,
  String category = '',
  String? subcategory,
  String? rarity,
  bool requiresAttunement = false,
  double? weightLb,
  int? costCp,
  ItemDamage? damage,
  List<String> properties = const [],
  int? rangeNormal,
  int? rangeLong,
  ItemArmor? armor,
  int attackBonus = 0,
  int damageBonus = 0,
  List<String> effects = const [],
  List<String> description = const [],
  List<ItemModifier> modifiers = const [],
}) {
  final system = Dnd5eItem(
    rarity: rarity,
    requiresAttunement: requiresAttunement,
    damage: damage,
    properties: properties,
    rangeNormal: rangeNormal,
    rangeLong: rangeLong,
    armor: armor,
    attackBonus: attackBonus,
    damageBonus: damageBonus,
    modifiers: modifiers,
  );
  final item = EffectiveItem(
    name: name,
    category: category,
    subcategory: subcategory,
    weight: weightLb,
    description: description,
    system: {'effects': effects},
    raw: {
      'name': name,
      'category': category,
      'subcategory': ?subcategory,
      'weightLb': ?weightLb,
      'costCp': ?costCp,
      'effects': effects,
      'description': description,
      ...system.toJson(),
    },
  );
  Dnd5eItem._cache[item] = system;
  return item;
}

extension Dnd5eEffectiveItem on EffectiveItem {
  Dnd5eItem get dnd5e => Dnd5eItem.of(this);

  String? get rarity => dnd5e.rarity;
  bool get requiresAttunement => dnd5e.requiresAttunement;
  ItemDamage? get damage => dnd5e.damage;
  List<String> get properties => dnd5e.properties;
  int? get rangeNormal => dnd5e.rangeNormal;
  int? get rangeLong => dnd5e.rangeLong;
  ItemArmor? get armor => dnd5e.armor;
  int get attackBonus => dnd5e.attackBonus;
  int get damageBonus => dnd5e.damageBonus;
  List<ItemModifier> get modifiers => dnd5e.modifiers;
  List<String> get effects => jsonStrList(system['effects']);
}
