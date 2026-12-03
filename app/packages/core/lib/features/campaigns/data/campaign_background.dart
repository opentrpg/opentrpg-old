import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alerts/session_alerts.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/realtime/background_connection.dart';
import 'campaigns_controller.dart';

final campaignBackgroundProvider = Provider.autoDispose.family<bool, String>((ref, campaignId) {
  final enabled = ref.watch(alertSettingsProvider.select((s) => s.enabled));
  final signedIn = ref.watch(authControllerProvider.select((s) => s is AuthSignedIn));
  final suspended = ref.watch(realtimeSuspendedProvider);
  final name = ref.watch(
    campaignDetailControllerProvider(campaignId).select((detail) => detail.value?.name),
  );
  if (!enabled || !signedIn || suspended || name == null) return false;
  final connection = ref.read(backgroundConnectionProvider);
  final suspension = ref.read(realtimeSuspendedProvider.notifier);
  final requests = connection.disconnectRequests.listen((_) => suspension.suspend());
  unawaited(connection.start(name));
  ref.onDispose(() {
    unawaited(requests.cancel());
    unawaited(connection.stop());
  });
  return true;
});
