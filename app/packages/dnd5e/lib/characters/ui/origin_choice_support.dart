import '../../l10n/dnd5e_l10n.dart';
import '../../i18n/glossary.dart';
import '../domain/character_format.dart' show damageTypeLabel, skillLabel;
import '../models.dart';

const originSearchThreshold = 8;

String originSourceLabel(Dnd5eLocalizations l, String source) => switch (source) {
  'subrace' => l.originChoicesSourceSubrace,
  'background' => l.originChoicesSourceBackground,
  'campaign' => l.originChoicesSourceCampaign,
  classChoiceSource => l.originChoicesSourceClass,
  _ => l.originChoicesSourceRace,
};

String originTextLabel(Dnd5eLocalizations l, OriginChoice choice, int slot) =>
    switch (choice.kind) {
      OriginChoiceKind.language => l.originChoicesLanguage(slot + 1),
      OriginChoiceKind.tool => l.originChoicesTool(slot + 1),
      _ => l.originChoicesValue(slot + 1),
    };

LevelUpOption originOptionForDisplay(
  Dnd5eLocalizations l,
  OriginChoice choice,
  LevelUpOption option,
) {
  final type = option.damageType;
  final cantrip = choice.kind == OriginChoiceKind.cantrip && option.spellLevel == null;
  final name = originItemName(l, choice.kind, option.index, option.name);
  if (type == null && !cantrip && name == option.name) return option;
  return LevelUpOption(
    index: option.index,
    name: name,
    description: [
      if (type != null) l.originChoicesResistance(damageTypeLabel(type)),
      ...option.description,
    ],
    prerequisitesText: option.prerequisitesText,
    eligible: option.eligible,
    reason: option.reason,
    spellLevel: cantrip ? 0 : option.spellLevel,
    spellCategory: option.spellCategory,
    effectsPreview: option.effectsPreview,
    abilityIncrease: option.abilityIncrease,
    damageType: type,
    removeSavingThrows: option.removeSavingThrows,
    skillChoicesDelta: option.skillChoicesDelta,
    itemId: option.itemId,
  );
}

String originItemName(Dnd5eLocalizations l, OriginChoiceKind kind, String index, String name) =>
    switch (kind) {
      OriginChoiceKind.skill => skillLabel(l, index, name),
      OriginChoiceKind.tool => localizedTerm(GlossaryGroup.items, name, index: index, capitalize: true),
      _ => name,
    };
