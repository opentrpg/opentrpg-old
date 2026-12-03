import 'package:opentrpg_core/core/catalog/catalog_models.dart' show Page;
import 'package:opentrpg_core/features/sessions/data/models.dart';
import 'package:opentrpg_core/features/sessions/data/sessions_repository.dart';

import 'fakes.dart';
import 'session_builders.dart';

abstract class FakeSessionsBase implements SessionsRepository {
  FakeSessionsBase({
    List<Session> sessions = const [],
    this.isDm = false,
    this.currentUserId = 'u1',
    DateTime? now,
  }) : sessions = [...sessions],
       now = now ?? sessionsTestNow;

  final List<Session> sessions;
  final bool isDm;
  final String currentUserId;
  final DateTime now;
  Object? error;

  void failIfSet() {
    if (error != null) throw error!;
  }

  int indexOf(String id) {
    final i = sessions.indexWhere((s) => s.id == id);
    if (i < 0) throw dioError(404);
    return i;
  }

  Session view(Session s) => cloneSession(s, reminders: isDm ? s.reminders ?? const [] : null);

  @override
  Future<List<Session>> list(
    String campaignId, {
    DateTime? from,
    DateTime? to,
    bool includePast = true,
  }) async {
    failIfSet();
    final result = sessions.where((s) => s.campaignId == campaignId).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return [for (final s in result) view(s)];
  }

  @override
  Future<Session> get(String id) async {
    failIfSet();
    return view(sessions[indexOf(id)]);
  }

  @override
  Future<Page<SessionSummary>> journal(
    String campaignId, {
    int page = 1,
    int pageSize = 100,
  }) async {
    failIfSet();
    final all =
        sessions
            .where(
              (s) =>
                  s.campaignId == campaignId &&
                  s.hasSummary &&
                  (isDm || s.status != SessionStatus.cancelled),
            )
            .toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final items = all.skip((page - 1) * pageSize).take(pageSize).toList();
    return Page(
      items: [
        for (final s in items)
          SessionSummary(
            id: s.id,
            number: s.number,
            title: s.title,
            startsAt: s.startsAt,
            startsAtLocal: s.startsAtLocal,
            status: s.status,
            summaryMarkdown: s.summaryMarkdown!,
            summaryUpdatedAt: s.summaryUpdatedAt,
          ),
      ],
      total: all.length,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<List<Session>> mySessions({DateTime? from, DateTime? to}) async {
    failIfSet();
    return [
      for (final s in sessions)
        if (s.status == SessionStatus.scheduled && !s.hasEnded(now)) view(s),
    ];
  }
}
