import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

String certificateFingerprint(List<int> der) => sha256
    .convert(der)
    .bytes
    .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
    .join(':');

bool fingerprintsMatch(String a, String b) => _canonical(a) == _canonical(b);

String _canonical(String value) => value.replaceAll(RegExp(r'[^0-9a-fA-F]'), '').toLowerCase();

HttpClientAdapter pinnedCertificateAdapter({required String host, required String fingerprint}) {
  final pinnedHost = host.toLowerCase();
  return IOHttpClientAdapter(
    createHttpClient: () {
      final client = HttpClient();
      client.badCertificateCallback = (X509Certificate cert, String requestHost, int port) =>
          requestHost.toLowerCase() == pinnedHost &&
          fingerprintsMatch(certificateFingerprint(cert.der), fingerprint);
      return client;
    },
  );
}
