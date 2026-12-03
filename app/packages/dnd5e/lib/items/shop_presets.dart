import 'package:opentrpg_core/core/systems/game_system_ui.dart';

import '../l10n/dnd5e_l10n.dart';

const _smithy = <String, int?>{
  'hammer': null,
  'hammer-sledge': null,
  'crowbar': null,
  'piton': null,
  'spike-iron': null,
  'chain-10-feet': null,
  'manacles': null,
  'lock': null,
  'grappling-hook': null,
  'pot-iron': null,
  'shovel': null,
  'pick-miners': null,
  'smiths-tools': null,
  'dagger': null,
  'handaxe': null,
  'mace': null,
  'sickle': null,
  'spear': null,
  'light-hammer': null,
  'warhammer': null,
  'shield': null,
};

const _armory = <String, int?>{
  'club': null,
  'dagger': null,
  'quarterstaff': null,
  'spear': null,
  'crossbow-light': null,
  'shortbow': null,
  'sling': null,
  'longsword': null,
  'shortsword': null,
  'rapier': null,
  'scimitar': null,
  'battleaxe': null,
  'greataxe': null,
  'greatsword': null,
  'halberd': null,
  'longbow': null,
  'crossbow-heavy': null,
  'crossbow-hand': null,
  'padded-armor': null,
  'leather-armor': null,
  'studded-leather-armor': null,
  'hide-armor': null,
  'chain-shirt': null,
  'scale-mail': null,
  'breastplate': null,
  'chain-mail': null,
  'splint-armor': null,
  'plate-armor': null,
  'shield': null,
  'arrow': null,
  'crossbow-bolt': null,
  'sling-bullet': null,
  'quiver': null,
};

const _generalStore = <String, int?>{
  'backpack': null,
  'bedroll': null,
  'blanket': null,
  'candle': null,
  'chalk-1-piece': null,
  'clothes-common': null,
  'clothes-travelers': null,
  'flask-or-tankard': null,
  'rope-hempen-50-feet': null,
  'lantern-hooded': null,
  'oil-flask': null,
  'rations-1-day': null,
  'sack': null,
  'tinderbox': null,
  'torch': null,
  'waterskin': null,
  'mess-kit': null,
  'pouch': null,
  'soap': null,
  'whetstone': null,
  'explorers-pack': null,
  'dungeoneers-pack': null,
  'fishing-tackle': null,
  'tent-two-person': null,
};

const _alchemist = <String, int?>{
  'acid-vial': null,
  'alchemists-fire-flask': null,
  'antitoxin-vial': null,
  'oil-flask': null,
  'perfume-vial': null,
  'vial': null,
  'bottle-glass': null,
  'alchemists-supplies': null,
  'herbalism-kit': null,
  'healers-kit': null,
  'poison-basic-vial': null,
  'potion-of-healing-common': 5000,
};

List<ShopPreset> dnd5eShopPresets(Dnd5eLocalizations l) => [
  ShopPreset(id: 'smithy', label: l.shopPresetSmithy, items: _smithy),
  ShopPreset(id: 'armory', label: l.shopPresetArmory, items: _armory),
  ShopPreset(id: 'generalStore', label: l.shopPresetGeneralStore, items: _generalStore),
  ShopPreset(id: 'alchemist', label: l.shopPresetAlchemist, items: _alchemist),
];

const _filters = [
  (id: 'simpleWeapons', category: 'Weapon', subcategory: 'Simple'),
  (id: 'martialWeapons', category: 'Weapon', subcategory: 'Martial'),
  (id: 'armor', category: 'Armor,Shield', subcategory: null),
  (id: 'adventuringGear', category: 'AdventuringGear,Consumable', subcategory: null),
  (id: 'tools', category: 'Tool', subcategory: null),
  (id: 'mounts', category: 'Mount', subcategory: null),
  (id: 'potions', category: null, subcategory: 'Potion'),
];

List<ShopCatalogFilter> dnd5eShopCatalogFilters(Dnd5eLocalizations l) {
  final labels = {
    'simpleWeapons': l.shopCatalogFilterSimpleWeapons,
    'martialWeapons': l.shopCatalogFilterMartialWeapons,
    'armor': l.shopCatalogFilterArmor,
    'adventuringGear': l.shopCatalogFilterAdventuringGear,
    'tools': l.shopCatalogFilterTools,
    'mounts': l.shopCatalogFilterMounts,
    'potions': l.shopCatalogFilterPotions,
  };
  return [
    for (final f in _filters)
      ShopCatalogFilter(
        id: f.id,
        label: labels[f.id]!,
        category: f.category,
        subcategory: f.subcategory,
      ),
  ];
}
