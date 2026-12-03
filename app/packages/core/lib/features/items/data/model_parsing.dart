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

double? jsonDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

bool jsonBool(Object? value, [bool fallback = false]) {
  if (value is bool) return value;
  if (value == 'true') return true;
  if (value == 'false') return false;
  return fallback;
}

DateTime? jsonDate(Object? value) => value is String ? DateTime.tryParse(value) : null;

List<String> jsonStrList(Object? value) => value is List
    ? [
        for (final e in value)
          if (e != null) jsonStr(e),
      ]
    : const [];

List<String>? jsonStrListOrNull(Object? value) => value is List ? jsonStrList(value) : null;

List<T> jsonObjects<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value is! List) return const [];
  return [
    for (final e in value)
      if (e is Map) parse(Map<String, dynamic>.from(e)),
  ];
}
