import '../../l10n/dnd5e_l10n.dart';
import 'json_support.dart';

enum HpMode {
  average('Average'),
  manual('Manual');

  const HpMode(this.apiValue);
  final String apiValue;
  String labelOf(Dnd5eLocalizations l) => switch (this) {
    average => l.characterModelsHpModeAverage,
    manual => l.characterModelsHpModeManual,
  };
  static HpMode fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, HpMode.average);
}

enum ProficiencyType {
  skill('Skill'),
  savingThrow('SavingThrow'),
  armor('Armor'),
  weapon('Weapon'),
  tool('Tool'),
  language('Language');

  const ProficiencyType(this.apiValue);
  final String apiValue;
  String labelOf(Dnd5eLocalizations l) => switch (this) {
    skill => l.characterModelsProficiencyTypeSkill,
    savingThrow => l.characterModelsProficiencyTypeSavingThrow,
    armor => l.characterModelsProficiencyTypeArmor,
    weapon => l.characterModelsProficiencyTypeWeapon,
    tool => l.characterModelsProficiencyTypeTool,
    language => l.characterModelsProficiencyTypeLanguage,
  };
  static ProficiencyType fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, ProficiencyType.skill);
}

enum ProficiencySource {
  classSource('Class'),
  race('Race'),
  background('Background'),
  manual('Manual');

  const ProficiencySource(this.apiValue);
  final String apiValue;
  String labelOf(Dnd5eLocalizations l) => switch (this) {
    classSource => l.characterModelsProficiencySourceClass,
    race => l.characterModelsProficiencySourceRace,
    background => l.characterModelsProficiencySourceBackground,
    manual => l.characterModelsProficiencySourceManual,
  };
  static ProficiencySource fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, ProficiencySource.manual);
}

enum Recharge {
  shortRest('ShortRest'),
  longRest('LongRest'),
  dawn('Dawn'),
  manual('Manual'),
  initiative('Initiative');

  const Recharge(this.apiValue);
  final String apiValue;
  String labelOf(Dnd5eLocalizations l) => switch (this) {
    shortRest => l.characterModelsRechargeShortRest,
    longRest => l.characterModelsRechargeLongRest,
    dawn => l.characterModelsRechargeDawn,
    manual => l.characterModelsRechargeManual,
    initiative => l.characterModelsRechargeInitiative,
  };
  static Recharge fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, Recharge.manual);
}
