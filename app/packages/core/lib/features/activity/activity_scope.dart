import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'activity_repository.dart';

/// The character whose sheet is open below: the rolls made there are logged
/// for the DMs as that character's ([reportActivity]).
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

/// Logs a roll or an ability for the DMs, in the background: a failure (offline,
/// an older server) is ignored, the table goes on.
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
  } on Object {
    // No server to tell (tests, a broken configuration): the table goes on.
  }
}

/// [logActivity] for the character of the [ActivityScope] above [context];
/// nothing outside a character sheet.
void reportActivity(BuildContext context, {required ActivityKind kind, required String title, String? detail}) {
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
