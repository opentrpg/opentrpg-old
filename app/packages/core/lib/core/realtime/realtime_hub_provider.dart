import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../server/server_config_controller.dart';
import '../server/server_url.dart';
import 'realtime_hub.dart';
import 'signalr_realtime_hub.dart';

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
    accessToken: () => ref.read(sessionRenewalProvider).validToken(),
    onUnauthorized: () async {
      final renewal = ref.read(sessionRenewalProvider);
      try {
        await renewal.renew(await renewal.storage.readAccessToken());
      } catch (_) {}
    },
  );
  ref.onDispose(hub.dispose);
  return hub;
});
