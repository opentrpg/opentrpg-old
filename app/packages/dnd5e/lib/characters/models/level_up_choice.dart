import '../../i18n/glossary.dart';
import 'character_choices.dart';
import 'choice_link.dart';
import 'choice_replace.dart';
import 'json_support.dart';
import 'level_up_option.dart';
import 'level_up_plan_parts.dart';

export 'choice_link.dart';
export 'choice_replace.dart';

class LevelUpChoice {
  const LevelUpChoice({
    required this.key,
    required this.name,
    required this.kind,
    this.choose = 0,
    this.required = 0,
    this.replace,
    this.cumulative = false,
    this.note = '',
    this.subclassIndex,
    this.setId,
    this.freeText = false,
    this.options = const [],
    this.known = const [],
    this.warning,
    this.alsoFrom = const [],
    this.requires,
    this.fixed = const [],
    this.label,
    this.linkedTo,
  });
  factory LevelUpChoice.fromJson(Map<String, dynamic> json) => LevelUpChoice(
    key: jsonStr(json['key']),
    name: jsonStr(json['name'], jsonStr(json['key'])),
    kind: LevelChoiceKind.fromApi(json['kind']),
    choose: jsonInt(json['choose']) ?? 0,
    required: jsonInt(json['required']) ?? jsonInt(json['choose']) ?? 0,
    replace: switch (jsonMap(json['replace'])) {
      final r? => ChoiceReplace.fromJson(r),
      null => null,
    },
    cumulative: jsonBool(json['cumulative']),
    note: jsonStr(json['note']),
    subclassIndex: jsonStrOrNull(json['subclassIndex']),
    setId: jsonStrOrNull(json['setId']),
    freeText: jsonBool(json['freeText']),
    options: jsonObjects(json['options'], LevelUpOption.fromJson),
    known: jsonObjects(json['known'], ChoiceItem.fromJson),
    fixed: jsonObjects(json['fixed'], ChoiceItem.fromJson),
    label: jsonStrOrNull(json['label']),
    linkedTo: ChoiceLink.fromJson(json['linkedTo']),
    warning: jsonStrOrNull(json['warning']),
    alsoFrom: jsonStrings(json['alsoFrom']),
    requires: switch (jsonMap(json['requires'])) {
      final r? => (choiceKey: jsonStr(r['choiceKey']), index: jsonStr(r['index'])),
      null => null,
    },
  );
  final String key;
  final String name;
  String get displayName => featureName(name);
  final LevelChoiceKind kind;
  final List<String> alsoFrom;
  final ({String choiceKey, String index})? requires;
  final int choose;
  final int required;
  final ChoiceReplace? replace;
  final bool cumulative;
  final String note;
  final String? subclassIndex;
  final String? setId;
  final bool freeText;
  final List<LevelUpOption> options;
  final List<ChoiceItem> known;
  final String? warning;
  final List<ChoiceItem> fixed;
  final String? label;
  final ChoiceLink? linkedTo;
  bool get replacementOnly => choose == 0 && fixed.isEmpty;
  bool get asksNothing => replacementOnly && known.isEmpty;
  bool get isReplacement => key.startsWith(replacementKeyPrefix);
  LevelUpOption? option(String index) {
    for (final o in options) {
      if (o.index == index) return o;
    }
    return null;
  }
}

class LevelUpSpellcasting {
  const LevelUpSpellcasting({
    required this.classIndex,
    this.ability,
    this.isPactCaster = false,
    this.cantripsKnown,
    this.spellsKnown,
    this.maxSpellLevel = 0,
    this.currentCantrips = 0,
    this.currentSpells = 0,
    this.spellSlots = const [],
    this.preparesSpells = false,
  });
  factory LevelUpSpellcasting.fromJson(Map<String, dynamic> json) => LevelUpSpellcasting(
    classIndex: jsonStr(json['classIndex']),
    ability: jsonStrOrNull(json['ability']),
    isPactCaster: jsonBool(json['isPactCaster']),
    cantripsKnown: jsonInt(json['cantripsKnown']),
    spellsKnown: jsonInt(json['spellsKnown']),
    maxSpellLevel: jsonInt(json['maxSpellLevel']) ?? 0,
    currentCantrips: jsonInt(json['currentCantrips']) ?? 0,
    currentSpells: jsonInt(json['currentSpells']) ?? 0,
    spellSlots: [for (final s in (json['spellSlots'] as List? ?? const [])) jsonInt(s) ?? 0],
    preparesSpells: jsonBool(json['preparesSpells']),
  );
  final String classIndex;
  final String? ability;
  final bool isPactCaster;
  final int? cantripsKnown;
  final int? spellsKnown;
  final int maxSpellLevel;
  final int currentCantrips;
  final int currentSpells;
  final List<int> spellSlots;
  final bool preparesSpells;
}

class LevelUpNewFeature {
  const LevelUpNewFeature({
    required this.name,
    this.description = const [],
    this.subclassIndex,
    this.originalName,
  });
  factory LevelUpNewFeature.fromJson(Map<String, dynamic> json) => LevelUpNewFeature(
    name: jsonStr(json['name']),
    description: jsonStrings(json['description']),
    subclassIndex: jsonStrOrNull(json['subclassIndex']),
    originalName: jsonStrOrNull(json['originalName']),
  );
  final String name;
  final List<String> description;
  final String? subclassIndex;
  final String? originalName;
}
