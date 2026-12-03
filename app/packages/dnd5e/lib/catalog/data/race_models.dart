import '../../i18n/glossary.dart';

import 'core_models.dart';
import 'json_readers.dart';
import 'race_detail.dart';

class RaceSummary {
  const RaceSummary({
    required this.index,
    required this.name,
    this.speed,
    this.size,
    this.abilityBonuses = const [],
    this.subraceIndexes = const [],
    this.source,
    this.localizedName,
  });

  factory RaceSummary.fromJson(Map<String, dynamic> json) => RaceSummary(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    localizedName: localizedNameOf(json),
    speed: jsonInt(json['speed']),
    size: jsonStrOrNull(json['size']),
    abilityBonuses: jsonObjects(json['abilityBonuses'], AbilityBonus.fromJson),
    subraceIndexes: jsonNameList(json['subraceIndexes']),
    source: jsonStrOrNull(json['source']),
  );

  final String index;
  final String name;

  final String? localizedName;

  String get displayName => localizedTerm(
    GlossaryGroup.races,
    name,
    index: index,
    localized: localizedName,
    capitalize: true,
  );

  final String? source;
  final int? speed;
  final String? size;
  final List<AbilityBonus> abilityBonuses;
  final List<String> subraceIndexes;
}

class Trait {
  const Trait({required this.index, required this.name, this.description = const []});

  factory Trait.fromJson(Map<String, dynamic> json) => Trait(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    description: jsonStrList(json['description']),
  );

  final String index;
  final String name;
  final List<String> description;
}

class HeightWeightTable {
  const HeightWeightTable({
    required this.baseHeightInches,
    required this.heightModifier,
    required this.baseWeightPounds,
    required this.weightModifier,
  });

  static HeightWeightTable? fromJson(Object? json) {
    final map = jsonMap(json);
    if (map == null) return null;
    final baseHeight = jsonInt(map['baseHeightInches']);
    final baseWeight = jsonInt(map['baseWeightPounds']);
    final heightModifier = jsonStrOrNull(map['heightModifier']);
    final weightModifier = jsonStrOrNull(map['weightModifier']);
    if (baseHeight == null ||
        baseWeight == null ||
        heightModifier == null ||
        weightModifier == null) {
      return null;
    }
    return HeightWeightTable(
      baseHeightInches: baseHeight,
      heightModifier: heightModifier,
      baseWeightPounds: baseWeight,
      weightModifier: weightModifier,
    );
  }

  final int baseHeightInches;
  final String heightModifier;
  final int baseWeightPounds;
  final String weightModifier;
}

class Subrace {
  const Subrace({
    required this.index,
    required this.name,
    this.description = const [],
    this.abilityBonuses = const [],
    this.traits = const [],
    this.choices = const OriginChoiceSpec(),
    this.resistances = const [],
    this.languages = const [],
    this.heightWeight,
    this.localizedName,
  });

  factory Subrace.fromJson(Map<String, dynamic> json) => Subrace(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    localizedName: localizedNameOf(json),
    description: jsonStrList(json['description']),
    abilityBonuses: jsonObjects(json['abilityBonuses'], AbilityBonus.fromJson),
    traits: jsonObjects(json['traits'], Trait.fromJson),
    choices: OriginChoiceSpec.fromJson(json['choices']),
    resistances: jsonStrList(json['resistances']),
    languages: jsonNameList(json['languages']),
    heightWeight: HeightWeightTable.fromJson(json['heightWeight']),
  );

  final String index;
  final String name;

  final String? localizedName;

  String get displayName => localizedTerm(
    GlossaryGroup.subraces,
    name,
    index: index,
    localized: localizedName,
    capitalize: true,
  );

  final List<String> description;
  final List<AbilityBonus> abilityBonuses;
  final List<Trait> traits;

  final List<String> languages;

  final OriginChoiceSpec choices;

  final List<String> resistances;

  final HeightWeightTable? heightWeight;
}
