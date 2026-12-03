import '../characters/models.dart' show HpMode;

import 'package:opentrpg_core/core/catalog/content_original.dart';

import '../i18n/glossary.dart';

HpMode? hpModeOfKind(Object? kind) => switch (kind) {
  'fixed' => HpMode.fixed,
  'roll' => HpMode.roll,
  _ => null,
};

String kindOfHpMode(HpMode mode) => switch (mode) {
  HpMode.fixed => 'fixed',
  HpMode.roll => 'roll',
};

class HitPointMode {
  const HitPointMode({
    required this.index,
    required this.mode,
    required this.name,
    this.language,
    this.original,
    this.source,
    this.allowed = true,
  });

  static HitPointMode? tryParse(Map<String, dynamic> json) {
    final mode = hpModeOfKind(json['kind']);
    if (mode == null) return null;
    return HitPointMode(
      index: json['index'] is String ? json['index'] as String : '',
      mode: mode,
      name: json['name'] is String ? json['name'] as String : kindOfHpMode(mode),
      language: contentLanguageOf(json),
      original: ContentOriginal.fromJson(json['original']),
      source: json['source'] is String ? json['source'] as String : null,
      allowed: json['allowed'] != false,
    );
  }

  final String index;
  final HpMode mode;
  final String name;
  final String? language;
  final ContentOriginal? original;
  final String? source;
  final bool allowed;

  String get displayName => elementTerm(
    GlossaryGroup.hitPointModes,
    name,
    index: index,
    contentLanguage: language,
    original: original,
    capitalize: true,
  );

  String get originalName => original?.name ?? name;

  HitPointMode copyWith({required bool allowed}) => HitPointMode(
    index: index,
    mode: mode,
    name: name,
    language: language,
    original: original,
    source: source,
    allowed: allowed,
  );
}

List<HitPointMode> hitPointModesFromJson(Object? json) => [
  for (final m in json is List ? json : const [])
    if (m is Map) ?HitPointMode.tryParse(Map<String, dynamic>.from(m)),
];

List<HitPointMode> allowedModesOf(List<HitPointMode> modes) {
  final seen = <HpMode>{};
  return [
    for (final m in modes)
      if (m.allowed && seen.add(m.mode)) m,
  ];
}
