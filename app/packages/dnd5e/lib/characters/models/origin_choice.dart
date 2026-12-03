import 'character_choices.dart';
import 'choice_link.dart';
import 'json_support.dart';
import 'level_up_option.dart';

enum OriginChoiceKind {
  abilityBonus('AbilityBonus'),
  skill('Skill'),
  language('Language'),
  tool('Tool'),
  cantrip('Cantrip'),
  feat('Feat'),
  traitOption('TraitOption');

  const OriginChoiceKind(this.apiValue);
  final String apiValue;
  static OriginChoiceKind fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, OriginChoiceKind.traitOption);
}

const starterFeatChoiceKey = 'campaign.starterFeat';
const classChoiceSource = 'class';
const insteadChoiceSuffix = '.instead';

class OriginChoice {
  const OriginChoice({
    required this.key,
    required this.name,
    required this.kind,
    this.source = 'race',
    this.choose = 1,
    this.required = 0,
    this.amount,
    this.freeText = false,
    this.note = '',
    this.options = const [],
    this.selected = const [],
    this.feat,
    this.ability,
    this.removedSavingThrows = const [],
    this.kindName,
    this.classIndex,
    this.level,
    this.setId,
    this.requires,
    this.warning,
    this.fixed = const [],
    this.label,
    this.linkedTo,
  });
  factory OriginChoice.fromJson(Map<String, dynamic> json) {
    final feat = jsonMap(json['feat']);
    final requires = jsonMap(json['requires']);
    return OriginChoice(
      key: jsonStr(json['key']),
      name: jsonStr(json['name'], jsonStr(json['key'])),
      kind: OriginChoiceKind.fromApi(json['kind']),
      source: jsonStr(json['source'], 'race'),
      choose: jsonInt(json['choose']) ?? 1,
      required: jsonInt(json['required']) ?? 0,
      amount: jsonInt(json['amount']),
      freeText: jsonBool(json['freeText']),
      note: jsonStr(json['note']),
      options: jsonObjects(json['options'], LevelUpOption.fromJson),
      selected: jsonObjects(json['selected'], ChoiceItem.fromJson),
      feat: feat == null ? null : ChoiceItem.fromJson(feat),
      ability: jsonStrOrNull(json['ability']),
      removedSavingThrows: jsonStrings(json['removedSavingThrows']),
      kindName: jsonStrOrNull(json['kind']),
      classIndex: jsonStrOrNull(json['classIndex']),
      level: jsonInt(json['level']),
      setId: jsonStrOrNull(json['setId']),
      requires: requires == null
          ? null
          : (choiceKey: jsonStr(requires['choiceKey']), index: jsonStr(requires['index'])),
      warning: jsonStrOrNull(json['warning']),
      fixed: jsonObjects(json['fixed'], ChoiceItem.fromJson),
      label: jsonStrOrNull(json['label']),
      linkedTo: ChoiceLink.fromJson(json['linkedTo']),
    );
  }
  final String key;
  final String name;
  final OriginChoiceKind kind;
  final String? kindName;
  final String? classIndex;
  final int? level;
  final String? setId;
  final ({String choiceKey, String index})? requires;
  final String? warning;
  final List<ChoiceItem> fixed;
  final String? label;
  final ChoiceLink? linkedTo;
  bool get isInstead => key.endsWith(insteadChoiceSuffix);
  bool get isClassChoice => source == classChoiceSource;
  final String source;
  final int choose;
  final int required;
  final int? amount;
  final bool freeText;
  final String note;
  final List<LevelUpOption> options;
  final List<ChoiceItem> selected;
  final ChoiceItem? feat;
  final String? ability;
  final List<String> removedSavingThrows;
  LevelUpOption? option(String index) {
    for (final o in options) {
      if (o.index == index) return o;
    }
    return null;
  }
}

class OriginChoices {
  const OriginChoices({this.characterId = '', this.complete = true, this.choices = const []});
  factory OriginChoices.fromJson(Map<String, dynamic> json) => OriginChoices(
    characterId: jsonStr(json['characterId']),
    complete: jsonBool(json['complete'], true),
    choices: jsonObjects(json['choices'], OriginChoice.fromJson),
  );
  final String characterId;
  final bool complete;
  final List<OriginChoice> choices;
}
