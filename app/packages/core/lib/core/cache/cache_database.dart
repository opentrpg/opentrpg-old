import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'response_cache.dart';

part 'cache_database.g.dart';

class CachedResponses extends Table {
  TextColumn get key => text()();

  TextColumn get body => text()();

  IntColumn get fetchedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [CachedResponses])
class CacheDatabase extends _$CacheDatabase {
  CacheDatabase(super.executor);

  factory CacheDatabase.open() => CacheDatabase(driftDatabase(name: 'response_cache'));

  @override
  int get schemaVersion => 1;
}

class DriftResponseCache implements ResponseCache {
  DriftResponseCache(this._db, {this.maxEntries = 2000});

  final CacheDatabase _db;

  final int maxEntries;

  @override
  Future<CachedEntry?> read(String key) async {
    final row = await (_db.select(
      _db.cachedResponses,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    if (row == null) return null;
    return CachedEntry(
      body: row.body,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(row.fetchedAt, isUtc: true),
    );
  }

  @override
  Future<void> write(String key, String body, DateTime fetchedAt) => _db
      .into(_db.cachedResponses)
      .insertOnConflictUpdate(
        CachedResponsesCompanion.insert(
          key: key,
          body: body,
          fetchedAt: fetchedAt.millisecondsSinceEpoch,
        ),
      );

  @override
  Future<void> clear() => _db.delete(_db.cachedResponses).go();

  @override
  Future<void> clearPrefix(String prefix) async {
    if (prefix.isEmpty) return clear();
    await (_db.delete(
      _db.cachedResponses,
    )..where((t) => t.key.substr(1, prefix.length).equals(prefix))).go();
  }

  Future<void> prune() async {
    final count = await _db.cachedResponses.count().getSingle();
    if (count <= maxEntries) return;
    await _db.customStatement(
      'DELETE FROM cached_responses WHERE key NOT IN '
      '(SELECT key FROM cached_responses ORDER BY fetched_at DESC LIMIT ?)',
      [maxEntries],
    );
  }

  Future<void> close() => _db.close();
}
