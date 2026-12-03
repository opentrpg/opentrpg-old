import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/character_format.dart';

enum AbilityMethod {
  pointBuy,
  standardArray,
  rolled,
  manual;

  String labelOf(Dnd5eLocalizations l) => switch (this) {
    pointBuy => l.wizardControllerMethodPointBuy,
    standardArray => l.wizardControllerMethodArray,
    rolled => l.wizardControllerMethodRolled,
    manual => l.wizardControllerMethodManual,
  };

  String shortLabelOf(Dnd5eLocalizations l) => switch (this) {
    pointBuy => l.wizardControllerMethodPointBuyShort,
    standardArray => l.wizardControllerMethodArrayShort,
    rolled => l.wizardControllerMethodRolledShort,
    manual => l.wizardControllerMethodManual,
  };

  String helpOf(Dnd5eLocalizations l) => switch (this) {
    pointBuy => l.wizardControllerHelpPointBuy(pointBuyBudget),
    standardArray => l.wizardControllerHelpArray,
    rolled => l.wizardControllerHelpRolled,
    manual => l.wizardControllerHelpManual,
  };
}

const standardArray = <int>[15, 14, 13, 12, 10, 8];

const rollMin = 3;
const rollMax = 18;

int? parseRollScore(String text) {
  final value = int.tryParse(text.trim());
  return value != null && value >= rollMin && value <= rollMax ? value : null;
}

enum WizardStep {
  name,
  race,
  classChoice,
  abilities,
  background,
  personality,
  origin,
  starterFeat,
  equipment,
  spells,
  review,
}

enum PersonalityKind {
  traits(2),
  ideal(1),
  bond(1),
  flaw(1);

  const PersonalityKind(this.slots);

  final int slots;

  String labelOf(Dnd5eLocalizations l) => switch (this) {
    traits => l.wizardControllerKindTraits,
    ideal => l.wizardControllerKindIdeal,
    bond => l.wizardControllerKindBond,
    flaw => l.wizardControllerKindFlaw,
  };
}

enum EquipmentMode { kit, gold }

enum EquipmentOrigin {
  characterClass,
  background;

  String labelOf(Dnd5eLocalizations l) => switch (this) {
    characterClass => l.wizardControllerOriginClass,
    background => l.wizardControllerOriginBackground,
  };
}
