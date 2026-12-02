import '../models.dart';

/// `GET /characters/{id}/retraining`: the Ability Score Improvements and
/// feats already chosen at a level, each with the feats that can replace it.
class Retraining {
  const Retraining({this.choices = const []});

  factory Retraining.fromJson(Map<String, dynamic> json) => Retraining(
    choices: [
      for (final c in (json['choices'] as List? ?? const []))
        if (c is Map<String, dynamic>) RetrainChoice.fromJson(c),
    ],
  );

  final List<RetrainChoice> choices;
}

/// One "improvement or feat" already chosen: [asi] ("str" → 2) or [feat].
/// [abilityScores] are the scores without it and [abilityMax] the highest
/// each may reach.
class RetrainChoice {
  const RetrainChoice({
    required this.choiceId,
    required this.classIndex,
    required this.level,
    this.asi,
    this.featIndex,
    this.featName,
    this.ability,
    this.abilityScores = const {},
    this.abilityMax = const {},
    this.feats = const [],
  });

  factory RetrainChoice.fromJson(Map<String, dynamic> json) {
    Map<String, int> ints(Object? value) => {
      if (value is Map)
        for (final e in value.entries)
          if (e.value is num) '${e.key}': (e.value as num).toInt(),
    };
    final feat = json['feat'];
    final asi = ints(json['asi']);
    return RetrainChoice(
      choiceId: '${json['choiceId']}',
      classIndex: '${json['classIndex'] ?? ''}',
      level: (json['level'] as num?)?.toInt() ?? 0,
      asi: asi.isEmpty ? null : asi,
      featIndex: feat is Map ? '${feat['index']}' : null,
      featName: feat is Map ? '${feat['name'] ?? feat['index']}' : null,
      ability: json['ability'] as String?,
      abilityScores: ints(json['abilityScores']),
      abilityMax: ints(json['abilityMax']),
      feats: [
        for (final f in (json['feats'] as List? ?? const []))
          if (f is Map<String, dynamic>) LevelUpOption.fromJson(f),
      ],
    );
  }

  final String choiceId;
  final String classIndex;
  final int level;
  final Map<String, int>? asi;
  final String? featIndex;
  final String? featName;
  final String? ability;
  final Map<String, int> abilityScores;
  final Map<String, int> abilityMax;
  final List<LevelUpOption> feats;

  /// Score of [ability] without this choice.
  int score(String ability) => abilityScores[ability] ?? 10;

  /// Highest score [ability] may reach.
  int max(String ability) => abilityMax[ability] ?? 20;
}
