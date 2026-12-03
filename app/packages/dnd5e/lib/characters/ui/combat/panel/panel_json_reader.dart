class PanelParseException implements Exception {
  const PanelParseException(this.message);

  final String message;

  @override
  String toString() => 'PanelParseException: $message';
}

class JsonObj {
  JsonObj(this.map, this.path);

  factory JsonObj.of(Object? json, String path) {
    if (json is! Map) throw PanelParseException('$path must be an object');
    return JsonObj(json, path);
  }

  final Map<Object?, Object?> map;
  final String path;

  T _need<T>(String k) {
    final v = map[k];
    if (v is! T) throw PanelParseException('$path.$k must be a $T, got $v');
    return v;
  }

  String str(String k) => _need<String>(k);
  int integer(String k) => _need<int>(k);
  bool flag(String k) => _need<bool>(k);
  String? optStr(String k) => map.containsKey(k) ? str(k) : null;
  int? optInt(String k) => map.containsKey(k) ? integer(k) : null;
  JsonObj obj(String k) => JsonObj.of(map[k], '$path.$k');
  List<Object?> list(String k) => _need<List<Object?>>(k);

  E named<E>(String k, Map<String, E> table) {
    final v = str(k);
    return table[v] ?? (throw PanelParseException('$path.$k: unknown value "$v"'));
  }

  E? optNamed<E>(String k, Map<String, E> table) => map.containsKey(k) ? named(k, table) : null;
}
