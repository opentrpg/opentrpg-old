import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../auth/auth_interceptor.dart';
import '../auth/auth_repository.dart';
import '../auth/auth_state.dart';
import '../auth/token_storage.dart';
import '../cache/response_cache.dart';
import '../cache/stale_data.dart';
import '../server/server_config_controller.dart';
import '../server/server_url.dart';
import 'api_client.dart';
import 'connectivity.dart';
import 'connectivity_interceptor.dart';

final Provider<ApiClient> apiClientProvider = Provider<ApiClient>((ref) {
  final (baseUrl, pinned) = ref.watch(
    serverConfigProvider.select((config) {
      final host = serverHost(config.baseUrl);
      return (config.baseUrl, host == null ? null : config.trustedFingerprints[host]);
    }),
  );
  final client = ApiClient(
    baseUrl: baseUrl,
    pinnedFingerprint: pinned,
    cache: ref.watch(responseCacheProvider),
    onFreshness: (key, staleSince) {
      if (ref.mounted) ref.read(staleDataProvider.notifier).report(key, staleSince);
    },
  );
  client.dio.interceptors.add(
    AuthInterceptor(
      dio: client.dio,
      storage: ref.watch(tokenStorageProvider),
      refresh: () async {
        final auth = await ref.read(authRepositoryProvider).refresh();
        final controller = ref.read(authControllerProvider.notifier);
        if (ref.read(authControllerProvider) is AuthSignedIn) {
          controller.updateUser(auth.user);
        }
        return auth;
      },
      onSessionExpired: () => ref.read(authControllerProvider.notifier).onSessionExpired(),
    ),
  );
  ref.listen(
    connectivityProvider.select((status) => status.networkGeneration),
    (_, _) => client.resetConnections(),
  );
  var lastReset = DateTime.fromMillisecondsSinceEpoch(0);
  client.dio.interceptors.add(
    ConnectivityInterceptor((reached) {
      final now = DateTime.now();
      if (!reached && now.difference(lastReset) > const Duration(seconds: 5)) {
        lastReset = now;
        client.resetConnections();
      }
      if (!ref.mounted) return;
      final connectivity = ref.read(connectivityProvider.notifier);
      reached ? connectivity.reportRequestSucceeded() : connectivity.reportRequestFailed();
    }),
  );
  return client;
});
