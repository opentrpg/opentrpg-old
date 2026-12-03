import 'dart:ui';

import 'package:dio/dio.dart';

import '../../l10n/device_locale.dart';

String acceptLanguageHeader(List<Locale> locales) {
  final tags = <String>[];
  for (final locale in locales) {
    for (final tag in [locale.toLanguageTag(), locale.languageCode]) {
      if (tag.isNotEmpty && tag != 'und' && !tags.contains(tag)) tags.add(tag);
    }
  }
  if (tags.isEmpty) return deviceLocale().toLanguageTag();
  return [
    for (var i = 0; i < tags.length; i++)
      i == 0 ? tags[i] : '${tags[i]};q=${(10 - i).clamp(1, 9) / 10}',
  ].join(', ');
}

class AcceptLanguageInterceptor extends Interceptor {
  AcceptLanguageInterceptor({List<Locale> Function()? locales})
    : _locales = locales ?? (() => PlatformDispatcher.instance.locales);

  final List<Locale> Function() _locales;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = acceptLanguageHeader(_locales());
    handler.next(options);
  }
}
