import 'json_support.dart';
import 'level_up_choice.dart';
import 'level_up_plan_parts.dart';

class LevelUpPlan {
  const LevelUpPlan({
    this.characterId = '',
    this.currentLevel = 0,
    required this.targetLevel,
    required this.classIndex,
    this.classLevel = 1,
    this.hitDie = 8,
    this.conModifier = 0,
    this.classes = const [],
    this.automaticFeatures = const [],
    this.choices = const [],
    this.spellcasting,
    this.newFeatures = const [],
  });
  factory LevelUpPlan.fromJson(Map<String, dynamic> json) {
    final spellcasting = jsonMap(json['spellcasting']);
    final currentLevel = jsonInt(json['currentLevel']) ?? 0;
    return LevelUpPlan(
      characterId: jsonStr(json['characterId']),
      currentLevel: currentLevel,
      targetLevel: jsonInt(json['targetLevel']) ?? currentLevel + 1,
      classIndex: jsonStr(json['classIndex']),
      classLevel: jsonInt(json['classLevel']) ?? 1,
      hitDie: jsonInt(json['hitDie']) ?? 8,
      conModifier: jsonInt(json['conModifier']) ?? 0,
      classes: jsonObjects(json['classes'], LevelUpClassOption.fromJson),
      automaticFeatures: jsonObjects(json['automaticFeatures'], LevelUpFeature.fromJson),
      choices: jsonObjects(json['choices'], LevelUpChoice.fromJson),
      spellcasting: spellcasting == null ? null : LevelUpSpellcasting.fromJson(spellcasting),
      newFeatures: jsonObjects(json['newFeatures'], LevelUpNewFeature.fromJson),
    );
  }
  final String characterId;
  final int currentLevel;
  final int targetLevel;
  final String classIndex;
  final int classLevel;
  final int hitDie;
  final int conModifier;
  final List<LevelUpClassOption> classes;
  final List<LevelUpFeature> automaticFeatures;
  final List<LevelUpChoice> choices;
  final LevelUpSpellcasting? spellcasting;
  final List<LevelUpNewFeature> newFeatures;
  List<LevelUpNewFeature> newFeaturesFor(String? subclassIndex) => [
    for (final f in newFeatures)
      if (f.subclassIndex == null || f.subclassIndex == subclassIndex) f,
  ];
  LevelUpClassOption? get selectedClass {
    for (final c in classes) {
      if (c.classIndex == classIndex) return c;
    }
    return null;
  }
}

class LevelUpChoiceAnswer {
  const LevelUpChoiceAnswer.picks(this.key, this.selected, {this.replaced = const []})
    : asi = null,
      feat = null,
      ability = null,
      removedSavingThrows = const [];
  const LevelUpChoiceAnswer.asi(this.key, Map<String, int> this.asi)
    : selected = const [],
      replaced = const [],
      feat = null,
      ability = null,
      removedSavingThrows = const [];
  const LevelUpChoiceAnswer.feat(
    this.key,
    String this.feat, {
    this.ability,
    this.removedSavingThrows = const [],
  }) : selected = const [],
       replaced = const [],
       asi = null;
  final String key;
  final List<String> selected;
  final List<String> replaced;
  final Map<String, int>? asi;
  final String? feat;
  final String? ability;
  final List<String> removedSavingThrows;
  Map<String, dynamic> toJson() => {
    'key': key,
    'selected': asi != null
        ? {'asi': asi}
        : feat != null
        ? {
            'feat': feat,
            'ability': ?ability,
            if (removedSavingThrows.isNotEmpty) 'removedSavingThrows': removedSavingThrows,
          }
        : selected,
    if (replaced.isNotEmpty) 'replaced': replaced,
  };
}

class LevelUpRequest {
  const LevelUpRequest({this.classIndex, required this.hitPointsRolled, this.choices = const []});
  final String? classIndex;
  final int hitPointsRolled;
  final List<LevelUpChoiceAnswer> choices;
  Map<String, dynamic> toJson() => {
    'classIndex': classIndex,
    'hitPointsRolled': hitPointsRolled,
    'choices': [for (final c in choices) c.toJson()],
  };
}
