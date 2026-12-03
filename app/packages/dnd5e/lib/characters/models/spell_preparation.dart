import '../../l10n/dnd5e_l10n.dart';
import 'character_choices.dart';
import 'json_support.dart';
import 'level_up_choice.dart';

enum SpellPreparationReason {
  creation('Creation'),
  longRest('LongRest'),
  levelUp('LevelUp');

  const SpellPreparationReason(this.apiValue);
  final String apiValue;
  String labelOf(Dnd5eLocalizations l) => switch (this) {
    creation => l.characterModelsPreparationCreation,
    longRest => l.characterModelsPreparationLongRest,
    levelUp => l.characterModelsPreparationLevelUp,
  };
  static SpellPreparationReason? fromApi(Object? value) {
    for (final r in values) {
      if (r.apiValue == value) return r;
    }
    return null;
  }
}

class PreparationSpell {
  const PreparationSpell({
    required this.index,
    required this.name,
    required this.level,
    this.school,
    this.category,
    this.concentration = false,
    this.ritual = false,
    this.castingTime,
    this.source,
  });
  factory PreparationSpell.fromJson(Map<String, dynamic> json) => PreparationSpell(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    level: jsonInt(json['level']) ?? 1,
    school: jsonStrOrNull(json['school']),
    category: jsonStrOrNull(json['category']),
    concentration: jsonBool(json['concentration']),
    ritual: jsonBool(json['ritual']),
    castingTime: jsonStrOrNull(json['castingTime']),
    source: jsonStrOrNull(json['source']),
  );
  final String index;
  final String name;
  final int level;
  final String? school;
  final String? category;
  final bool concentration;
  final bool ritual;
  final String? castingTime;
  final String? source;
}

class PreparationClass {
  const PreparationClass({
    required this.classIndex,
    required this.className,
    required this.max,
    this.maxSpellLevel = 0,
    this.alwaysPrepared = const [],
    this.prepared = const [],
    this.candidates = const [],
  });
  factory PreparationClass.fromJson(Map<String, dynamic> json) => PreparationClass(
    classIndex: jsonStr(json['classIndex']),
    className: jsonStr(json['className'], jsonStr(json['classIndex'])),
    max: jsonInt(json['max']) ?? 0,
    maxSpellLevel: jsonInt(json['maxSpellLevel']) ?? 0,
    alwaysPrepared: jsonObjects(json['alwaysPrepared'], PreparationSpell.fromJson),
    prepared: jsonStrings(json['prepared']),
    candidates: jsonObjects(json['candidates'], PreparationSpell.fromJson),
  );
  final String classIndex;
  final String className;
  final int max;
  final int maxSpellLevel;
  final List<PreparationSpell> alwaysPrepared;
  final List<String> prepared;
  final List<PreparationSpell> candidates;
}

class SpellPreparation {
  const SpellPreparation({
    required this.pending,
    this.reason,
    this.canKeep = false,
    this.keepProblem,
    this.classes = const [],
  });
  factory SpellPreparation.fromJson(Map<String, dynamic> json) => SpellPreparation(
    pending: jsonBool(json['pending']),
    reason: SpellPreparationReason.fromApi(json['reason']),
    canKeep: jsonBool(json['canKeep']),
    keepProblem: jsonStrOrNull(json['keepProblem']),
    classes: jsonObjects(json['classes'], PreparationClass.fromJson),
  );
  final bool pending;
  final SpellPreparationReason? reason;
  final bool canKeep;
  final String? keepProblem;
  final List<PreparationClass> classes;
}

class InvalidChoice {
  const InvalidChoice({
    required this.replaceKey,
    this.classIndex,
    this.key = '',
    this.level = 1,
    this.kind = '',
    this.setId = '',
    required this.item,
    this.reason = '',
    this.code = '',
  });
  factory InvalidChoice.fromJson(Map<String, dynamic> json) => InvalidChoice(
    replaceKey: jsonStr(json['replaceKey']),
    classIndex: jsonStrOrNull(json['classIndex']),
    key: jsonStr(json['key']),
    level: jsonInt(json['level']) ?? 1,
    kind: jsonStr(json['kind']),
    setId: jsonStr(json['setId']),
    item: ChoiceItem.fromJson(jsonMap(json['item']) ?? const {}),
    reason: jsonStr(json['reason']),
    code: jsonStr(json['code']),
  );
  static const packDisabledCode = 'pack-disabled';
  static const contentRemovedCode = 'content-removed';
  static const contentChangedCode = 'content-changed';
  static const linkedChoiceChangedCode = 'linked-choice-changed';
  static const contentKind = 'content';
  final String replaceKey;
  final String? classIndex;
  final String key;
  final int level;
  final String kind;
  final String setId;
  final ChoiceItem item;
  final String reason;
  final String code;
  bool get packDisabled => code == packDisabledCode;
  bool get isContentNotice => kind == contentKind;
  bool get contentRemoved => code == contentRemovedCode;
  bool get linkedChanged => code == linkedChoiceChangedCode;
  bool get contentUpdated => code == contentRemovedCode || code == contentChangedCode;
  String displayReasonOf(Dnd5eLocalizations l) => reason.isNotEmpty
      ? reason
      : switch (code) {
          packDisabledCode => l.characterModelsInvalidPackDisabled,
          contentRemovedCode => l.characterModelsInvalidContentRemoved,
          contentChangedCode => l.characterModelsInvalidContentChanged,
          linkedChoiceChangedCode => l.characterModelsInvalidLinkedChanged,
          _ => l.characterModelsInvalidRequirements,
        };
}

class InvalidChoices {
  const InvalidChoices({this.characterId = '', this.invalid = const [], this.choices = const []});
  factory InvalidChoices.fromJson(Map<String, dynamic> json) => InvalidChoices(
    characterId: jsonStr(json['characterId']),
    invalid: jsonObjects(json['invalid'], InvalidChoice.fromJson),
    choices: jsonObjects(json['choices'], LevelUpChoice.fromJson),
  );
  final String characterId;
  final List<InvalidChoice> invalid;
  final List<LevelUpChoice> choices;
}
