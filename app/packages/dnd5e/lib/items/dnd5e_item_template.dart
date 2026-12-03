import 'package:opentrpg_core/features/items/data/models.dart';

import '../catalog/data/models.dart' show ItemModifier;
import 'dnd5e_item.dart';

class ItemTemplateInput {
  const ItemTemplateInput({
    required this.name,
    required this.category,
    this.subcategory,
    this.rarity,
    this.requiresAttunement = false,
    this.cost,
    this.weight,
    this.damageDice,
    this.damageType,
    this.versatileDice,
    this.properties = const [],
    this.rangeNormal,
    this.rangeLong,
    this.armorClassBase,
    this.addDexModifier,
    this.maxDexBonus,
    this.strengthMinimum,
    this.stealthDisadvantage = false,
    this.description = const [],
    this.effects = const [],
    this.modifiers = const [],
  });

  final String name;
  final String category;
  final String? subcategory;
  final String? rarity;
  final bool requiresAttunement;
  final int? cost;
  final double? weight;
  final String? damageDice;
  final String? damageType;
  final String? versatileDice;
  final List<String> properties;
  final int? rangeNormal;
  final int? rangeLong;
  final int? armorClassBase;
  final bool? addDexModifier;
  final int? maxDexBonus;
  final int? strengthMinimum;
  final bool stealthDisadvantage;
  final List<String> description;
  final List<String> effects;

  final List<ItemModifier> modifiers;

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'subcategory': ?subcategory,
    'cost': ?cost,
    'weight': ?weight,
    'description': description,
    'system': {
      'rarity': ?rarity,
      'requiresAttunement': requiresAttunement,
      if (damageDice != null)
        'damage': {'dice': damageDice, 'type': ?damageType, 'versatile': ?versatileDice},
      'properties': properties,
      if (rangeNormal != null || rangeLong != null)
        'range': {'normal': ?rangeNormal, 'long': ?rangeLong},
      if (armorClassBase != null)
        'armor': {
          'base': armorClassBase,
          'addDex': ?addDexModifier,
          'maxDex': ?maxDexBonus,
          'strengthMinimum': ?strengthMinimum,
          'stealthDisadvantage': stealthDisadvantage,
        },
      'effects': effects,
      'modifiers': [for (final m in modifiers) m.toJson()],
    },
  };
}

const itemRarities = <String>[
  'Common',
  'Uncommon',
  'Rare',
  'VeryRare',
  'Legendary',
  'Artifact',
  'Varies',
];

bool canEquip(EffectiveItem item) {
  const equippable = {'weapon', 'armor', 'shield', 'magicitem'};
  if (equippable.contains(item.category.toLowerCase())) return true;
  if (item.isConsumable) return false;
  return item.modifiers.isNotEmpty ||
      item.effects.isNotEmpty ||
      item.armor != null ||
      item.damage != null ||
      item.requiresAttunement;
}
