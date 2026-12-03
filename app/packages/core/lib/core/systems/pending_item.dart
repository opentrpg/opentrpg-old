import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/icons.dart';

typedef PendingOpen = Future<void> Function(BuildContext context, WidgetRef ref);

@immutable
class PendingItem {
  const PendingItem({
    required this.key,
    required this.kind,
    required this.icon,
    required this.title,
    required this.characterId,
    this.characterName = '',
    this.detail,
    this.step,
    this.steps,
    this.route,
    this.open,
  }) : assert(route != null || open != null);

  final String key;

  final String kind;
  final AppIcons icon;
  final String title;
  final String characterId;
  final String characterName;

  final String? detail;
  final int? step;
  final int? steps;

  final String? route;
  final PendingOpen? open;

  bool get hasProgress => step != null && steps != null && steps! > 0;
}

abstract final class PendingKinds {
  static const message = 'message';
}
