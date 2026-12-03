import '../characters/models.dart' show HpMode;
import '../i18n/glossary.dart' show localizedNameOf;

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
    this.localizedName,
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
      localizedName: localizedNameOf(json),
      source: json['source'] is String ? json['source'] as String : null,
      allowed: json['allowed'] != false,
    );
  }

  final String index;
  final HpMode mode;
  final String name;
  final String? localizedName;
  final String? source;
  final bool allowed;

  String get displayName => localizedName ?? name;

  HitPointMode copyWith({required bool allowed}) => HitPointMode(
    index: index,
    mode: mode,
    name: name,
    localizedName: localizedName,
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
