import 'package:opentrpg_core/core/requirements/requirement.dart';

import '../../i18n/glossary.dart';
import 'json_support.dart';
import 'sheet_enums.dart';

class CharacterClass {
  const CharacterClass({
    required this.classIndex,
    required this.className,
    this.subclassIndex,
    this.subclassName,
    required this.level,
    this.catalogMissing = false,
  });
  factory CharacterClass.fromJson(Map<String, dynamic> json) {
    final classIndex = jsonStr(json['classIndex']);
    return CharacterClass(
      classIndex: classIndex,
      className: jsonStr(json['className'], capitalizedIndex(classIndex)),
      subclassIndex: jsonStrOrNull(json['subclassIndex']),
      subclassName: jsonStrOrNull(json['subclassName']),
      level: jsonInt(json['level']) ?? 1,
      catalogMissing: jsonBool(json['catalogMissing']),
    );
  }
  final String classIndex;
  final String className;
  final String? subclassIndex;
  final String? subclassName;
  final int level;
  final bool catalogMissing;
  String get localizedName => localizedTerm(GlossaryGroup.classes, className, index: classIndex);
  String? get localizedSubclassName => subclassName == null && subclassIndex == null
      ? null
      : localizedTerm(GlossaryGroup.subclasses, subclassName ?? '', index: subclassIndex);
  String get label => '$localizedName $level';
}

String classesLabel(List<CharacterClass> classes) => classes.map((c) => c.label).join(' / ');

class CharacterProficiency {
  const CharacterProficiency({
    required this.type,
    required this.key,
    this.expertise = false,
    this.source = ProficiencySource.manual,
  });
  factory CharacterProficiency.fromJson(Map<String, dynamic> json) => CharacterProficiency(
    type: ProficiencyType.fromApi(json['type']),
    key: jsonStr(json['key']),
    expertise: jsonBool(json['expertise']),
    source: ProficiencySource.fromApi(json['source']),
  );
  final ProficiencyType type;
  final String key;
  final bool expertise;
  final ProficiencySource source;
  Map<String, dynamic> toPatchJson() => {'type': type.apiValue, 'key': key, 'expertise': expertise};
}

class CharacterOverride {
  const CharacterOverride({required this.field, required this.value, this.note});
  factory CharacterOverride.fromJson(Map<String, dynamic> json) => CharacterOverride(
    field: jsonStr(json['field']),
    value: jsonInt(json['value']) ?? 0,
    note: jsonStrOrNull(json['note']),
  );
  final String field;
  final int value;
  final String? note;
  Map<String, dynamic> toPatchJson() => {'field': field, 'value': value, 'note': ?note};
}

class CharacterSpell {
  const CharacterSpell({
    required this.spellIndex,
    required this.classIndex,
    this.isPrepared = false,
    this.alwaysPrepared = false,
    this.name,
    this.level,
    this.catalogMissing = false,
    this.category,
    this.concentration = false,
    this.ritual = false,
    this.atWill = false,
    this.trigger,
    this.requirements = const [],
  });
  factory CharacterSpell.fromJson(Map<String, dynamic> json) => CharacterSpell(
    concentration: jsonBool(json['concentration']),
    ritual: jsonBool(json['ritual']),
    atWill: jsonBool(json['atWill']),
    trigger: triggerFromJson(json['trigger']),
    requirements: requirementsFromJson(json['requirements']),
    spellIndex: jsonStr(json['spellIndex']),
    classIndex: jsonStr(json['classIndex']),
    isPrepared: jsonBool(json['isPrepared']),
    alwaysPrepared: jsonBool(json['alwaysPrepared']),
    name: jsonStrOrNull(json['spellName']),
    level: jsonInt(json['spellLevel']),
    catalogMissing: jsonBool(json['catalogMissing']),
    category: jsonStrOrNull(json['category']),
  );
  final String spellIndex;
  final String classIndex;
  final bool isPrepared;
  final bool alwaysPrepared;
  final String? name;
  final int? level;
  final String? category;
  final bool catalogMissing;
  final bool concentration;
  final bool ritual;
  final bool atWill;
  final String? trigger;
  final List<Requirement> requirements;
  Map<String, dynamic> toPatchJson() => {
    'spellIndex': spellIndex,
    'classIndex': classIndex,
    'isPrepared': isPrepared,
    'alwaysPrepared': alwaysPrepared,
  };
}
