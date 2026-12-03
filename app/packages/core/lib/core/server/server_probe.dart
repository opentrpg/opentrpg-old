import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/core_localizations.dart';
import 'certificate_pinning.dart';

class ServerProbeResult {
  const ServerProbeResult({required this.name, required this.version});

  final String name;
  final String version;
}

enum ServerProbeFailure { timeout, dns, certificate, notAServer, unreachable }

class ServerProbeException implements Exception {
  const ServerProbeException(this.failure, {this.fingerprint, this.hadPinnedCertificate = false});

  final ServerProbeFailure failure;

  final String? fingerprint;

  final bool hadPinnedCertificate;

  String message(CoreLocalizations l10n) => switch (failure) {
    ServerProbeFailure.timeout => l10n.serverProbeTimeout,
    ServerProbeFailure.dns => l10n.serverProbeDns,
    ServerProbeFailure.certificate =>
      hadPinnedCertificate
          ? l10n.serverProbeCertificateChanged
          : l10n.serverProbeCertificateUntrusted,
    ServerProbeFailure.notAServer => l10n.serverProbeNotAServer,
    ServerProbeFailure.unreachable => l10n.serverProbeUnreachable,
  };

  @override
  String toString() => 'ServerProbeException($failure)';
}

class ServerProbe {
  const ServerProbe({this.adapterFactory});

  final HttpClientAdapter Function()? adapterFactory;

  Future<ServerProbeResult> check(String baseUrl, {String? pinnedFingerprint}) async {
    final uri = Uri.tryParse(baseUrl);
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        headers: const {'Accept': 'application/json'},
      ),
    );

    String? presentedFingerprint;
    if (adapterFactory != null) {
      dio.httpClientAdapter = adapterFactory!();
    } else if (uri != null && uri.scheme == 'https') {
      dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.badCertificateCallback = (cert, host, port) {
            final fingerprint = certificateFingerprint(cert.der);
            presentedFingerprint = fingerprint;
            return pinnedFingerprint != null &&
                host.toLowerCase() == uri.host.toLowerCase() &&
                fingerprintsMatch(fingerprint, pinnedFingerprint);
          };
          return client;
        },
      );
    }

    try {
      final response = await dio.get<Object?>('/api/v1/app/info');
      final data = response.data;
      if (data is Map && data['name'] is String && data['version'] is String) {
        return ServerProbeResult(name: data['name'] as String, version: data['version'] as String);
      }
      throw const ServerProbeException(ServerProbeFailure.notAServer);
    } on DioException catch (e) {
      throw _classify(e, fingerprint: presentedFingerprint, hadPinned: pinnedFingerprint != null);
    } finally {
      dio.close(force: true);
    }
  }

  ServerProbeException _classify(
    DioException e, {
    required String? fingerprint,
    required bool hadPinned,
  }) {
    final error = e.error;
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ServerProbeException(ServerProbeFailure.timeout);
      case DioExceptionType.badCertificate:
        return ServerProbeException(
          ServerProbeFailure.certificate,
          fingerprint: fingerprint,
          hadPinnedCertificate: hadPinned,
        );
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode ?? 0;
        return status >= 500
            ? const ServerProbeException(ServerProbeFailure.unreachable)
            : const ServerProbeException(ServerProbeFailure.notAServer);
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
      case DioExceptionType.cancel:
        if (error is HandshakeException || error is TlsException || error is CertificateException) {
          return ServerProbeException(
            ServerProbeFailure.certificate,
            fingerprint: fingerprint,
            hadPinnedCertificate: hadPinned,
          );
        }
        if (error is SocketException &&
            error.message.toLowerCase().contains('failed host lookup')) {
          return const ServerProbeException(ServerProbeFailure.dns);
        }
        return const ServerProbeException(ServerProbeFailure.unreachable);
    }
  }
}

final serverProbeProvider = Provider<ServerProbe>((ref) => const ServerProbe());
