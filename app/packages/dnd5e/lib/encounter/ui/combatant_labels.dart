import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';

String attitudeLabel(Dnd5eLocalizations l, Attitude attitude) => switch (attitude) {
  Attitude.ally => l.attitudeAlly,
  Attitude.neutral => l.attitudeNeutral,
  Attitude.enemy => l.attitudeEnemy,
};

String attitudePlural(Dnd5eLocalizations l, Attitude attitude) => switch (attitude) {
  Attitude.ally => l.attitudeAllies,
  Attitude.neutral => l.attitudeNeutrals,
  Attitude.enemy => l.attitudeEnemies,
};

String kindLabel(Dnd5eLocalizations l, Combatant c) => c.isCreature
    ? l.combatantKindCreature
    : c.isNpc
    ? l.combatantKindNpc
    : l.combatantKindCharacter;

String downLabel(Dnd5eLocalizations l, Combatant c) =>
    c.isCreature ? l.combatantDownCreature : l.combatantDownCharacter;
