import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cache/cache_database.dart';
import '../cache/response_cache.dart';
import '../network/connectivity.dart';
import '../network/trust_store.dart';
import '../server/server_config_repository.dart';
import '../storage/local_preferences.dart';
import '../systems/game_system_ui.dart';
import '../systems/system_registry.dart';
import '../update/update_controller.dart';

Future<List<Override>> hostOverrides({required List<GameSystemUi> systems}) async {
  final trustStore = await installGlobalHttpOverrides();
  final prefs = await SharedPreferences.getInstance();
  final responseCache = DriftResponseCache(CacheDatabase.open());
  responseCache.prune().ignore();
  final resumeWatcher = AppResumeWatcher()..attach();
  return [
    gameSystemsProvider.overrideWithValue(systems),
    serverConfigRepositoryProvider.overrideWithValue(ServerConfigRepository(prefs)),
    localPreferencesProvider.overrideWithValue(prefs),
    responseCacheProvider.overrideWithValue(responseCache),
    connectivitySourceProvider.overrideWithValue(PlatformConnectivitySource()),
    appResumedAfterBackgroundProvider.overrideWithValue(resumeWatcher.resumedAfterBackground),
    trustedUserCertificateCountProvider.overrideWithValue(trustStore.certificateCount),
    installedVersionProvider.overrideWithValue(await _installedVersion()),
  ];
}

Future<String?> _installedVersion() async {
  try {
    return (await PackageInfo.fromPlatform()).version;
  } catch (_) {
    return null;
  }
}
