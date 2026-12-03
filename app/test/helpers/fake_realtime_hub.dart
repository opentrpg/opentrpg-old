import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/core/realtime/realtime_hub.dart';
import 'package:opentrpg_core/core/realtime/realtime_provider.dart';

class FakeRealtimeHub implements RealtimeHub {
  FakeRealtimeHub({this.failConnect = false});

  bool failConnect;

  String probeTransport = 'WebSockets';
  Object? probeError;
  int probes = 0;

  final List<String> connects = [];
  int disconnects = 0;

  final List<String?> restarts = [];

  final _events = StreamController<CampaignEvent>.broadcast();
  final _statuses = StreamController<RealtimeStatus>.broadcast();
  RealtimeStatus _status = RealtimeStatus.disconnected;
  String? _campaignId;

  @override
  Stream<CampaignEvent> get events => _events.stream;

  @override
  Stream<RealtimeStatus> get statusChanges => _statuses.stream;

  @override
  RealtimeStatus get status => _status;

  @override
  String? get campaignId => _campaignId;

  @override
  Future<void> connect(String campaignId) async {
    connects.add(campaignId);
    _campaignId = campaignId;
    if (failConnect) {
      setStatus(RealtimeStatus.disconnected);
      throw StateError('Fake connection failure');
    }
    setStatus(RealtimeStatus.connected);
  }

  @override
  Future<void> restart() async {
    restarts.add(_campaignId);
    final campaignId = _campaignId;
    if (campaignId == null) return;
    setStatus(RealtimeStatus.connecting);
    if (failConnect) {
      setStatus(RealtimeStatus.disconnected);
      throw StateError('Fake connection failure');
    }
    setStatus(RealtimeStatus.connected);
  }

  @override
  Future<String> probe() async {
    probes++;
    final error = probeError;
    if (error != null) throw error;
    return probeTransport;
  }

  @override
  Future<void> disconnect() async {
    disconnects++;
    _campaignId = null;
    setStatus(RealtimeStatus.disconnected);
  }

  @override
  Future<void> dispose() async {
    await _events.close();
    await _statuses.close();
  }

  void setStatus(RealtimeStatus status) {
    if (status == _status) return;
    _status = status;
    _statuses.add(status);
  }

  void emit(CampaignEvent event) => _events.add(event);

  void emitJson(Map<String, Object?> json) => emit(CampaignEvent.fromJson(json));
}

Override fakeRealtimeOverride([FakeRealtimeHub? hub]) =>
    realtimeHubProvider.overrideWithValue(hub ?? FakeRealtimeHub());
