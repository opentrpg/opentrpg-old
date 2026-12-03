import '../../../l10n/dnd5e_l10n.dart';

const alignmentNames = <String>[
  'Lawful Good',
  'Neutral Good',
  'Chaotic Good',
  'Lawful Neutral',
  'Neutral',
  'Chaotic Neutral',
  'Lawful Evil',
  'Neutral Evil',
  'Chaotic Evil',
];

String alignmentLabel(Dnd5eLocalizations l, String alignment) => switch (alignment) {
  'Lawful Good' => l.characterFormatAlignmentLawfulGood,
  'Neutral Good' => l.characterFormatAlignmentNeutralGood,
  'Chaotic Good' => l.characterFormatAlignmentChaoticGood,
  'Lawful Neutral' => l.characterFormatAlignmentLawfulNeutral,
  'Neutral' => l.characterFormatAlignmentNeutral,
  'Chaotic Neutral' => l.characterFormatAlignmentChaoticNeutral,
  'Lawful Evil' => l.characterFormatAlignmentLawfulEvil,
  'Neutral Evil' => l.characterFormatAlignmentNeutralEvil,
  'Chaotic Evil' => l.characterFormatAlignmentChaoticEvil,
  _ => alignment,
};

String idealAlignmentLabel(Dnd5eLocalizations l, String alignment) => switch (alignment) {
  'Lawful' => l.characterFormatIdealLawful,
  'Chaotic' => l.characterFormatIdealChaotic,
  'Good' => l.characterFormatIdealGood,
  'Evil' => l.characterFormatIdealEvil,
  'Neutral' => l.characterFormatAlignmentNeutral,
  'Any' => l.characterFormatIdealAny,
  _ => alignmentLabel(l, alignment),
};

const personalityTextMaxLength = 1000;

const backgroundDetailMaxLength = 200;
