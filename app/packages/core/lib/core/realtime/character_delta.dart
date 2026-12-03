import 'dart:convert';

import 'package:flutter/foundation.dart';

@immutable
class CharacterDelta {
  const CharacterDelta._(this.version, this.base, this.values);

  static const _fields = {
    'version',
    'base',
    'updatedAt',
    'hitPointsCurrent',
    'temporaryHitPoints',
    'resources',
  };

  static const _resourceFields = {'id', 'key', 'used'};

  static CharacterDelta? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final values = <String, Object?>{for (final e in raw.entries) '${e.key}': e.value};
    final version = values['version'];
    final base = values['base'];
    if (values.keys.any((k) => !_fields.contains(k)) ||
        version is! int ||
        base is! int ||
        version <= base ||
        !_optional<String>(values['updatedAt']) ||
        !_optional<int>(values['hitPointsCurrent']) ||
        !_optional<int>(values['temporaryHitPoints']) ||
        !_resources(values['resources'])) {
      return null;
    }
    return CharacterDelta._(version, base, Map.unmodifiable(values));
  }

  final int version;

  final int base;

  final Map<String, Object?> values;

  bool get isFull => values['updatedAt'] is String;

  bool held(Object? version) => version is int && version >= this.version;

  bool follows(Object? version) => version is int && version == base;

  static bool _optional<T>(Object? value) => value == null || value is T;

  static bool _resources(Object? value) =>
      value == null ||
      value is List &&
          value.every(
            (e) =>
                e is Map &&
                e.keys.every((k) => _resourceFields.contains(k)) &&
                e['id'] is String &&
                e['used'] is int &&
                _optional<String>(e['key']),
          );
}

abstract interface class CharacterDeltaPatch {
  Map<String, dynamic>? line(Map<String, dynamic> raw, CharacterDelta delta);

  Map<String, dynamic>? detail(Map<String, dynamic> raw, CharacterDelta delta);
}

Map<String, dynamic> copyJson(Map<String, dynamic> raw) =>
    Map<String, dynamic>.from(jsonDecode(jsonEncode(raw)) as Map);
