import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/systems/game_system_ui.dart' show PartyHitPoints;
import 'activity_repository.dart';

/// What a notice of the DM's feed is about.
enum DmNoticeKind { roll, ability, damage, healing }

/// A notice in the DM's corner: "Karl · Ataque: Greatsword" / "18".
class DmNotice {
  const DmNotice({required this.id, required this.kind, required this.title, this.body});

  final String id;
  final DmNoticeKind kind;
  final String title;
  final String? body;
}

/// The notices shown to the DM in the bottom right corner of the desktop app:
/// the rolls and abilities the players log (`activity.logged`) and the hit
/// points the characters lose or recover (compared on `character.updated`).
/// Each notice leaves after [lifetime]; at most [maxVisible] at once.
class DmFeedController extends Notifier<List<DmNotice>> {
  static const lifetime = Duration(seconds: 8);
  static const maxVisible = 5;

  /// Last hit points seen, by campaign and character.
  final Map<String, Map<String, PartyHitPoints>> _hitPoints = {};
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

  /// `activity.logged`: fetches the entry [entryId] and shows it.
  Future<void> onActivity(String campaignId, String? entryId) async {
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
          body: e.detail,
        ),
      );
    }
  }

  /// The hit points of the party [now]: the first time they are only
  /// remembered; afterwards each change becomes a notice.
  void onHitPoints(String campaignId, Map<String, PartyHitPoints> now) {
    if (now.isEmpty) return;
    final before = _hitPoints[campaignId];
    _hitPoints[campaignId] = now;
    if (before == null) return;
    for (final MapEntry(key: id, value: hp) in now.entries) {
      final old = before[id];
      if (old == null || old.current == hp.current) continue;
      final delta = hp.current - old.current;
      _push(
        DmNotice(
          id: 'hp-${_seq++}',
          kind: delta < 0 ? DmNoticeKind.damage : DmNoticeKind.healing,
          title: hp.name,
          body: '${old.current} → ${hp.current} / ${hp.max} PG (${delta > 0 ? '+' : '−'}${delta.abs()})',
        ),
      );
    }
  }
}

final dmFeedProvider = NotifierProvider<DmFeedController, List<DmNotice>>(DmFeedController.new);
