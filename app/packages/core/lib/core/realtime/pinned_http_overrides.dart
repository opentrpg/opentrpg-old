import 'dart:io';

import '../server/certificate_pinning.dart';
import '../server/server_url.dart';
import 'hub_link.dart';

Future<void> runWithPinnedCertificate(RealtimeEndpoint target, Future<void> Function() body) {
  final host = serverHost(target.baseUrl);
  final fingerprint = target.pinnedFingerprint;
  if (host == null || fingerprint == null || !target.baseUrl.startsWith('https://')) {
    return body();
  }
  return HttpOverrides.runWithHttpOverrides(
    body,
    PinnedHttpOverrides(host: host, fingerprint: fingerprint, previous: HttpOverrides.current),
  );
}

class PinnedHttpOverrides extends HttpOverrides {
  PinnedHttpOverrides({required String host, required this.fingerprint, this.previous})
    : host = host.toLowerCase();

  final String host;
  final String fingerprint;
  final HttpOverrides? previous;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = previous?.createHttpClient(context) ?? super.createHttpClient(context);
    client.badCertificateCallback = (cert, requestHost, port) =>
        requestHost.toLowerCase() == host &&
        fingerprintsMatch(certificateFingerprint(cert.der), fingerprint);
    return client;
  }
}
