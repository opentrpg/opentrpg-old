import '../../../core/catalog/content_original.dart';

int? _int(Object? value) => switch (value) {
  final num n => n.toInt(),
  final String s => int.tryParse(s),
  _ => null,
};

String _str(Object? value) => value is String ? value : '';

class RuleParameter {
  const RuleParameter({
    required this.index,
    required this.min,
    required this.max,
    required this.defaultValue,
    this.name = '',
    this.language,
    this.original,
  });

  factory RuleParameter.fromJson(Map<String, dynamic> json) {
    final min = _int(json['min']) ?? 0;
    final raw = _int(json['max']) ?? min;
    final max = raw < min ? min : raw;
    return RuleParameter(
      index: _str(json['index']),
      min: min,
      max: max,
      defaultValue: (_int(json['default']) ?? min).clamp(min, max),
      name: _str(json['name']),
      language: contentLanguageOf(json),
      original: ContentOriginal.fromJson(json['original']),
    );
  }

  final String index;
  final int min;
  final int max;
  final int defaultValue;
  final String name;
  final String? language;
  final ContentOriginal? original;

  int clamp(int value) => value.clamp(min, max);
}

class OptionalRule {
  const OptionalRule({
    required this.index,
    this.kind = '',
    this.name = '',
    this.description = '',
    this.source,
    this.parameters = const [],
    this.enabled = false,
    this.values = const {},
    this.language,
    this.original,
  });

  factory OptionalRule.fromJson(Map<String, dynamic> json) {
    final values = json['values'];
    return OptionalRule(
      index: _str(json['index']),
      kind: _str(json['kind']),
      name: _str(json['name']),
      description: _str(json['description']),
      source: json['source'] is String ? json['source'] as String : null,
      parameters: [
        for (final p in json['parameters'] as List? ?? const [])
          if (p is Map) RuleParameter.fromJson(Map<String, dynamic>.from(p)),
      ],
      enabled: json['enabled'] == true,
      language: contentLanguageOf(json),
      original: ContentOriginal.fromJson(json['original']),
      values: {
        if (values is Map)
          for (final e in values.entries)
            if (_int(e.value) case final int v) '${e.key}': v,
      },
    );
  }

  final String index;
  final String kind;
  final String name;
  final String description;
  final String? source;
  final List<RuleParameter> parameters;
  final bool enabled;
  final Map<String, int> values;
  final String? language;
  final ContentOriginal? original;

  int valueOf(RuleParameter parameter) =>
      parameter.clamp(values[parameter.index] ?? parameter.defaultValue);

  OptionalRule copyWith({bool? enabled, Map<String, int>? values}) => OptionalRule(
    index: index,
    kind: kind,
    name: name,
    description: description,
    source: source,
    parameters: parameters,
    enabled: enabled ?? this.enabled,
    values: values ?? this.values,
    language: language,
    original: original,
  );

  OptionalRuleChange toChange() => OptionalRuleChange(
    index: index,
    enabled: enabled,
    values: {for (final p in parameters) p.index: valueOf(p)},
  );
}

class OptionalRuleChange {
  const OptionalRuleChange({required this.index, required this.enabled, this.values = const {}});

  final String index;
  final bool enabled;
  final Map<String, int> values;

  Map<String, dynamic> toJson() => {
    'index': index,
    'enabled': enabled,
    if (values.isNotEmpty) 'values': values,
  };

  @override
  bool operator ==(Object other) =>
      other is OptionalRuleChange &&
      other.index == index &&
      other.enabled == enabled &&
      other.values.length == values.length &&
      values.entries.every((e) => other.values[e.key] == e.value);

  @override
  int get hashCode => Object.hash(
    index,
    enabled,
    Object.hashAllUnordered(values.entries.map((e) => Object.hash(e.key, e.value))),
  );
}

List<OptionalRule> optionalRulesFromJson(Object? json) => [
  for (final r in json as List? ?? const [])
    if (r is Map) OptionalRule.fromJson(Map<String, dynamic>.from(r)),
];

List<OptionalRuleChange> optionalRuleChanges(List<OptionalRule> rules) => [
  for (final r in rules) r.toChange(),
];
