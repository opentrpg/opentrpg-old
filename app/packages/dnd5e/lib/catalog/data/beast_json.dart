import '../../l10n/dnd5e_l10n.dart';

Map<String, dynamic> beastMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

String beastStr(Object? value, [String fallback = '']) => value is String ? value : fallback;

String? beastStrOrNull(Object? value) => value is String && value.isNotEmpty ? value : null;

int? beastInt(Object? value) => switch (value) {
  final int v => v,
  final num v => v.round(),
  final String v => int.tryParse(v),
  _ => null,
};

double beastDouble(Object? value) => switch (value) {
  final num v => v.toDouble(),
  final String v => double.tryParse(v) ?? 0,
  _ => 0,
};

Map<String, int> beastIntMap(Object? value) => {
  for (final e in beastMap(value).entries)
    if (beastInt(e.value) case final int v) e.key: v,
};

List<String> beastStrList(Object? value) => [
  if (value is List)
    for (final e in value)
      if (e is String) e,
];

List<T> beastObjects<T>(Object? value, T Function(Map<String, dynamic>) parse) => [
  if (value is List)
    for (final e in value)
      if (e is Map) parse(Map<String, dynamic>.from(e)),
];

const beastSpeedOrder = ['walk', 'burrow', 'climb', 'fly', 'swim'];

String formatBeastSpeeds(Dnd5eLocalizations l, Map<String, int> speeds) => [
  for (final kind in beastSpeedOrder)
    if (speeds[kind] case final int feet)
      switch (kind) {
        'burrow' => l.catalogFormatSpeedBurrow(feet),
        'climb' => l.catalogFormatSpeedClimb(feet),
        'fly' => l.catalogFormatSpeedFly(feet),
        'swim' => l.catalogFormatSpeedSwim(feet),
        _ => l.catalogFormatSpeedWalk(feet),
      },
].join(', ');
