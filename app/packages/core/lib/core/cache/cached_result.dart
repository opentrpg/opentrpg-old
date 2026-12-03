class CachedResult<T> {
  const CachedResult(this.data, {required this.isStale, required this.fetchedAt});

  final T data;

  final bool isStale;

  final DateTime fetchedAt;
}

T Function(Object? json) parseObject<T>(T Function(Map<String, dynamic> json) fromJson) =>
    (json) => fromJson(json as Map<String, dynamic>);

List<T> Function(Object? json) parseList<T>(T Function(Map<String, dynamic> json) fromJson) =>
    (json) => [for (final e in json as List) fromJson(e as Map<String, dynamic>)];
