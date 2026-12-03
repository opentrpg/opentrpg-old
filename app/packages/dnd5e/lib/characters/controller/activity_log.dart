import 'dart:async';

import 'package:opentrpg_core/core/alerts/session_alerts.dart';
import 'package:opentrpg_core/features/activity/activity_repository.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../domain/device_l10n.dart';
import 'controller_base.dart';

mixin CharacterActivityLog on CharacterControllerBase {
  Dnd5eLocalizations get logStrings => deviceDnd5eL10n();

  void report(String title, {String? detail}) {
    final campaignId = ref.read(characterControllerProvider(id)).value?.campaignId;
    if (campaignId == null) return;
    try {
      unawaited(
        ref
            .read(activityRepositoryProvider)
            .log(
              campaignId,
              characterId: id,
              kind: ActivityKind.ability,
              title: title,
              detail: detail,
            )
            .catchError((Object _) {}),
      );
    } catch (_) {}
  }

  void cue(AlertCue cue) {
    final campaignId = ref.read(characterControllerProvider(id)).value?.campaignId;
    unawaited(ref.read(sessionAlertsProvider).playCue(cue, campaignId: campaignId));
  }
}
