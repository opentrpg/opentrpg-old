import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alerts/session_alerts.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/characters/models.dart';
import '../../characters/data/characters_controller.dart';
import '../data/campaigns_controller.dart';

void raiseCampaignAlert(
  WidgetRef ref, {
  required String campaignId,
  required String fallbackTitle,
  required AlertKind kind,
  required String key,
  required String body,
  AlertCue? cue,
  bool secret = false,
}) {
  final title = ref.read(campaignDetailControllerProvider(campaignId)).value?.name ?? fallbackTitle;
  final alert = SessionAlert(
    kind: kind,
    key: key,
    campaignId: campaignId,
    title: title,
    body: body,
    cue: cue,
    secret: secret,
  );
  unawaited(ref.read(sessionAlertsProvider).deliver(alert));
}

Future<CharacterDetail?> ownCampaignCharacter(
  WidgetRef ref,
  String campaignId,
  String characterId,
) async {
  final auth = ref.read(authControllerProvider);
  final myUserId = auth is AuthSignedIn ? auth.user.id : null;
  if (myUserId == null) return null;
  final known = ref.read(campaignCharactersControllerProvider(campaignId)).value;
  if (known != null &&
      !known.any(
        (c) => c.id.toLowerCase() == characterId.toLowerCase() && c.ownerUserId == myUserId,
      )) {
    return null;
  }
  try {
    final character = await ref.read(characterControllerProvider(characterId).future);
    return character.ownerUserId == myUserId ? character : null;
  } catch (_) {
    return null;
  }
}
