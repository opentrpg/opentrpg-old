Map<String, dynamic> companionMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};
String companionStr(Object? value, [String fallback = '']) => value is String ? value : fallback;
String? companionStrOrNull(Object? value) => value is String && value.isNotEmpty ? value : null;
int? companionInt(Object? value) => switch (value) {
  final num v => v.toInt(),
  final String v => int.tryParse(v),
  _ => null,
};
double companionDouble(Object? value) => switch (value) {
  final num v => v.toDouble(),
  final String v => double.tryParse(v) ?? 0,
  _ => 0,
};
Map<String, int> companionIntMap(Object? value) => {
  for (final e in companionMap(value).entries)
    if (companionInt(e.value) case final int v) e.key: v,
};
List<T> companionObjects<T>(Object? value, T Function(Map<String, dynamic>) parse) => [
  if (value is List)
    for (final e in value)
      if (e is Map) parse(Map<String, dynamic>.from(e)),
];
List<String> companionStrings(Object? value) => [
  if (value is List)
    for (final e in value)
      if (e is String) e,
];
