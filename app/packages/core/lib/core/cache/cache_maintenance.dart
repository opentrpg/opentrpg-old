import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../files/file_disk_cache.dart';
import 'response_cache.dart';
import 'stale_data.dart';

class CacheMaintenance {
  CacheMaintenance(this._ref);

  final Ref _ref;

  Future<void> clearAll() async {
    try {
      await _ref.read(responseCacheProvider).clear();
    } catch (_) {}
    await _ref.read(fileDiskCacheProvider).clear();
    if (_ref.mounted) _ref.read(staleDataProvider.notifier).clear();
  }
}

final cacheMaintenanceProvider = Provider<CacheMaintenance>(CacheMaintenance.new);
