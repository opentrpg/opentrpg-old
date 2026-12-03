import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:opentrpg_core/core/realtime/connection_diagnostics.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';

Future<CoreLocalizations> loadEnglish() => CoreLocalizations.delegate.load(const Locale('en'));

DiagnosticAction diagOk(String detail) =>
    (_) async => detail;

DiagnosticAction diagFail(Object error) =>
    (_) async => throw error;

DioException diagHttp(int status) => DioException(
  requestOptions: RequestOptions(path: '/x'),
  response: Response(
    requestOptions: RequestOptions(path: '/x'),
    statusCode: status,
  ),
  type: DioExceptionType.badResponse,
);

ConnectionDiagnostics diagnosticsWith({
  DiagnosticAction? health,
  DiagnosticAction? session,
  DiagnosticAction? negotiate,
  DiagnosticAction? hub,
  bool signedIn = true,
  Future<NetworkReport> Function()? network,
  Future<String?> Function()? liveTransport,
}) => ConnectionDiagnostics(
  network: network,
  liveTransport: liveTransport,
  health: health ?? diagOk('HTTP 200'),
  session: session ?? diagOk('Valid session'),
  negotiate: negotiate ?? diagOk('transports: WebSockets, ServerSentEvents, LongPolling'),
  hub: hub ?? diagOk('WebSockets'),
  isSignedIn: () => signedIn,
);
