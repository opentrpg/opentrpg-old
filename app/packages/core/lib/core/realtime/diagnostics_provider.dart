import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/core_localizations.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_repository.dart';
import '../auth/auth_state.dart';
import '../network/api_client.dart';
import '../network/connectivity.dart';
import '../server/server_config_controller.dart';
import '../server/server_url.dart';
import 'connection_diagnostics.dart';
import 'realtime_provider.dart';

class EmptyBodyException extends FormatException {
  const EmptyBodyException() : super('empty body');
}

Object? decodeJsonBody(Object? data) {
  final text = switch (data) {
    final Uint8List bytes => utf8.decode(bytes, allowMalformed: true),
    Map() || List() => null,
    null => '',
    _ => '$data',
  };
  if (text == null) return data;
  final trimmed = text.replaceFirst('﻿', '').trim();
  if (trimmed.isEmpty) throw const EmptyBodyException();
  return jsonDecode(trimmed);
}

String describeResponse(Response<Object?> response, CoreLocalizations l10n) {
  final type = response.headers.value('content-type') ?? l10n.diagnosticsNoContentType;
  final body = '${response.data ?? ''}'.replaceAll(RegExp(r'\s+'), ' ').trim();
  final start = body.isEmpty
      ? l10n.diagnosticsEmptyBody
      : '"${body.length > 80 ? '${body.substring(0, 80)}…' : body}"';
  return 'HTTP ${response.statusCode} · $type · $start';
}

final diagnosticsProvider = Provider<ConnectionDiagnostics>((ref) {
  final dio = ref.read(apiClientProvider).dio;
  final options = Options(
    validateStatus: (_) => true,
    receiveTimeout: const Duration(seconds: 10),
    sendTimeout: const Duration(seconds: 10),
  );

  return ConnectionDiagnostics(
    isSignedIn: () => ref.read(authControllerProvider) is AuthSignedIn,
    health: (l10n) async {
      final response = await dio.get<Object?>(
        '/health',
        options: options.copyWith(responseType: ResponseType.plain),
      );
      final status = response.statusCode ?? 0;
      if (status < 200 || status >= 300) throw DiagnosticHttpError(status);
      if ('${response.data}'.trim() != 'Healthy') {
        throw DiagnosticFailure(l10n.diagnosticsNotApi(describeResponse(response, l10n)));
      }
      return 'HTTP $status';
    },
    session: (l10n) async {
      final user = await ref.read(authRepositoryProvider).me();
      return l10n.diagnosticsSessionValid(user.displayName);
    },
    negotiate: (l10n) async {
      await freshAccessToken(ref);
      final response = await dio.post<Object?>(
        '/hubs/campaign/negotiate',
        queryParameters: const {'negotiateVersion': 1},
        options: options.copyWith(responseType: ResponseType.plain),
      );
      final status = response.statusCode ?? 0;
      if (status < 200 || status >= 300) throw DiagnosticHttpError(status);
      final Object? body;
      try {
        body = decodeJsonBody(response.data);
      } on FormatException catch (e) {
        final reason = e is EmptyBodyException
            ? l10n.diagnosticsEmptyBody
            : l10n.diagnosticsNotJson(e.message);
        throw DiagnosticFailure(
          l10n.diagnosticsInvalidResponse(reason, describeResponse(response, l10n)),
        );
      }
      final transports = body is Map ? body['availableTransports'] : null;
      if (transports is! List || transports.isEmpty) {
        throw DiagnosticFailure(l10n.diagnosticsNoTransports);
      }
      final names = [
        for (final t in transports)
          if (t is Map && t['transport'] != null) '${t['transport']}',
      ];
      return l10n.diagnosticsTransports(status, names.join(', '));
    },
    hub: (_) => ref.read(realtimeHubProvider).probe(),
    liveTransport: () async {
      final response = await dio.get<Object?>('/api/v1/realtime/status', options: options);
      final body = response.data;
      if (body is! Map || (body['connections'] as num? ?? 0) <= 0) return null;
      final transport = body['transport'];
      return transport is String && transport.isNotEmpty ? transport : null;
    },
    network: () async {
      final network = ref.read(connectivityProvider).network;
      final host = serverHost(ref.read(serverConfigProvider).baseUrl);
      if (host == null) return NetworkReport(network: network);
      try {
        final addresses = await InternetAddress.lookup(host).timeout(const Duration(seconds: 5));
        return NetworkReport(
          network: network,
          host: host,
          addresses: [for (final address in addresses) address.address],
        );
      } catch (error) {
        return NetworkReport(
          network: network,
          host: host,
          error: error is SocketException ? error.message : ConnectionDiagnostics.summary(error),
        );
      }
    },
  );
});
