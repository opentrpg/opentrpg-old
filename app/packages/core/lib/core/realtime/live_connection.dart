import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'realtime_hub.dart';
import 'realtime_hub_provider.dart';

@immutable
class LiveConnection {
  const LiveConnection({required this.status, this.campaignId, this.lastConnectedAt});

  final RealtimeStatus status;

  final String? campaignId;

  final DateTime? lastConnectedAt;

  @override
  bool operator ==(Object other) =>
      other is LiveConnection &&
      other.status == status &&
      other.campaignId == campaignId &&
      other.lastConnectedAt == lastConnectedAt;

  @override
  int get hashCode => Object.hash(status, campaignId, lastConnectedAt);
}

class LiveConnectionTracker extends Notifier<LiveConnection> {
  LiveConnectionTracker({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  @override
  LiveConnection build() {
    final hub = ref.watch(realtimeHubProvider);
    final statuses = hub.statusChanges.listen((_) => state = _read(hub, state.lastConnectedAt));
    ref.onDispose(() => unawaited(statuses.cancel()));
    return _read(hub, null);
  }

  LiveConnection _read(RealtimeHub hub, DateTime? lastConnectedAt) {
    final connected = hub.status == RealtimeStatus.connected;
    return LiveConnection(
      status: hub.status,
      campaignId: hub.campaignId,
      lastConnectedAt: connected ? _now() : lastConnectedAt,
    );
  }
}

final liveConnectionProvider = NotifierProvider<LiveConnectionTracker, LiveConnection>(
  LiveConnectionTracker.new,
);
