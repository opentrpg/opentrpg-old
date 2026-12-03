import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alerts/session_alerts.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/auth/session_end.dart';
import '../../../core/realtime/background_connection.dart';
import 'campaigns_controller.dart';

final backgroundLingerProvider = Provider<Duration>((ref) => const Duration(minutes: 30));

class CampaignTableOpen extends Notifier<bool> {
  CampaignTableOpen(this.campaignId);

  final String campaignId;
  Timer? _closing;

  @override
  bool build() {
    ref.onDispose(() => _closing?.cancel());
    return true;
  }

  void sessionStarted() {
    _closing?.cancel();
    _closing = null;
    state = true;
  }

  void sessionClosed() {
    if (_closing != null || !state) return;
    _closing = Timer(ref.read(backgroundLingerProvider), () {
      _closing = null;
      state = false;
    });
  }
}

final campaignTableOpenProvider = NotifierProvider.autoDispose
    .family<CampaignTableOpen, bool, String>(CampaignTableOpen.new);

final campaignBackgroundProvider = Provider.autoDispose.family<bool, String>((ref, campaignId) {
  final enabled = ref.watch(alertSettingsProvider.select((s) => s.enabled));
  final signedIn = ref.watch(authControllerProvider.select((s) => s is AuthSignedIn));
  final ended = ref.watch(sessionEndedProvider);
  final suspended = ref.watch(realtimeSuspendedProvider);
  final open = ref.watch(campaignTableOpenProvider(campaignId));
  final name = ref.watch(
    campaignDetailControllerProvider(campaignId).select((detail) => detail.value?.name),
  );
  if (!enabled || !signedIn || ended || suspended || !open || name == null) return false;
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
