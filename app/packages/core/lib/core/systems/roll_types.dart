import 'package:flutter/widgets.dart';

const plainRollKind = 'check';

enum RollTone { success, failure }

typedef RollBadgeData = ({String key, Map<String, int> values});

@immutable
class RollOutcome {
  const RollOutcome({required this.key, required this.tone, required this.label});

  final String key;
  final RollTone tone;
  final String label;
}

@immutable
class RollBadge {
  const RollBadge({
    required this.key,
    required this.label,
    this.tone,
    this.icon,
    this.values = const {},
  });

  final String key;
  final String label;
  final RollTone? tone;
  final IconData? icon;
  final Map<String, int> values;

  RollBadgeData get data => (key: key, values: values);
}
