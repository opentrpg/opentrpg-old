import 'realtime_events.dart';

enum RealtimeStatus { offline, disconnected, connecting, connected, reconnecting }

abstract interface class RealtimeHub {
  Stream<CampaignEvent> get events;

  Stream<RealtimeStatus> get statusChanges;

  RealtimeStatus get status;

  String? get campaignId;

  Future<void> connect(String campaignId);

  Future<void> restart();

  Future<String> probe();

  Future<void> disconnect();

  Future<void> dispose();
}
