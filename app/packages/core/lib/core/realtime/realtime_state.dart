import 'package:flutter/foundation.dart';

import 'realtime_hub.dart';

@immutable
class RealtimeState {
  const RealtimeState({required this.status, this.nextRetryAt, this.lastConnectedAt});

  final RealtimeStatus status;

  final DateTime? nextRetryAt;

  final DateTime? lastConnectedAt;

  RealtimeState copyWith({
    RealtimeStatus? status,
    DateTime? Function()? nextRetryAt,
    DateTime? lastConnectedAt,
  }) => RealtimeState(
    status: status ?? this.status,
    nextRetryAt: nextRetryAt == null ? this.nextRetryAt : nextRetryAt(),
    lastConnectedAt: lastConnectedAt ?? this.lastConnectedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is RealtimeState &&
      other.status == status &&
      other.nextRetryAt == nextRetryAt &&
      other.lastConnectedAt == lastConnectedAt;

  @override
  int get hashCode => Object.hash(status, nextRetryAt, lastConnectedAt);
}
