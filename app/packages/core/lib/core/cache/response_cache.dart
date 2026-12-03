import 'package:flutter_riverpod/flutter_riverpod.dart';

class CachedEntry {
  const CachedEntry({required this.body, required this.fetchedAt});

  final String body;
  final DateTime fetchedAt;
}

abstract class ResponseCache {
  Future<CachedEntry?> read(String key);

  Future<void> write(String key, String body, DateTime fetchedAt);

  Future<void> clear();

  Future<void> clearPrefix(String prefix);
}

String responseCacheKey(String path, [Map<String, Object?>? query]) {
  final params = <String, String>{
    for (final entry in [...?query?.entries]..sort((a, b) => a.key.compareTo(b.key)))
      if (entry.value != null) entry.key: _queryValue(entry.value!),
  };
  if (params.isEmpty) return path;
  return '$path?${Uri(queryParameters: params).query}';
}

String _queryValue(Object value) =>
    value is DateTime ? value.toUtc().toIso8601String() : value.toString();

class InMemoryResponseCache implements ResponseCache {
  final Map<String, CachedEntry> entries = {};

  @override
  Future<CachedEntry?> read(String key) async => entries[key];

  @override
  Future<void> write(String key, String body, DateTime fetchedAt) async =>
      entries[key] = CachedEntry(body: body, fetchedAt: fetchedAt);

  @override
  Future<void> clear() async => entries.clear();

  @override
  Future<void> clearPrefix(String prefix) async =>
      entries.removeWhere((key, _) => key.startsWith(prefix));
}

final responseCacheProvider = Provider<ResponseCache>((ref) => InMemoryResponseCache());
