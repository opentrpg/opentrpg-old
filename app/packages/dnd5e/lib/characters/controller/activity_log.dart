import 'dart:async';

import 'package:opentrpg_core/features/activity/activity_repository.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../domain/device_l10n.dart';
import 'controller_base.dart';

mixin CharacterActivityLog on CharacterControllerBase {
  Dnd5eLocalizations get logStrings => deviceDnd5eL10n();

  String actionTitle(String action) => switch (action) {
    'rage' => logStrings.characterActivityRage,
    'lay-on-hands' => logStrings.characterActivityLayOnHands,
    'arcane-recovery' => logStrings.characterActivityArcaneRecovery,
    'natural-recovery' => logStrings.characterActivityNaturalRecovery,
    _ => action.replaceAll('-', ' '),
  };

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
}
