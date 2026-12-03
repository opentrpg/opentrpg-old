import '../../../i18n/glossary.dart';
import '../../../l10n/dnd5e_l10n.dart';

export 'package:opentrpg_core/core/ui/breakdown.dart' show formatModifier;
export 'package:opentrpg_core/features/characters/domain/character_permissions.dart';

const damageTypeLabels = glossaryDamageTypes;

String damageTypeLabel(String damageType) =>
    damageTypeLabels[damageType.toLowerCase()] ?? damageType;

const conditionLabels = glossaryConditions;

String conditionLabel(String condition) =>
    conditionLabels[condition.toLowerCase()] ?? condition.replaceAll('-', ' ');

String conditionTitle(Dnd5eLocalizations l, String index, [String? catalogName, String? note]) {
  if (index.startsWith('ritual-')) {
    final spell = note?.trim().isNotEmpty ?? false
        ? note!.trim()
        : _capitalized(index.substring('ritual-'.length).replaceAll('-', ' '));
    return l.characterFormatRitualActive(spell);
  }
  final label = conditionLabels[index.toLowerCase()];
  if (label != null) return _capitalized(label);
  if (catalogName != null && catalogName.trim().isNotEmpty) return catalogName.trim();
  return _capitalized(index.replaceAll('-', ' '));
}

String _capitalized(String text) =>
    text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

String sizeLabel(String size) => localizedTerm(GlossaryGroup.sizes, size, capitalize: true);

String speedModeLabel(Dnd5eLocalizations l, String mode) => switch (mode) {
  'swim' => l.characterFormatSpeedSwim,
  'climb' => l.characterFormatSpeedClimb,
  'fly' => l.characterFormatSpeedFly,
  _ => mode,
};

String? armorWeaponProficiencyLabel(Dnd5eLocalizations l, String key) => switch (key) {
  'light-armor' => l.characterFormatProficiencyLightArmor,
  'medium-armor' => l.characterFormatProficiencyMediumArmor,
  'heavy-armor' => l.characterFormatProficiencyHeavyArmor,
  'all-armor' => l.characterFormatProficiencyAllArmor,
  'shields' => l.characterFormatProficiencyShields,
  'exotic-armor' => l.characterFormatProficiencyExoticArmor,
  'simple-weapons' => l.characterFormatProficiencySimpleWeapons,
  'martial-weapons' => l.characterFormatProficiencyMartialWeapons,
  'exotic-weapons' => l.characterFormatProficiencyExoticWeapons,
  'simple-firearms' => l.characterFormatProficiencySimpleFirearms,
  'martial-firearms' => l.characterFormatProficiencyMartialFirearms,
  'exotic-firearms' => l.characterFormatProficiencyExoticFirearms,
  'bombs' => l.characterFormatProficiencyBombs,
  _ => null,
};
