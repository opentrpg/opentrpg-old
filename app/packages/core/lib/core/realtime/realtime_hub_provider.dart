import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_repository.dart';
import '../auth/token_storage.dart';
import '../server/server_config_controller.dart';
import '../server/server_url.dart';
import 'realtime_hub.dart';
import 'signalr_realtime_hub.dart';

Future<String?> freshAccessToken(Ref ref) async {
  final storage = ref.read(tokenStorageProvider);
  try {
    final expiry = await storage.readAccessTokenExpiry();
    if (expiry != null && expiry.isBefore(DateTime.now().add(const Duration(seconds: 30)))) {
      await ref.read(authRepositoryProvider).me();
    }
  } catch (_) {}
  return storage.readAccessToken();
}

final realtimeHubProvider = Provider<RealtimeHub>((ref) {
  final hub = SignalRRealtimeHub(
    endpoint: () {
      final config = ref.read(serverConfigProvider);
      final host = serverHost(config.baseUrl);
      return (
        baseUrl: config.baseUrl,
        pinnedFingerprint: host == null ? null : config.trustedFingerprints[host],
      );
    },
    accessToken: () => freshAccessToken(ref),
  );
  ref.onDispose(hub.dispose);
  return hub;
});
