import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../auth/auth_interceptor.dart';
import '../auth/auth_repository.dart';
import '../auth/session_renewal.dart';
import '../auth/token_storage.dart';
import '../cache/response_cache.dart';
import '../cache/stale_data.dart';
import '../server/server_config_controller.dart';
import '../server/server_url.dart';
import 'api_client.dart';
import 'connectivity.dart';
import 'connectivity_interceptor.dart';
import 'local_writes.dart';

final Provider<(ApiClient, SessionRenewal)> _authenticatedClientProvider =
    Provider<(ApiClient, SessionRenewal)>((ref) {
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
      final storage = ref.watch(tokenStorageProvider);
      final renewal = SessionRenewal(
        storage: storage,
        refresh: () => AuthRepository(client, storage).refresh(),
        onRenewed: (auth) {
          if (ref.mounted) ref.read(authControllerProvider.notifier).updateUser(auth.user);
        },
        onEnded: () {
          if (ref.mounted) ref.read(authControllerProvider.notifier).onSessionExpired();
        },
      );
      client.dio.interceptors.addAll([
        LocalWriteInterceptor(ref.read(localWritesProvider)),
        AuthInterceptor(dio: client.dio, renewal: renewal),
      ]);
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
      return (client, renewal);
    });

final Provider<ApiClient> apiClientProvider = Provider<ApiClient>(
  (ref) => ref.watch(_authenticatedClientProvider).$1,
);

final Provider<SessionRenewal> sessionRenewalProvider = Provider<SessionRenewal>(
  (ref) => ref.watch(_authenticatedClientProvider).$2,
);
