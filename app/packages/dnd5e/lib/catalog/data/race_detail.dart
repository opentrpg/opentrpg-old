import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';

import 'core_models.dart';
import 'json_readers.dart';
import 'race_models.dart';

class OriginChoiceSpec {
  const OriginChoiceSpec({this.kinds = const {}, this.languages});

  factory OriginChoiceSpec.fromJson(Object? json) {
    final map = jsonMap(json);
    if (map == null) return const OriginChoiceSpec();
    return OriginChoiceSpec(
      kinds: {
        for (final key in const [
          'abilityBonuses',
          'skills',
          'languages',
          'tools',
          'cantrip',
          'feats',
        ])
          if (map[key] != null) key,
        if ((map['traitOptions'] as List? ?? const []).isNotEmpty) 'traitOptions',
      },
      languages: jsonMap(map['languages']).let(LanguagePick.fromJson),
    );
  }

  final Set<String> kinds;

  final LanguagePick? languages;

  bool get isEmpty => kinds.isEmpty;

  bool get asksBesidesLanguages => kinds.any((k) => k != 'languages');
}

class LanguagePick {
  const LanguagePick({required this.choose, this.from = const []});

  factory LanguagePick.fromJson(Map<String, dynamic> json) => LanguagePick(
    choose: jsonInt(json['choose']) ?? 0,
    from: json['from'] is List
        ? [
            for (final e in json['from'] as List)
              if (e is Map) jsonStr(e['index'] ?? e['name']) else if (e != null) jsonStr(e),
          ]
        : const [],
  );

  final int choose;

  final List<String> from;
}

class RaceDetail extends RaceSummary {
  const RaceDetail({
    required super.index,
    required super.name,
    super.speed,
    super.size,
    super.abilityBonuses,
    super.subraceIndexes,
    super.source,
    super.localizedName,
    this.traits = const [],
    this.languages = const [],
    this.age,
    this.alignment,
    this.sizeDescription,
    this.subraces = const [],
    this.choices = const OriginChoiceSpec(),
    this.resistances = const [],
    this.heightWeight,
    this.provenance,
  });

  factory RaceDetail.fromJson(Map<String, dynamic> json) {
    final summary = RaceSummary.fromJson(json);
    return RaceDetail(
      provenance: CatalogProvenance.fromJson(json['provenance']),
      index: summary.index,
      name: summary.name,
      localizedName: summary.localizedName,
      speed: summary.speed,
      size: summary.size,
      abilityBonuses: jsonObjects(json['abilityBonuses'], AbilityBonus.fromJson),
      source: summary.source,
      traits: jsonObjects(json['traits'], Trait.fromJson),
      languages: jsonNameList(json['languages']),
      age: jsonStrOrNull(json['age']),
      alignment: jsonStrOrNull(json['alignment']),
      sizeDescription: jsonStrOrNull(json['sizeDescription']),
      subraces: jsonObjects(json['subraces'], Subrace.fromJson),
      choices: OriginChoiceSpec.fromJson(json['choices']),
      resistances: jsonStrList(json['resistances']),
      heightWeight: HeightWeightTable.fromJson(json['heightWeight']),
    );
  }

  final List<Trait> traits;
  final List<String> languages;
  final String? age;
  final String? alignment;
  final String? sizeDescription;
  final List<Subrace> subraces;

  final OriginChoiceSpec choices;

  final List<String> resistances;

  final HeightWeightTable? heightWeight;

  HeightWeightTable? heightWeightFor(String? subraceIndex) {
    for (final subrace in subraces) {
      if (subrace.index == subraceIndex && subrace.heightWeight != null) {
        return subrace.heightWeight;
      }
    }
    return heightWeight;
  }

  final CatalogProvenance? provenance;
}
