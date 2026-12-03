import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import '../l10n/dnd5e_l10n.dart';

String _normalizeCategory(String value) => value.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');

Dnd5eLocalizations _texts(Dnd5eLocalizations? l) => l ?? lookupDnd5eLocalizations(deviceLocale());

Map<String, String> itemCategoryPlurals([Dnd5eLocalizations? l]) {
  final t = _texts(l);
  return {
    'Weapon': t.itemCategoryPluralWeapon,
    'Armor': t.itemCategoryPluralArmor,
    'Shield': t.itemCategoryPluralShield,
    'AdventuringGear': t.itemCategoryPluralAdventuringGear,
    'Tool': t.itemCategoryPluralTool,
    'Mount': t.itemCategoryPluralMount,
    'Consumable': t.itemCategoryPluralConsumable,
    'MagicItem': t.itemCategoryPluralMagicItem,
    'Other': t.itemCategoryPluralOther,
  };
}

Map<String, String> get itemCategories => itemCategoryPlurals();

String itemCategoryLabel(String? category, [Dnd5eLocalizations? l]) {
  if (category == null) return '';
  final t = _texts(l);
  final names = {
    'weapon': t.itemCategoryWeapon,
    'armor': t.itemCategoryArmor,
    'shield': t.itemCategoryShield,
    'adventuringgear': t.itemCategoryAdventuringGear,
    'tool': t.itemCategoryTool,
    'mount': t.itemCategoryMount,
    'consumable': t.itemCategoryConsumable,
    'magicitem': t.itemCategoryMagicItem,
    'other': t.itemCategoryOther,
  };
  return names[_normalizeCategory(category)] ?? category;
}

const _categoryIcons = {
  'weapon': AppIcons.itemWeapon,
  'armor': AppIcons.itemArmor,
  'shield': AppIcons.itemShield,
  'adventuringgear': AppIcons.itemGear,
  'tool': AppIcons.itemTool,
  'mount': AppIcons.itemMount,
  'consumable': AppIcons.itemConsumable,
  'magicitem': AppIcons.itemMagic,
};

AppIcons itemCategoryIcon(String? category, {String? subcategory}) {
  final ammunition = _normalizeCategory(subcategory ?? '').startsWith('ammunition');
  if (ammunition) return AppIcons.itemAmmunition;
  return _categoryIcons[_normalizeCategory(category ?? '')] ?? AppIcons.itemOther;
}
