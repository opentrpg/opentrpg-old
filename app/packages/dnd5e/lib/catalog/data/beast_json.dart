import '../../l10n/dnd5e_l10n.dart';
import '../../ui/measure_format.dart';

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

int? beastSpeed(Object? value) => value is Map ? beastInt(value['value']) : null;

Map<String, int> beastSpeedMap(Object? value) => {
  for (final e in beastMap(value).entries)
    if (beastSpeed(e.value) case final int v) e.key: v,
};

Map<String, List<String>> beastSpeedTags(Object? value) => {
  for (final e in beastMap(value).entries)
    if (e.value case {'tags': final List<Object?> tags} when tags.isNotEmpty)
      e.key: beastStrList(tags),
};

String withSpeedTags(Dnd5eLocalizations l, String speed, List<String>? tags) =>
    tags == null || tags.isEmpty
    ? speed
    : l.catalogFormatSpeedTags(speed, tags.map((t) => t.replaceAll('-', ' ')).join(', '));

String formatBeastSpeeds(
  Dnd5eLocalizations l,
  Map<String, int> speeds, [
  Map<String, List<String>> tags = const {},
]) => [
  for (final kind in beastSpeedOrder)
    if (speeds[kind] case final int feet)
      withSpeedTags(l, switch (kind) {
        'burrow' => l.catalogFormatSpeedBurrow(formatFeet(feet)),
        'climb' => l.catalogFormatSpeedClimb(formatFeet(feet)),
        'fly' => l.catalogFormatSpeedFly(formatFeet(feet)),
        'swim' => l.catalogFormatSpeedSwim(formatFeet(feet)),
        _ => formatFeet(feet),
      }, tags[kind]),
].join(', ');
