import 'package:opentrpg_core/core/requirements/recharge.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';

import '../../l10n/dnd5e_l10n.dart';
import 'json_support.dart';

enum HpMode {
  fixed('Fixed'),
  roll('Roll');

  const HpMode(this.apiValue);
  final String apiValue;
  String labelOf(Dnd5eLocalizations l) => switch (this) {
    fixed => l.characterModelsHpModeAverage,
    roll => l.characterModelsHpModeManual,
  };
  static HpMode fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, HpMode.fixed);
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
  shortRest(RechargeKind.shortRest),
  longRest(RechargeKind.longRest),
  dawn(RechargeKind.dawn),
  day(RechargeKind.day),
  scene(RechargeKind.scene),
  session(RechargeKind.session),
  turnStart(RechargeKind.turnStart),
  roundStart(RechargeKind.roundStart),
  initiative(RechargeKind.initiative),
  never(RechargeKind.never),
  custom(RechargeKind.custom);

  const Recharge(this.kind);
  final RechargeKind kind;
  String get apiValue => kind.apiValue;
  String labelOf(CoreLocalizations l) => kind.labelOf(l);
  static Recharge fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, Recharge.never);
}
