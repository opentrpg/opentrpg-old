import 'package:flutter_riverpod/misc.dart' show Override;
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

/// What every host does before `runApp`, and the overrides it starts with:
/// the trust store (user CAs on Android), the preferences, the response
/// cache, the connectivity and the [systems] the host brings. The Android app
/// and the desktop share it, so neither duplicates a step.
///
/// [installedBuild] is the build number of the install (null skips the
/// update check). Must run after `WidgetsFlutterBinding.ensureInitialized`.
Future<List<Override>> hostOverrides({
  required List<GameSystemUi> systems,
  int? installedBuild,
}) async {
  // Must run before any HttpClient is created so user-installed CAs are trusted.
  final trustStore = await installGlobalHttpOverrides();
  final prefs = await SharedPreferences.getInstance();
  final responseCache = DriftResponseCache(CacheDatabase.open());
  // Old searches and pages add up; trimming is best effort.
  responseCache.prune().ignore();
  // Coming back after a while: the network may have changed unnoticed.
  final resumeWatcher = AppResumeWatcher()..attach();
  return [
    gameSystemsProvider.overrideWithValue(systems),
    serverConfigRepositoryProvider.overrideWithValue(ServerConfigRepository(prefs)),
    localPreferencesProvider.overrideWithValue(prefs),
    responseCacheProvider.overrideWithValue(responseCache),
    connectivitySourceProvider.overrideWithValue(PlatformConnectivitySource()),
    appResumedAfterBackgroundProvider.overrideWithValue(resumeWatcher.resumedAfterBackground),
    trustedUserCertificateCountProvider.overrideWithValue(trustStore.certificateCount),
    installedBuildProvider.overrideWithValue(installedBuild),
  ];
}
