import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/server/server_probe.dart';

class ThrowingAdapter implements HttpClientAdapter {
  ThrowingAdapter({this.error, this.status, this.body});

  final DioException Function(RequestOptions)? error;
  final int? status;
  final Object? body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (error != null) throw error!(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status!,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ServerProbe', () {
    ServerProbe probeWith(ThrowingAdapter adapter) => ServerProbe(adapterFactory: () => adapter);

    test('devuelve nombre y versión', () async {
      final probe = probeWith(
        ThrowingAdapter(status: 200, body: {'name': 'Taberna', 'version': '1.0.0'}),
      );
      final result = await probe.check('http://dnd.example.com');
      expect(result.name, 'Taberna');
      expect(result.version, '1.0.0');
    });

    Future<ServerProbeFailure> failureOf(ThrowingAdapter adapter) async {
      try {
        await probeWith(adapter).check('http://dnd.example.com');
      } on ServerProbeException catch (e) {
        expect(e.message, isNotEmpty);
        return e.failure;
      }
      fail('Expected a ServerProbeException');
    }

    test('404 y respuestas sin forma de servidor son notAServer', () async {
      expect(
        await failureOf(ThrowingAdapter(status: 404, body: {})),
        ServerProbeFailure.notAServer,
      );
      expect(
        await failureOf(ThrowingAdapter(status: 200, body: {'hello': 1})),
        ServerProbeFailure.notAServer,
      );
    });

    test('un 5xx cuenta como servidor inaccesible', () async {
      expect(
        await failureOf(ThrowingAdapter(status: 502, body: {})),
        ServerProbeFailure.unreachable,
      );
    });

    test('tiempo de espera, DNS, certificado y conexión rechazada', () async {
      DioException make(RequestOptions o, DioExceptionType type, [Object? error]) =>
          DioException(requestOptions: o, type: type, error: error);

      expect(
        await failureOf(ThrowingAdapter(error: (o) => make(o, DioExceptionType.connectionTimeout))),
        ServerProbeFailure.timeout,
      );
      expect(
        await failureOf(
          ThrowingAdapter(
            error: (o) => make(
              o,
              DioExceptionType.connectionError,
              const SocketException("Failed host lookup: 'nope.example.com'"),
            ),
          ),
        ),
        ServerProbeFailure.dns,
      );
      expect(
        await failureOf(
          ThrowingAdapter(
            error: (o) =>
                make(o, DioExceptionType.connectionError, const HandshakeException('bad')),
          ),
        ),
        ServerProbeFailure.certificate,
      );
      expect(
        await failureOf(ThrowingAdapter(error: (o) => make(o, DioExceptionType.badCertificate))),
        ServerProbeFailure.certificate,
      );
      expect(
        await failureOf(
          ThrowingAdapter(
            error: (o) => make(
              o,
              DioExceptionType.connectionError,
              const SocketException('Connection refused'),
            ),
          ),
        ),
        ServerProbeFailure.unreachable,
      );
    });
  });
}
