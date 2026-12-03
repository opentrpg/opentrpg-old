import 'companion_json.dart';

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

class CompanionFilter {
  const CompanionFilter({
    this.types = const ['beast'],
    this.maxChallengeRating = 30,
    this.maxChallengeRatingText = '30',
    this.sizes = const [],
  });
  factory CompanionFilter.fromJson(Map<String, dynamic> json) => CompanionFilter(
    types: companionStrings(json['types']),
    maxChallengeRating: companionDouble(json['maxChallengeRating']),
    maxChallengeRatingText: companionStr(json['maxChallengeRatingText'], '0'),
    sizes: companionStrings(json['sizes']),
  );
  final List<String> types;
  final double maxChallengeRating;
  final String maxChallengeRatingText;
  final List<String> sizes;
}

class CompanionAbilityChoice {
  const CompanionAbilityChoice({required this.key, required this.from});
  factory CompanionAbilityChoice.fromJson(Map<String, dynamic> json) =>
      CompanionAbilityChoice(key: companionStr(json['key']), from: companionStrings(json['from']));
  final String key;
  final List<String> from;
}

class CompanionArchetype {
  const CompanionArchetype({
    required this.key,
    required this.name,
    this.features = const [],
    this.originalName,
  });
  factory CompanionArchetype.fromJson(Map<String, dynamic> json) => CompanionArchetype(
    key: companionStr(json['key']),
    name: companionStr(json['name'], companionStr(json['key'])),
    features: companionObjects(json['features'], CompanionFeatureText.fromJson),
    originalName: companionStrOrNull(json['originalName']),
  );
  final String key;
  final String name;
  final List<CompanionFeatureText> features;
  final String? originalName;
}

class CompanionGroup {
  const CompanionGroup({
    this.maxCount = 1,
    this.maxCountText,
    this.challengeBudget,
    this.challengeBudgetText,
  });
  factory CompanionGroup.fromJson(Map<String, dynamic> json) => CompanionGroup(
    maxCount: companionInt(json['maxCount']) ?? 1,
    maxCountText: companionStrOrNull(json['maxCountText']),
    challengeBudget: json['challengeBudget'] == null
        ? null
        : companionDouble(json['challengeBudget']),
    challengeBudgetText: companionStrOrNull(json['challengeBudgetText']),
  );
  final int maxCount;
  final String? maxCountText;
  final double? challengeBudget;
  final String? challengeBudgetText;
}
