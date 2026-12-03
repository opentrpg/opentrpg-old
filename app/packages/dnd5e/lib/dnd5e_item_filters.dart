import 'package:opentrpg_core/core/systems/game_system_ui.dart';

import 'l10n/dnd5e_l10n.dart';

List<ItemSubcategoryFilter> dnd5eItemSubcategoryFilters(Dnd5eLocalizations l, String? category) =>
    switch (category) {
      'Weapon' => [_f('Simple', l.dnd5eItemFilterSimple), _f('Martial', l.dnd5eItemFilterMartial)],
      'Armor' => [
        _f('Light', l.dnd5eItemFilterLight),
        _f('Medium', l.dnd5eItemFilterMedium),
        _f('Heavy', l.dnd5eItemFilterHeavy),
      ],
      'AdventuringGear' => [
        _f('Standard', l.dnd5eItemFilterStandardGear),
        _f('Equipment Packs', l.dnd5eItemFilterPacks),
        _f('Kits', l.dnd5eItemFilterKits),
        _f('Arcane', l.dnd5eItemFilterArcaneFoci),
        _f('Druidic', l.dnd5eItemFilterDruidicFoci),
        _f('Holy', l.dnd5eItemFilterHolySymbols),
      ],
      'Tool' => [
        _f('Artisan', l.dnd5eItemFilterArtisan),
        _f('Musical', l.dnd5eItemFilterInstruments),
        _f('Gaming', l.dnd5eItemFilterGames),
        _f('Other', l.dnd5eItemFilterOtherTools),
      ],
      'Mount' => [
        _f('Mounts', l.dnd5eItemFilterMounts),
        _f('Tack', l.dnd5eItemFilterTack),
        _f('Waterborne', l.dnd5eItemFilterWaterborne),
      ],
      'Consumable' => [
        _f('Potion', l.dnd5eItemFilterPotions),
        _f('Scroll', l.dnd5eItemFilterScrolls),
        _f('Ammunition', l.catalogItemAmmunition),
      ],
      null => [
        _f('Weapon', l.proficienciesWeapons),
        _f('Armor', l.proficienciesArmor),
        _f('Potion', l.dnd5eItemFilterPotions),
        _f('Scroll', l.dnd5eItemFilterScrolls),
        _f('Ring', l.dnd5eItemFilterRings),
        _f('Wand', l.dnd5eItemFilterWands),
        _f('Staff', l.dnd5eItemFilterStaves),
        _f('Rod', l.dnd5eItemFilterRods),
        _f('Wondrous', l.dnd5eItemFilterWondrous),
      ],
      _ => const [],
    };

ItemSubcategoryFilter _f(String prefix, String label) => (prefix: prefix, label: label);
