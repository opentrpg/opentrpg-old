import 'realtime_events.dart';

class EventSequence {
  String? campaignId;
  int? last;
  final Set<int> _outside = {};

  void follow(String id) {
    if (campaignId == id) return;
    campaignId = id;
    last = null;
    _outside.clear();
  }

  void joined(Object? current) {
    final known = last;
    if (current is num && (known == null || current > known)) last = current.toInt();
  }

  List<CampaignEvent> receive(Map<Object?, Object?> raw) {
    final event = CampaignEvent.fromJson(raw);
    final fields = {for (final e in raw.entries) '${e.key}'.toLowerCase(): e.value};
    final seq = _number(fields['seq']);
    final prev = _number(fields['prev']);
    final followed = campaignId;
    if (seq == null || followed == null || !event.isFor(followed)) return [event];
    if (event is SyncGap) {
      last = seq;
      return [event];
    }
    final known = last;
    if (known != null && seq <= known) return const [];
    if (prev == null) return _outside.add(seq) ? [event] : const [];
    last = seq;
    final fresh = [if (!_outside.contains(seq)) event];
    _outside.removeWhere((s) => s <= seq);
    if (known == null || prev == known) return fresh;
    return [...fresh, SyncGap(campaignId: event.campaignId, at: event.at)];
  }

  static int? _number(Object? value) => value is num ? value.toInt() : null;
}
