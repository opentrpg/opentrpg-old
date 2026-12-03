import '../../../l10n/dnd5e_l10n.dart';
import 'companion_character.dart';
import 'companion_json.dart';

String companionSizeLabel(Dnd5eLocalizations l, String size) => switch (size) {
  'Tiny' => l.companionModelsSizeTiny,
  'Small' => l.companionModelsSizeSmall,
  'Medium' => l.companionModelsSizeMedium,
  'Large' => l.companionModelsSizeLarge,
  'Huge' => l.companionModelsSizeHuge,
  'Gargantuan' => l.companionModelsSizeGargantuan,
  _ => size,
};

class CompanionFeature {
  const CompanionFeature({
    required this.featureIndex,
    required this.featureName,
    this.classIndex = '',
    this.classLevel = 0,
    this.maxChallengeRating = 0,
    this.maxChallengeRatingText = '0',
    this.sizes = const [],
    this.hitPoints = 'beast',
    this.proficiencyBonusFromCharacter = false,
    this.attackBonusFromCharacter = false,
    this.creatures = const [],
    this.maxCount = 1,
    this.challengeBudget,
    this.challengeBudgetText,
    this.features = const [],
  });
  factory CompanionFeature.fromJson(Map<String, dynamic> json) => CompanionFeature(
    creatures: companionObjects(json['creatures'], CompanionCreature.fromJson),
    maxCount: companionInt(json['maxCount']) ?? 1,
    challengeBudget: json['challengeBudget'] == null
        ? null
        : companionDouble(json['challengeBudget']),
    challengeBudgetText: companionStrOrNull(json['challengeBudgetText']),
    features: companionObjects(json['features'], CompanionFeatureText.fromJson),
    featureIndex: companionStr(json['featureIndex']),
    featureName: companionStr(json['featureName']),
    classIndex: companionStr(json['classIndex']),
    classLevel: companionInt(json['classLevel']) ?? 0,
    maxChallengeRating: companionDouble(json['maxChallengeRating']),
    maxChallengeRatingText: companionStr(json['maxChallengeRatingText'], '0'),
    sizes: [
      if (json['sizes'] is List)
        for (final s in json['sizes'] as List)
          if (s is String) s,
    ],
    hitPoints: companionStr(json['hitPoints'], 'beast'),
    proficiencyBonusFromCharacter: json['proficiencyBonusFromCharacter'] == true,
    attackBonusFromCharacter: json['attackBonusFromCharacter'] == true,
  );
  final String featureIndex;
  final String featureName;
  final String classIndex;
  final int classLevel;
  final double maxChallengeRating;
  final String maxChallengeRatingText;
  final List<String> sizes;
  final String hitPoints;
  final bool proficiencyBonusFromCharacter;
  final bool attackBonusFromCharacter;
  final List<CompanionCreature> creatures;
  final int maxCount;
  final double? challengeBudget;
  final String? challengeBudgetText;
  final List<CompanionFeatureText> features;
  double? budgetLeft(Iterable<CharacterCompanion> companions) {
    final budget = challengeBudget;
    if (budget == null) return null;
    var used = 0.0;
    for (final c in companions) {
      used += creatures.where((k) => k.index == c.beastIndex).firstOrNull?.challengeRating ?? 0;
    }
    return budget - used;
  }

  bool allows(double challengeRating, String size) =>
      challengeRating <= maxChallengeRating &&
      (sizes.isEmpty || sizes.any((s) => s.toLowerCase() == size.toLowerCase()));
  String filterTextOf(Dnd5eLocalizations l) => [
    l.companionModelsFilterRating(maxChallengeRatingText),
    if (sizes.isNotEmpty)
      l.companionModelsFilterSize(
        sizes.map((s) => companionSizeLabel(l, s).toLowerCase()).join(l.companionModelsFilterOr),
      ),
  ].join(', ');
}

class CompanionCreature {
  const CompanionCreature({
    required this.index,
    required this.name,
    this.type = '',
    this.size = '',
    this.challengeRating = 0,
    this.challengeRatingText = '0',
  });
  factory CompanionCreature.fromJson(Map<String, dynamic> json) => CompanionCreature(
    index: companionStr(json['index']),
    name: companionStr(json['name'], companionStr(json['index'])),
    type: companionStr(json['type']),
    size: companionStr(json['size']),
    challengeRating: companionDouble(json['challengeRating']),
    challengeRatingText: companionStr(json['challengeRatingText'], '0'),
  );
  final String index;
  final String name;
  final String type;
  final String size;
  final double challengeRating;
  final String challengeRatingText;
}

class CompanionFeatureText {
  const CompanionFeatureText({required this.level, required this.text});
  factory CompanionFeatureText.fromJson(Map<String, dynamic> json) => CompanionFeatureText(
    level: companionInt(json['level']) ?? 0,
    text: companionStr(json['text']),
  );
  final int level;
  final String text;
}
