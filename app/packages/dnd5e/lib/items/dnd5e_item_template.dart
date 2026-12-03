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
    this.costCp,
    this.weightLb,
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
  final int? costCp;
  final double? weightLb;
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
    'rarity': ?rarity,
    'requiresAttunement': requiresAttunement,
    'costCp': ?costCp,
    'weightLb': ?weightLb,
    'damageDice': ?damageDice,
    'damageType': ?damageType,
    'versatileDice': ?versatileDice,
    'properties': properties,
    'rangeNormal': ?rangeNormal,
    'rangeLong': ?rangeLong,
    'armorClassBase': ?armorClassBase,
    'addDexModifier': ?addDexModifier,
    'maxDexBonus': ?maxDexBonus,
    'strengthMinimum': ?strengthMinimum,
    'stealthDisadvantage': stealthDisadvantage,
    'description': description,
    'effects': effects,
    'modifiers': [for (final m in modifiers) m.toJson()],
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
