import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/systems/game_system_ui.dart';
import '../dice/domain/roll_detail.dart';
import 'activity_repository.dart';

enum DmNoticeKind { roll, ability, damage, healing }

class DmNotice {
  const DmNotice({required this.id, required this.kind, required this.title, this.body});

  final String id;
  final DmNoticeKind kind;
  final String title;
  final String? body;
}

class DmFeedController extends Notifier<List<DmNotice>> {
  static const lifetime = Duration(seconds: 8);
  static const maxVisible = 5;

  final Map<String, Map<String, PartyMeter>> _meters = {};
  final Set<String> _shownEntries = {};
  final Map<String, Timer> _timers = {};
  var _seq = 0;

  @override
  List<DmNotice> build() {
    ref.onDispose(() {
      for (final t in _timers.values) {
        t.cancel();
      }
    });
    return const [];
  }

  void _push(DmNotice notice) {
    final next = [...state, notice];
    for (final old in next.take((next.length - maxVisible).clamp(0, next.length)).toList()) {
      _timers.remove(old.id)?.cancel();
    }
    state = next.length > maxVisible ? next.sublist(next.length - maxVisible) : next;
    _timers[notice.id] = Timer(lifetime, () => dismiss(notice.id));
  }

  void dismiss(String id) {
    _timers.remove(id)?.cancel();
    state = [
      for (final n in state)
        if (n.id != id) n,
    ];
  }

  Future<void> onActivity(String campaignId, String? entryId, List<RollOutcome> outcomes) async {
    final List<ActivityEntry> entries;
    try {
      entries = await ref.read(activityRepositoryProvider).list(campaignId);
    } on Object {
      return;
    }
    for (final e in entries.reversed) {
      if (entryId != null && e.id != entryId) continue;
      if (!_shownEntries.add(e.id)) continue;
      final who = e.characterName;
      _push(
        DmNotice(
          id: 'a-${e.id}',
          kind: e.kind == ActivityKind.roll ? DmNoticeKind.roll : DmNoticeKind.ability,
          title: who == null ? e.title : '$who · ${e.title}',
          body: e.kind == ActivityKind.roll
              ? RollDetail.parse(e.detail, outcomes).describeWithTotal()
              : e.detail,
        ),
      );
    }
  }

  void onMeters(String campaignId, Map<String, PartyMeter> now, GameSystemUi system) {
    if (now.isEmpty) return;
    final before = _meters[campaignId];
    _meters[campaignId] = now;
    if (before == null) return;
    for (final MapEntry(key: id, value: meter) in now.entries) {
      final old = before[id];
      if (old == null || old.current == meter.current) continue;
      final delta = meter.current - old.current;
      _push(
        DmNotice(
          id: 'hp-${_seq++}',
          kind: (delta > 0) == meter.higherIsBetter ? DmNoticeKind.healing : DmNoticeKind.damage,
          title: meter.name,
          body: system.formatMeterChange(old.current, meter.current, meter.max),
        ),
      );
    }
  }
}

final dmFeedProvider = NotifierProvider<DmFeedController, List<DmNotice>>(DmFeedController.new);
