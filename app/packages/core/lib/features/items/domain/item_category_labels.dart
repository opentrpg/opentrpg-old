import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';

String _normalizeCategory(String value) => value.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');

CoreLocalizations _texts(CoreLocalizations? l) => l ?? lookupCoreLocalizations(deviceLocale());

Map<String, String> itemCategoryPlurals([CoreLocalizations? l]) {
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

String itemCategoryLabel(String? category, [CoreLocalizations? l]) {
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
