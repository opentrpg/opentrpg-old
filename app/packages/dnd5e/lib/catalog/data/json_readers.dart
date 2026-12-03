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

bool jsonBool(Object? value) => value is bool ? value : value == 'true';

List<String> jsonStrList(Object? value) {
  if (value is List) {
    return [
      for (final e in value)
        if (e != null) jsonStr(e),
    ];
  }
  if (value is String && value.isNotEmpty) return [value];
  return const [];
}

List<T> jsonObjects<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value is! List) return const [];
  return [for (final e in value) ?jsonMap(e).let(parse)];
}

extension NullableLet<T> on T? {
  R? let<R>(R Function(T) f) {
    final self = this;
    return self == null ? null : f(self);
  }
}

String jsonName(Object? value) {
  if (value is Map) return jsonStr(value['name'] ?? value['index']);
  return jsonStr(value);
}

String titleFromIndex(String index) =>
    index.isEmpty ? index : '${index[0].toUpperCase()}${index.substring(1)}';

List<String> jsonNameList(Object? value) => value is List
    ? [
        for (final e in value)
          if (e != null) jsonName(e),
      ]
    : const [];

bool? jsonBoolOrNull(Object? value) => value == null ? null : jsonBool(value);

List<String> jsonStrItems(Object? value) => value is List
    ? [
        for (final e in value)
          if (e != null) jsonStr(e),
      ]
    : const [];

List<String>? jsonStrListOrNull(Object? value) => value is List ? jsonStrItems(value) : null;
