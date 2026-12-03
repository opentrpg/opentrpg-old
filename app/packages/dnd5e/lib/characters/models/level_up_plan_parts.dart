import 'json_support.dart';

enum LevelChoiceKind {
  subclass('Subclass'),
  optionSet('OptionSet'),
  asiOrFeat('AsiOrFeat'),
  expertise('Expertise'),
  skill('Skill'),
  language('Language'),
  tool('Tool'),
  cantripsKnown('CantripsKnown'),
  spellsKnown('SpellsKnown'),
  spellbookSpells('SpellbookSpells'),
  savingThrow('SavingThrow'),
  weapon('Weapon'),
  resistance('Resistance'),
  custom('Custom');

  const LevelChoiceKind(this.apiValue);
  final String apiValue;
  bool get isSpells => this == cantripsKnown || this == spellsKnown || this == spellbookSpells;
  static LevelChoiceKind fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, LevelChoiceKind.custom);
}

class LevelUpClassOption {
  const LevelUpClassOption({
    required this.classIndex,
    required this.name,
    this.allowed = true,
    this.reason,
    this.hitDie = 8,
    this.isNew = false,
    this.currentLevel = 0,
    this.subclassIndex,
    this.auxiliary = false,
    this.prerequisitesText,
  });
  factory LevelUpClassOption.fromJson(Map<String, dynamic> json) {
    final classIndex = jsonStr(json['classIndex']);
    return LevelUpClassOption(
      classIndex: classIndex,
      name: jsonStr(json['name'], capitalizedIndex(classIndex)),
      allowed: jsonBool(json['allowed'], true),
      reason: jsonStrOrNull(json['reason']),
      hitDie: jsonInt(json['hitDie']) ?? 8,
      isNew: jsonBool(json['isNew']),
      currentLevel: jsonInt(json['currentLevel']) ?? 0,
      subclassIndex: jsonStrOrNull(json['subclassIndex']),
      auxiliary: jsonBool(json['auxiliary']),
      prerequisitesText: jsonStrOrNull(json['prerequisitesText']),
    );
  }
  final String classIndex;
  final String name;
  final bool auxiliary;
  final String? prerequisitesText;
  final bool allowed;
  final String? reason;
  final int hitDie;
  final bool isNew;
  final int currentLevel;
  final String? subclassIndex;
}

class LevelUpFeature {
  const LevelUpFeature({
    required this.classIndex,
    this.subclassIndex,
    required this.level,
    required this.index,
    required this.name,
    this.description = const [],
    this.originalName,
  });
  factory LevelUpFeature.fromJson(Map<String, dynamic> json) {
    final feature = jsonMap(json['feature']) ?? const {};
    final index = jsonStr(feature['index']);
    return LevelUpFeature(
      classIndex: jsonStr(json['classIndex']),
      subclassIndex: jsonStrOrNull(json['subclassIndex']),
      level: jsonInt(json['level']) ?? 1,
      index: index,
      name: jsonStr(feature['name'], index),
      description: jsonStrings(feature['description']),
      originalName: jsonStrOrNull(feature['originalName']),
    );
  }
  final String? originalName;
  final String classIndex;
  final String? subclassIndex;
  final int level;
  final String index;
  final String name;
  final List<String> description;
}

class EffectPreview {
  const EffectPreview({
    this.source = 'feature',
    required this.label,
    this.value = 0,
    this.field,
    this.before,
    this.after,
    this.condition,
  });
  factory EffectPreview.fromJson(Map<String, dynamic> json) => EffectPreview(
    source: jsonStr(json['source'], 'feature'),
    label: jsonStr(json['label']),
    value: jsonInt(json['value']) ?? 0,
    field: jsonStrOrNull(json['field']),
    before: jsonInt(json['before']),
    after: jsonInt(json['after']),
    condition: jsonStrOrNull(json['condition']),
  );
  final String source;
  final String label;
  final int value;
  final String? field;
  final int? before;
  final int? after;
  final String? condition;
  String get text {
    final sign = value >= 0 ? '+$value' : '$value';
    final base = before != null && after != null ? '$label $before → $after' : '$label $sign';
    return condition == null ? base : '$base ($condition)';
  }
}
