import '../../l10n/dnd5e_l10n.dart';

const dnd5eContentTypeOrder = [
  'classes',
  'subclasses',
  'features',
  'items',
  'spells',
  'races',
  'subraces',
  'raceExtensions',
  'traits',
  'backgrounds',
  'feats',
  'creatures',
  'conditions',
  'rules',
  'reference',
  'trinkets',
];

String dnd5eContentTypeLabel(Dnd5eLocalizations l, String type, int count) => switch (type) {
  'classes' => l.contentPackCountClasses(count),
  'subclasses' => l.contentPackCountSubclasses(count),
  'features' => l.contentPackCountFeatures(count),
  'spells' => l.contentPackCountSpells(count),
  'races' => l.contentPackCountRaces(count),
  'subraces' => l.contentPackCountSubraces(count),
  'raceExtensions' => l.contentPackCountRaceExtensions(count),
  'traits' => l.contentPackCountTraits(count),
  'backgrounds' => l.contentPackCountBackgrounds(count),
  'feats' => l.contentPackCountFeats(count),
  'conditions' => l.contentPackCountConditions(count),
  'trinkets' => l.contentPackCountTrinkets(count),
  _ => '',
};
