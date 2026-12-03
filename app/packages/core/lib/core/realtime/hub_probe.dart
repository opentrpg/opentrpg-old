import 'package:signalr_netcore/signalr_client.dart';

import 'hub_link.dart';
import 'pinned_http_overrides.dart';

const _probeTransports = [
  (HttpTransportType.WebSockets, 'WebSockets'),
  (HttpTransportType.ServerSentEvents, 'ServerSentEvents'),
  (HttpTransportType.LongPolling, 'LongPolling'),
];

Future<String> probeHubTransports(RealtimeEndpoint target, String url, String token) async {
  Object? lastError;
  for (final (transport, name) in _probeTransports) {
    final connection = HubConnectionBuilder()
        .withUrl(
          url,
          options: HttpConnectionOptions(
            accessTokenFactory: () async => token,
            transport: transport,
            requestTimeout: 8000,
          ),
        )
        .build();
    try {
      await runWithPinnedCertificate(
        target,
        () async => connection.start(),
      ).timeout(const Duration(seconds: 8));
      return name;
    } catch (error) {
      lastError = error;
    } finally {
      await connection.stop().timeout(const Duration(seconds: 2)).catchError((Object _) {});
    }
  }
  throw lastError ?? StateError('Could not connect');
}
