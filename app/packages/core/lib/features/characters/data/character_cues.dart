import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alerts/session_alerts.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/characters/models.dart';
import '../../../core/network/local_writes.dart';
import '../../../core/realtime/character_delta.dart';
import '../../../core/systems/system_registry.dart';

void cueCharacterChange(
  Ref ref,
  String campaignId,
  CharacterDetail? before,
  CharacterDetail? after,
  CharacterDelta delta,
) {
  if (before == null || after == null || identical(before, after)) return;
  if (delta.held(before.raw['version'])) return;
  final auth = ref.read(authControllerProvider);
  if (auth is! AuthSignedIn || before.ownerUserId != auth.user.id) return;
  if (ref.read(localWritesProvider).recent(before.id)) return;
  final cue = ref.read(campaignSystemUiProvider(campaignId)).changeCue(before, after);
  if (cue == null) return;
  unawaited(ref.read(sessionAlertsProvider).playCue(cue, campaignId: campaignId, burst: true));
}
