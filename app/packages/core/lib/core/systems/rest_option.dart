import 'package:flutter/foundation.dart';

import '../theme/icons.dart';

@immutable
class RestOption {
  const RestOption({required this.key, required this.label, required this.icon});

  final String key;
  final String label;
  final AppIcons icon;
}

RestOption? restOptionOf(List<RestOption> options, String key) {
  for (final option in options) {
    if (option.key == key) return option;
  }
  return null;
}
