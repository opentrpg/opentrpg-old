import 'package:opentrpg_core/core/theme/icons.dart';

const conditionIcons = <String, AppIcons>{
  'blinded': AppIcons.conditionBlinded,
  'charmed': AppIcons.conditionCharmed,
  'deafened': AppIcons.conditionDeafened,
  'frightened': AppIcons.conditionFrightened,
  'grappled': AppIcons.conditionGrappled,
  'incapacitated': AppIcons.conditionIncapacitated,
  'invisible': AppIcons.conditionInvisible,
  'paralyzed': AppIcons.conditionParalyzed,
  'petrified': AppIcons.conditionPetrified,
  'poisoned': AppIcons.conditionPoisoned,
  'prone': AppIcons.conditionProne,
  'restrained': AppIcons.conditionRestrained,
  'stunned': AppIcons.conditionStunned,
  'unconscious': AppIcons.conditionUnconscious,
  'exhaustion': AppIcons.conditionExhaustion,
  'concentration': AppIcons.anchor,
};

const damageTypeIcons = <String, AppIcons>{
  'acid': AppIcons.damageAcid,
  'bludgeoning': AppIcons.damageBludgeoning,
  'cold': AppIcons.damageCold,
  'fire': AppIcons.damageFire,
  'force': AppIcons.damageForce,
  'lightning': AppIcons.damageLightning,
  'necrotic': AppIcons.damageNecrotic,
  'piercing': AppIcons.damagePiercing,
  'poison': AppIcons.damagePoison,
  'psychic': AppIcons.damagePsychic,
  'radiant': AppIcons.damageRadiant,
  'slashing': AppIcons.damageSlashing,
  'thunder': AppIcons.damageThunder,
};

const abilityIcons = <String, AppIcons>{
  'str': AppIcons.abilityStrength,
  'dex': AppIcons.abilityDexterity,
  'con': AppIcons.abilityConstitution,
  'int': AppIcons.abilityIntelligence,
  'wis': AppIcons.abilityWisdom,
  'cha': AppIcons.abilityCharisma,
};

const schoolIcons = <String, AppIcons>{
  'abjuration': AppIcons.schoolAbjuration,
  'conjuration': AppIcons.schoolConjuration,
  'divination': AppIcons.schoolDivination,
  'enchantment': AppIcons.schoolEnchantment,
  'evocation': AppIcons.schoolEvocation,
  'illusion': AppIcons.schoolIllusion,
  'necromancy': AppIcons.schoolNecromancy,
  'transmutation': AppIcons.schoolTransmutation,
};

String _key(String? value) => (value ?? '').trim().toLowerCase();

AppIcons? conditionIcon(String? index) => conditionIcons[_key(index)];

AppIcons? damageTypeIcon(String? type) =>
    damageTypeIcons[_key(type).split(RegExp(r'\s*\+\s*')).first];

AppIcons? abilityIcon(String? key) {
  final k = _key(key);
  return abilityIcons[k.length > 3 ? k.substring(0, 3) : k];
}

AppIcons? schoolIcon(String? school) => schoolIcons[_key(school)];
