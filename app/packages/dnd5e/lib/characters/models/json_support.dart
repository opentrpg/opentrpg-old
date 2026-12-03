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

bool jsonBool(Object? value, [bool fallback = false]) {
  if (value is bool) return value;
  if (value == 'true') return true;
  if (value == 'false') return false;
  return fallback;
}

List<T> jsonObjects<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value is! List) return const [];
  return [
    for (final e in value)
      if (e is Map) parse(Map<String, dynamic>.from(e)),
  ];
}

String capitalizedIndex(String index) =>
    index.isEmpty ? index : '${index[0].toUpperCase()}${index.substring(1)}';
T enumFromApi<T extends Enum>(List<T> values, String Function(T) apiOf, Object? raw, T fallback) {
  final text = jsonStr(raw).toLowerCase();
  for (final v in values) {
    if (apiOf(v).toLowerCase() == text) return v;
  }
  return fallback;
}

Map<String, int> jsonIntMap(Object? value) {
  final json = jsonMap(value);
  if (json == null) return const {};
  return {
    for (final e in json.entries)
      if (jsonInt(e.value) != null) e.key: jsonInt(e.value)!,
  };
}

List<String> jsonStrings(Object? value) =>
    value is List ? [for (final e in value) jsonStr(e)] : const <String>[];
