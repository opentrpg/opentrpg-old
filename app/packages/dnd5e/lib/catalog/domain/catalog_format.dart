import 'package:opentrpg_core/core/requirements/recharge.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';

import '../../i18n/glossary.dart';
import '../../l10n/dnd5e_l10n.dart';

export 'package:opentrpg_core/core/ui/text_format.dart';

export '../../items/dnd5e_weight.dart' show formatWeightLb;

export '../../items/item_categories.dart' show itemCategories, itemCategoryLabel;

String formatCostCp(int? costCp, {bool allCoins = false}) {
  if (costCp == null) return '—';
  if (costCp <= 0) return formatCoins(0);
  return formatCoins(costCp, coins: allCoins ? coinValuesCp.keys : const ['gp', 'sp', 'cp']);
}

String formatShortfallCp(int missingCp, int priceCp) {
  if (missingCp <= 0) return formatCoins(0);
  final unit = priceCp % 100 == 0
      ? 100
      : priceCp % 10 == 0
      ? 10
      : 1;
  final rounded = (missingCp + unit - 1) ~/ unit * unit;
  return formatCoins(rounded, coins: const ['gp', 'sp', 'cp']);
}

String abilityLabel(Dnd5eLocalizations l, String ability) {
  final key = ability.toLowerCase();
  if (key.startsWith('str')) return l.catalogFormatAbilityStr;
  if (key.startsWith('dex')) return l.catalogFormatAbilityDex;
  if (key.startsWith('con')) return l.catalogFormatAbilityCon;
  if (key.startsWith('int')) return l.catalogFormatAbilityInt;
  if (key.startsWith('wis')) return l.catalogFormatAbilityWis;
  if (key.startsWith('cha')) return l.catalogFormatAbilityCha;
  return ability;
}

String _normalize(String value) => value.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');

String rarityLabel(Dnd5eLocalizations l, String? rarity) {
  if (rarity == null) return '';
  return switch (_normalize(rarity)) {
    'common' => l.catalogFormatRarityCommon,
    'uncommon' => l.catalogFormatRarityUncommon,
    'rare' => l.catalogFormatRarityRare,
    'veryrare' => l.catalogFormatRarityVeryRare,
    'legendary' => l.catalogFormatRarityLegendary,
    'artifact' => l.catalogFormatRarityArtifact,
    'varies' => l.catalogFormatRarityVaries,
    _ => rarity,
  };
}

String spellLevelLabel(Dnd5eLocalizations l, int level) =>
    level == 0 ? l.catalogFormatCantrip : l.catalogFormatSpellLevel(level);

String ruleCategoryLabel(Dnd5eLocalizations l, String category) {
  final known = switch (category.toLowerCase()) {
    'variant' => l.catalogFormatRuleCategoryVariant,
    'multiclassing' => l.catalogFormatRuleCategoryMulticlassing,
    'equipment' => l.catalogFormatRuleCategoryEquipment,
    'general' => l.catalogFormatRuleCategoryGeneral,
    'combat' => l.catalogFormatRuleCategoryCombat,
    'spellcasting' => l.catalogFormatRuleCategorySpellcasting,
    'adventuring' => l.catalogFormatRuleCategoryAdventuring,
    _ => null,
  };
  if (known != null) return known;
  return category.isEmpty ? category : '${category[0].toUpperCase()}${category.substring(1)}';
}

String spellProgressionLabel(Dnd5eLocalizations l, String progression) =>
    switch (progression.toLowerCase()) {
      'full' => l.catalogFormatProgressionFull,
      'half' => l.catalogFormatProgressionHalf,
      'third' => l.catalogFormatProgressionThird,
      'pact' => l.catalogFormatProgressionPact,
      'table' => l.catalogFormatProgressionTable,
      'hitpoints' => l.catalogFormatProgressionHitPoints,
      'ritualsonly' => l.catalogFormatProgressionRitualsOnly,
      _ => progression,
    };

String spellPreparationLabel(Dnd5eLocalizations l, String preparation) =>
    switch (preparation.toLowerCase()) {
      'prepared' => l.catalogFormatPreparationPrepared,
      'known' => l.catalogFormatPreparationKnown,
      _ => preparation,
    };

String rechargeLabel(
  Dnd5eLocalizations l,
  CoreLocalizations core,
  String recharge, [
  String? rechargeText,
]) => switch (recharge.toLowerCase()) {
  'longrest' => l.catalogFormatRechargeLongRest,
  'shortrest' => l.catalogFormatRechargeShortRest,
  'dawn' => l.catalogFormatRechargeDawn,
  'initiative' => l.catalogFormatRechargeInitiative,
  'none' || '' => l.catalogFormatRechargeNone,
  _ => rechargeLabelOf(core, recharge, rechargeText),
};

String resourceMaxLabel(Dnd5eLocalizations l, String max) {
  final formula = max.trim();
  if (formula == 'proficiencyBonus') return l.catalogFormatMaxProficiency;
  if (formula.startsWith('mod:')) {
    return l.catalogFormatMaxAbilityMod(abilityLabel(l, formula.substring(4)));
  }
  if (formula.startsWith('level')) return l.catalogFormatMaxClassLevel;
  return formula;
}
