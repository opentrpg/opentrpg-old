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

    expect(adapter.requests.single.headers['Accept-Language'], deviceLocale().toLanguageTag());
  });

  test('the interceptor sends the locale it is given', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://opentrpg.example.com'))
      ..httpClientAdapter = adapter
      ..interceptors.add(AcceptLanguageInterceptor(locale: () => const Locale('es')));

    await dio.get<Object?>('/api/ping');

    expect(adapter.requests.single.headers['Accept-Language'], 'es');
  });
}
