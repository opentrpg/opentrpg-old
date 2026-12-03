import 'package:opentrpg_core/core/catalog/content_original.dart';

import 'json_readers.dart';

enum AbilityScoreMethodKind {
  roll,
  array,
  pointBuy;

  static AbilityScoreMethodKind? fromApi(Object? value) =>
      values.where((k) => k.name.toLowerCase() == jsonStr(value).toLowerCase()).firstOrNull;
}

class AbilityScoreMethod {
  const AbilityScoreMethod({
    required this.index,
    required this.kind,
    required this.name,
    this.language,
    this.original,
    this.description = const [],
    this.source,
    this.count = 0,
    this.sides = 0,
    this.drop = 0,
    this.values = const [],
    this.budget = 0,
    this.min = 0,
    this.max = 0,
    this.costs = const {},
  });

  factory AbilityScoreMethod.fromJson(Map<String, dynamic> json) => AbilityScoreMethod(
    index: jsonStr(json['index']),
    kind: AbilityScoreMethodKind.fromApi(json['kind']) ?? AbilityScoreMethodKind.array,
    name: jsonStr(json['name'], jsonStr(json['index'])),
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
    description: jsonStrList(json['description']),
    source: jsonStrOrNull(json['source']),
    count: jsonInt(json['count']) ?? 0,
    sides: jsonInt(json['sides']) ?? 0,
    drop: jsonInt(json['drop']) ?? 0,
    values: [
      if (json['values'] is List)
        for (final v in json['values'] as List) ?jsonInt(v),
    ],
    budget: jsonInt(json['budget']) ?? 0,
    min: jsonInt(json['min']) ?? 0,
    max: jsonInt(json['max']) ?? 0,
    costs: {
      if (jsonMap(json['costs']) case final costs?)
        for (final e in costs.entries)
          if ((int.tryParse(e.key), jsonInt(e.value)) case (final int k, final int v)) k: v,
    },
  );

  static AbilityScoreMethod? tryParse(Map<String, dynamic> json) =>
      AbilityScoreMethodKind.fromApi(json['kind']) == null
      ? null
      : AbilityScoreMethod.fromJson(json);

  final String index;
  final AbilityScoreMethodKind kind;
  final String name;
  final String? language;
  final ContentOriginal? original;
  final List<String> description;
  final String? source;
  final int count;
  final int sides;
  final int drop;
  final List<int> values;
  final int budget;
  final int min;
  final int max;
  final Map<int, int> costs;

  String get displayName => name;

  String get originalName => original?.name ?? name;

  int get kept => count - drop;

  int get rollMin => kept;

  int get rollMax => kept * sides;

  String get diceExpression => drop > 0 ? '${count}d${sides}kh$kept' : '${count}d$sides';

  int? parseRoll(String text) {
    final value = int.tryParse(text.trim());
    return value != null && value >= rollMin && value <= rollMax ? value : null;
  }

  int costOf(int score) => costs[score] ?? 0;

  int totalCost(Iterable<int> scores) => scores.fold(0, (sum, s) => sum + costOf(s));

  bool canRaise(int score, int spent) =>
      score < max &&
      costs.containsKey(score + 1) &&
      costOf(score + 1) - costOf(score) <= budget - spent;
}
