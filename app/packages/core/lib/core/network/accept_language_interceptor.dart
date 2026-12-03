import 'dart:ui';

import 'package:dio/dio.dart';

import '../../l10n/device_locale.dart';

class AcceptLanguageInterceptor extends Interceptor {
  AcceptLanguageInterceptor({Locale Function()? locale}) : _locale = locale ?? deviceLocale;

  final Locale Function() _locale;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = _locale().toLanguageTag();
    handler.next(options);
  }
}
