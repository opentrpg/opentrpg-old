import 'dart:typed_data';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/accept_language_interceptor.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('the device language falls back to English when unsupported', () {
    expect(deviceLocale(const Locale('es', 'AR')), const Locale('es'));
    expect(deviceLocale(const Locale('fr', 'FR')), const Locale('en'));
  });

  test('every request carries the language of the device', () async {
    final adapter = _RecordingAdapter();
    final client = ApiClient(
      baseUrl: 'https://opentrpg.example.com',
      adapterFactory: () => adapter,
    );

    await client.dio.get<Object?>('/api/ping');

    expect(
      adapter.requests.single.headers['Accept-Language'],
      acceptLanguageHeader(PlatformDispatcher.instance.locales),
    );
  });

  test('the header lists every device language in order with q-values', () {
    expect(
      acceptLanguageHeader(const [Locale('es', 'AR'), Locale('en')]),
      'es-AR, es;q=0.9, en;q=0.8',
    );
    expect(
      acceptLanguageHeader(const [Locale('pt', 'BR'), Locale('es', 'ES'), Locale('pt')]),
      'pt-BR, pt;q=0.9, es-ES;q=0.8, es;q=0.7',
    );
    expect(acceptLanguageHeader(const []), deviceLocale().toLanguageTag());
  });

  test('the interceptor sends the locales it is given', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://opentrpg.example.com'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        AcceptLanguageInterceptor(locales: () => const [Locale('es', 'AR'), Locale('en', 'US')]),
      );

    await dio.get<Object?>('/api/ping');

    expect(
      adapter.requests.single.headers['Accept-Language'],
      'es-AR, es;q=0.9, en-US;q=0.8, en;q=0.7',
    );
  });
}
