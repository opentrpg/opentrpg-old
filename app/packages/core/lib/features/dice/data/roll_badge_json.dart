import '../../../core/systems/roll_types.dart';

List<RollBadgeData> rollBadgesFromJson(Object? raw) => [
  if (raw is List)
    for (final b in raw)
      if (b is Map && b['key'] is String)
        (
          key: b['key'] as String,
          values: {
            if (b['values'] is Map)
              for (final MapEntry(:key, :value) in (b['values'] as Map).entries)
                if (key is String && value is num) key: value.toInt(),
          },
        ),
];
