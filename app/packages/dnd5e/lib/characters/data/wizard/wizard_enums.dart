import '../../../l10n/dnd5e_l10n.dart';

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
