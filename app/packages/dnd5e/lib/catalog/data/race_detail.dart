import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';

import 'core_models.dart';
import 'json_readers.dart';
import 'race_models.dart';

class OriginChoiceSpec {
  const OriginChoiceSpec({
    this.kinds = const {},
    this.skills = const [],
    this.languages = const [],
    this.tools = const [],
  });

  factory OriginChoiceSpec.fromJson(Object? json) {
    final map = jsonMap(json);
    if (map == null) return const OriginChoiceSpec();
    final skills = jsonObjects(map['skills'], GrantGroupSpec.fromJson);
    final languages = jsonObjects(map['languages'], GrantGroupSpec.fromJson);
    final tools = jsonObjects(map['tools'], GrantGroupSpec.fromJson);
    bool asks(List<GrantGroupSpec> groups) => groups.any((g) => g.choose > 0);
    return OriginChoiceSpec(
      kinds: {
        if (map['abilityBonuses'] != null) 'abilityBonuses',
        if (asks(skills)) 'skills',
        if (asks(languages)) 'languages',
        if (asks(tools)) 'tools',
        if (map['cantrip'] != null) 'cantrip',
        if (map['feats'] != null) 'feats',
        if ((map['traitOptions'] as List? ?? const []).isNotEmpty) 'traitOptions',
      },
      skills: skills,
      languages: languages,
      tools: tools,
    );
  }

  final Set<String> kinds;

  final List<GrantGroupSpec> skills;

  final List<GrantGroupSpec> languages;

  final List<GrantGroupSpec> tools;

  bool get isEmpty => kinds.isEmpty;

  bool get asksBesidesLanguages => kinds.any((k) => k != 'languages');

  int get languagesToChoose => languages.fold(0, (n, g) => n + g.choose);

  List<String> get fixedSkills => _fixedOf(skills);

  List<String> get fixedTools => _fixedOf(tools);

  List<String> get fixedLanguages => _fixedOf(languages);

  static List<String> _fixedOf(List<GrantGroupSpec> groups) => [
    for (final g in groups) ...g.fixed.map((f) => f.index),
  ];
}

class GrantGroupSpec {
  const GrantGroupSpec({
    required this.key,
    this.label,
    this.fixed = const [],
    this.choose = 0,
    this.from = const [],
  });

  factory GrantGroupSpec.fromJson(Map<String, dynamic> json) => GrantGroupSpec(
    key: jsonStr(json['key']),
    label: jsonStrOrNull(json['label']),
    fixed: jsonObjects(json['fixed'], OriginOptionRef.fromJson),
    choose: jsonInt(json['choose']) ?? 0,
    from: [for (final o in jsonObjects(json['from'], OriginOptionRef.fromJson)) o.index],
  );

  final String key;
  final String? label;
  final List<OriginOptionRef> fixed;
  final int choose;
  final List<String> from;
}

class OriginOptionRef {
  const OriginOptionRef({required this.index, required this.name});

  factory OriginOptionRef.fromJson(Map<String, dynamic> json) => OriginOptionRef(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
  );

  final String index;
  final String name;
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
    super.language,
    super.original,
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
    this.grantedProficiencies = const [],
  });

  factory RaceDetail.fromJson(Map<String, dynamic> json) {
    final summary = RaceSummary.fromJson(json);
    return RaceDetail(
      provenance: CatalogProvenance.fromJson(json['provenance']),
      index: summary.index,
      name: summary.name,
      language: summary.language,
      original: summary.original,
      speed: summary.speed,
      size: summary.size,
      abilityBonuses: jsonObjects(json['abilityBonuses'], AbilityBonus.fromJson),
      source: summary.source,
      traits: jsonObjects(json['traits'], Trait.fromJson),
      languages: jsonStrList(json['languages']),
      age: jsonStrOrNull(json['age']),
      alignment: jsonStrOrNull(json['alignment']),
      sizeDescription: jsonStrOrNull(json['sizeDescription']),
      subraces: jsonObjects(json['subraces'], Subrace.fromJson),
      choices: OriginChoiceSpec.fromJson(json['choices']),
      resistances: jsonStrList(json['resistances']),
      heightWeight: HeightWeightTable.fromJson(json['heightWeight']),
      grantedProficiencies: jsonGrantedProficiencies(json['grants']),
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

  final List<String> grantedProficiencies;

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
