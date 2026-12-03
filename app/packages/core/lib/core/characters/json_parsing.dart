Map<String, dynamic>? jsonMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : null;

String jsonStr(Object? value, [String fallback = '']) {
  if (value == null) return fallback;
  return value is String ? value : value.toString();
}

String? jsonStrOrNull(Object? value) {
  final text = jsonStr(value);
  return text.isEmpty ? null : text;
}

int? jsonInt(Object? value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

DateTime? jsonDate(Object? value) => value is String ? DateTime.tryParse(value) : null;

List<T> jsonObjects<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value is! List) return const [];
  return [
    for (final e in value)
      if (e is Map) parse(Map<String, dynamic>.from(e)),
  ];
}

T enumFromApi<T extends Enum>(List<T> values, String Function(T) apiOf, Object? raw, T fallback) {
  final text = jsonStr(raw).toLowerCase();
  for (final v in values) {
    if (apiOf(v).toLowerCase() == text) return v;
  }
  return fallback;
}

Map<String, int> hitDiceMap(Object? value) {
  final dice = jsonMap(value) ?? const {};
  return {
    for (final e in dice.entries)
      if ((jsonInt(e.value) ?? 0) > 0) e.key: jsonInt(e.value)!,
  };
}
