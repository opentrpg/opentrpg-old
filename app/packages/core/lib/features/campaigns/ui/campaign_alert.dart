import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alerts/session_alerts.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/characters/models.dart';
import '../../characters/data/characters_controller.dart';

bool freshEvent(DateTime? happened, DateTime? at) =>
    happened == null || at == null || happened.difference(at).abs() < const Duration(seconds: 10);

void raiseShellAlert(
  WidgetRef ref,
  String campaignId,
  AlertKind kind,
  String key,
  String body, {
  bool secret = false,
  bool once = false,
  String? screen,
}) => unawaited(
  ref
      .read(sessionAlertsProvider)
      .deliver(
        SessionAlert(
          kind: kind,
          key: key,
          campaignId: campaignId,
          body: body,
          secret: secret,
          once: once,
          screen: screen,
        ),
      ),
);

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
