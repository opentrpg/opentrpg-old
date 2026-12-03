import 'package:flutter/foundation.dart';

import '../theme/icons.dart';

enum DeliveryKind { message, task }

@immutable
class TableDelivery {
  const TableDelivery({
    required this.key,
    required this.kind,
    required this.icon,
    required this.title,
    required this.characterId,
    required this.characterName,
    required this.sentAt,
    this.seenAt,
    this.completedAt,
  });

  final String key;
  final DeliveryKind kind;
  final AppIcons icon;
  final String title;
  final String characterId;
  final String characterName;
  final DateTime sentAt;
  final DateTime? seenAt;
  final DateTime? completedAt;
}
