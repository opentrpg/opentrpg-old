import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TrustStore {
  const TrustStore._(this.context, this.certificateCount);

  final SecurityContext context;

  final int certificateCount;

  static const MethodChannel channel = MethodChannel('com.opentrpg/trust');

  static Future<TrustStore> load({@visibleForTesting bool? isAndroid}) async {
    var pems = const <String>[];
    if (isAndroid ?? (!kIsWeb && Platform.isAndroid)) {
      try {
        final raw = await channel.invokeListMethod<String>('userCertificates');
        pems = raw ?? const [];
      } catch (error) {
        debugPrint('Could not read user certificates: $error');
      }
    }
    return fromPem(pems);
  }

  @visibleForTesting
  static TrustStore fromPem(List<String> certificates) {
    final context = SecurityContext(withTrustedRoots: true);
    var added = 0;
    for (final pem in certificates) {
      try {
        context.setTrustedCertificatesBytes(utf8.encode(pem));
        added++;
      } catch (error) {
        debugPrint('Skipping an invalid user certificate: $error');
      }
    }
    return TrustStore._(context, added);
  }
}

class _TrustHttpOverrides extends HttpOverrides {
  _TrustHttpOverrides(this._context);

  final SecurityContext _context;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context ?? _context);
}

Future<TrustStore> installGlobalHttpOverrides({@visibleForTesting bool? isAndroid}) async {
  final store = await TrustStore.load(isAndroid: isAndroid);
  HttpOverrides.global = _TrustHttpOverrides(store.context);
  return store;
}

final trustedUserCertificateCountProvider = Provider<int>((ref) => 0);
