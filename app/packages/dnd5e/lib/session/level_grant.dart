import 'package:flutter/foundation.dart';

@immutable
class LevelGrant {
  const LevelGrant({
    required this.id,
    required this.characterId,
    this.characterName = '',
    required this.level,
    required this.grantedAt,
    this.seenAt,
    this.completedAt,
  });

  factory LevelGrant.fromJson(Map<String, dynamic> json) => LevelGrant(
    id: '${json['id'] ?? ''}',
    characterId: '${json['characterId'] ?? ''}',
    characterName: '${json['characterName'] ?? ''}',
    level: (json['level'] as num?)?.toInt() ?? 0,
    grantedAt: _date(json['grantedAt']) ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    seenAt: _date(json['seenAt']),
    completedAt: _date(json['completedAt']),
  );

  final String id;
  final String characterId;
  final String characterName;
  final int level;
  final DateTime grantedAt;
  final DateTime? seenAt;
  final DateTime? completedAt;

  static DateTime? _date(Object? value) => value is String ? DateTime.tryParse(value) : null;
}
