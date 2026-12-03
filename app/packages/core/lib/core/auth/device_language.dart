import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final _languagePattern = RegExp(r'^[a-z]{2,3}(-[A-Z]{2})?$');

String? deviceLanguageTag(List<Locale> locales) {
  if (locales.isEmpty) return null;
  final first = locales.first;
  final country = first.countryCode;
  final full = country == null || country.isEmpty
      ? first.languageCode
      : '${first.languageCode}-$country';
  for (final tag in [full, first.languageCode]) {
    if (_languagePattern.hasMatch(tag)) return tag;
  }
  return null;
}

final deviceLanguageProvider = Provider<String?>(
  (ref) => deviceLanguageTag(PlatformDispatcher.instance.locales),
);
