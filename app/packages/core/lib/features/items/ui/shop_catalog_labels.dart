import '../../../l10n/core_l10n.dart';
import 'shop_presets.dart';

String shopCatalogFilterLabel(CoreLocalizations l, ShopCatalogFilter filter) => switch (filter) {
  ShopCatalogFilter.simpleWeapons => l.shopCatalogFilterSimpleWeapons,
  ShopCatalogFilter.martialWeapons => l.shopCatalogFilterMartialWeapons,
  ShopCatalogFilter.armor => l.shopCatalogFilterArmor,
  ShopCatalogFilter.adventuringGear => l.shopCatalogFilterAdventuringGear,
  ShopCatalogFilter.tools => l.shopCatalogFilterTools,
  ShopCatalogFilter.mounts => l.shopCatalogFilterMounts,
  ShopCatalogFilter.potions => l.shopCatalogFilterPotions,
};

String shopPresetLabel(CoreLocalizations l, ShopPreset preset) => switch (preset) {
  ShopPreset.smithy => l.shopPresetSmithy,
  ShopPreset.armory => l.shopPresetArmory,
  ShopPreset.generalStore => l.shopPresetGeneralStore,
  ShopPreset.alchemist => l.shopPresetAlchemist,
};
