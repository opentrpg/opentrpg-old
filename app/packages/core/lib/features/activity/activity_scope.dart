import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'activity_repository.dart';

class ActivityScope extends InheritedWidget {
  const ActivityScope({
    super.key,
    required this.campaignId,
    required this.characterId,
    required super.child,
  });

  final String campaignId;
  final String characterId;

  static ActivityScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ActivityScope>();

  @override
  bool updateShouldNotify(ActivityScope oldWidget) =>
      campaignId != oldWidget.campaignId || characterId != oldWidget.characterId;
}

void logActivity(
  ProviderContainer container, {
  required String campaignId,
  String? characterId,
  required ActivityKind kind,
  required String title,
  String? detail,
}) {
  try {
    unawaited(
      container
          .read(activityRepositoryProvider)
          .log(campaignId, characterId: characterId, kind: kind, title: title, detail: detail)
          .catchError((Object _) {}),
    );
    // ignore: empty_catches
  } on Object {}
}

void reportActivity(
  BuildContext context, {
  required ActivityKind kind,
  required String title,
  String? detail,
}) {
  final scope = context.getInheritedWidgetOfExactType<ActivityScope>();
  if (scope == null) return;
  logActivity(
    ProviderScope.containerOf(context, listen: false),
    campaignId: scope.campaignId,
    characterId: scope.characterId,
    kind: kind,
    title: title,
    detail: detail,
  );
}
