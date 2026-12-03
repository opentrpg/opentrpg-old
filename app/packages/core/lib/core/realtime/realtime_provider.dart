import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../alerts/session_alerts.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_state.dart';
import '../auth/session_end.dart';
import '../network/connectivity.dart';
import 'background_connection.dart';
import 'campaign_refresher.dart';
import 'live_connection.dart';
import 'realtime_events.dart';
import 'realtime_hub.dart';
import 'realtime_hub_provider.dart';
import 'realtime_state.dart';

export 'background_connection.dart';
export 'live_connection.dart';
export 'realtime_hub_provider.dart';
export 'realtime_state.dart';

class _Connection {
  _Connection(this.hub);

  final RealtimeHub hub;
  bool alive = true;
  int attempt = 0;
  Timer? retry;
}

class CampaignRealtime extends Notifier<RealtimeState> {
  CampaignRealtime(this.campaignId);

  final String campaignId;

  _Connection? _link;
  bool _mapsStale = false;
  bool _joined = false;
  bool _missedBeforeJoin = false;

  CampaignRefresher get _refresher => CampaignRefresher(ref, campaignId);

  static const retryDelays = [
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(seconds: 30),
    Duration(seconds: 60),
  ];

  @override
  RealtimeState build() {
    final hasNetwork = ref.watch(connectivityProvider.select((s) => s.hasNetwork));
    final signedIn = ref.watch(authControllerProvider.select((s) => s is AuthSignedIn));
    final suspended = ref.watch(realtimeSuspendedProvider);
    final ended = ref.watch(sessionEndedProvider);
    ref.read(liveConnectionProvider);
    _link = null;
    if (!hasNetwork || !signedIn || suspended || ended) {
      return const RealtimeState(status: RealtimeStatus.offline);
    }

    final link = _Connection(ref.watch(realtimeHubProvider));
    _link = link;
    final events = link.hub.events.listen((event) => _onEvent(link, event));
    final statuses = link.hub.statusChanges.listen((status) => _onStatus(link, status));
    final lifecycle = AppLifecycleListener(onResume: _refreshStaleMaps);
    ref.onDispose(() {
      lifecycle.dispose();
      link.alive = false;
      link.retry?.cancel();
      unawaited(events.cancel());
      unawaited(statuses.cancel());
      if (link.hub.campaignId == campaignId) unawaited(link.hub.disconnect());
    });
    ref.listen(
      connectivityProvider.select((s) => s.networkGeneration),
      (_, _) => unawaited(_restart(link)),
    );
    unawaited(_connect(link));
    return const RealtimeState(status: RealtimeStatus.connecting);
  }

  Future<void> _restart(_Connection link) async {
    if (!link.alive) return;
    link.retry?.cancel();
    link.retry = null;
    link.attempt = 0;
    state = state.copyWith(status: RealtimeStatus.connecting, nextRetryAt: () => null);
    try {
      await link.hub.restart();
    } catch (_) {
      _failed(link);
      return;
    }
    _adopt(link);
  }

  Future<void> retryNow() async {
    final link = _link;
    if (link == null || !link.alive || state.status == RealtimeStatus.connected) return;
    link.retry?.cancel();
    link.retry = null;
    link.attempt = 0;
    state = state.copyWith(status: RealtimeStatus.connecting, nextRetryAt: () => null);
    await _connect(link);
  }

  Future<void> _connect(_Connection link) async {
    try {
      await link.hub.connect(campaignId);
    } catch (_) {
      _failed(link);
      return;
    }
    _adopt(link);
  }

  void _failed(_Connection link) {
    if (!link.alive) return;
    _missedBeforeJoin = true;
    if (link.hub.status == RealtimeStatus.connected) return _adopt(link);
    state = state.copyWith(status: RealtimeStatus.disconnected);
    _scheduleRetry(link);
  }

  void _adopt(_Connection link) {
    final live = link.hub.status;
    if (live != state.status) _onStatus(link, live);
  }

  void _scheduleRetry(_Connection link) {
    if (!link.alive || (link.retry?.isActive ?? false)) return;
    final delay = retryDelays[link.attempt.clamp(0, retryDelays.length - 1)];
    link.attempt++;
    state = state.copyWith(nextRetryAt: () => DateTime.now().add(delay));
    link.retry = Timer(delay, () {
      link.retry = null;
      if (!link.alive) return;
      state = state.copyWith(status: RealtimeStatus.connecting, nextRetryAt: () => null);
      unawaited(_connect(link));
    });
  }

  void _onStatus(_Connection link, RealtimeStatus status) {
    if (!link.alive || link.hub.campaignId != campaignId) return;
    var next = state.copyWith(status: status);
    switch (status) {
      case RealtimeStatus.connected:
        link.retry?.cancel();
        link.retry = null;
        link.attempt = 0;
        if (_joined) ref.read(sessionAlertsProvider).catchUp();
        if (!_joined && _missedBeforeJoin) _refresher.refreshAll();
        _joined = true;
        next = next.copyWith(nextRetryAt: () => null, lastConnectedAt: DateTime.now());
      case RealtimeStatus.disconnected:
        _missedBeforeJoin = !_joined;
        state = next;
        _scheduleRetry(link);
        return;
      case RealtimeStatus.offline || RealtimeStatus.connecting || RealtimeStatus.reconnecting:
        break;
    }
    state = next;
  }

  void _onEvent(_Connection link, CampaignEvent event) {
    if (!link.alive || !event.isFor(campaignId)) return;
    if ((event is MapUpdated || event is MapFogUpdated) && !ref.read(appInForegroundProvider)()) {
      _mapsStale = true;
      return;
    }
    _refresher.handle(event);
  }

  void _refreshStaleMaps() {
    if (!_mapsStale) return;
    _mapsStale = false;
    _refresher.refreshMaps();
  }
}

final campaignRealtimeProvider = NotifierProvider.autoDispose
    .family<CampaignRealtime, RealtimeState, String>(CampaignRealtime.new);
