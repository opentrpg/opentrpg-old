import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:opentrpg_core/features/sessions/data/models.dart';
import 'package:opentrpg_core/features/sessions/data/sessions_repository.dart';

import 'fake_sessions_base.dart';
import 'fakes.dart';
import 'session_builders.dart';

export 'session_builders.dart';

class FakeSessionsRepository extends FakeSessionsBase {
  FakeSessionsRepository({super.sessions, super.isDm, super.currentUserId, super.now});

  final List<({String id, RsvpStatus status, String? comment})> rsvpCalls = [];
  final List<({String id, String markdown})> summaryCalls = [];
  final List<({String id, SessionPatch patch})> patches = [];
  final List<({String id, String subject, String message})> notices = [];
  final List<SessionDraft> created = [];
  final List<String> deleted = [];
  final List<String> starts = [];

  @override
  Future<Session> create(String campaignId, SessionDraft draft) async {
    failIfSet();
    created.add(draft);
    final made = makeSession(
      id: 'new${created.length}',
      number: sessions.length + 1,
      title: draft.title,
      startsAt: draft.startsAt,
      campaignId: campaignId,
      location: draft.location,
      notes: draft.notes,
      durationMinutes: draft.durationMinutes,
    );
    sessions.add(made);
    return view(made);
  }

  @override
  Future<Session> patch(String id, SessionPatch patch) async {
    failIfSet();
    patches.add((id: id, patch: patch));
    final i = indexOf(id);
    final s = sessions[i];
    final updated = makeSession(
      id: s.id,
      number: s.number,
      title: patch.title ?? s.title,
      startsAt: patch.startsAt ?? s.startsAt,
      status: patch.status ?? s.status,
      campaignId: s.campaignId,
      campaignName: s.campaignName,
      location: patch.location == null ? s.location : patch.location!.value,
      notes: patch.notes == null ? s.notes : patch.notes!.value,
      summary: s.summaryMarkdown,
      durationMinutes: patch.durationMinutes == null
          ? s.durationMinutes
          : patch.durationMinutes!.value,
      myRsvp: s.myRsvp,
      rsvps: s.rsvps,
      counts: s.counts,
      reminders: s.reminders,
    );
    sessions[i] = updated;
    return view(updated);
  }

  @override
  Future<Session> start(String id) async {
    failIfSet();
    starts.add(id);
    final i = indexOf(id);
    sessions[i] = cloneSession(sessions[i], reminders: sessions[i].reminders, startedAt: now);
    return view(sessions[i]);
  }

  @override
  Future<void> delete(String id) async {
    failIfSet();
    sessions.removeAt(indexOf(id));
    deleted.add(id);
  }

  @override
  Future<Session> rsvp(String id, RsvpStatus status, {String? comment}) async {
    failIfSet();
    rsvpCalls.add((id: id, status: status, comment: comment));
    final i = indexOf(id);
    final s = sessions[i];
    if (s.status == SessionStatus.cancelled) throw dioError(409);
    final rsvps = [
      for (final r in s.rsvps)
        if (r.userId != currentUserId) r,
      SessionRsvp(
        userId: currentUserId,
        displayName: 'Usuario Demo',
        status: status,
        comment: comment == null || comment.trim().isEmpty ? null : comment.trim(),
      ),
    ];
    int count(RsvpStatus x) => rsvps.where((r) => r.status == x).length;
    final updated = cloneSession(
      s,
      myRsvp: status,
      rsvps: rsvps,
      counts: RsvpCounts(
        yes: count(RsvpStatus.yes),
        no: count(RsvpStatus.no),
        maybe: count(RsvpStatus.maybe),
        pending: (s.counts.yes + s.counts.no + s.counts.maybe + s.counts.pending) - rsvps.length,
      ),
      reminders: s.reminders,
    );
    sessions[i] = updated;
    return view(updated);
  }

  @override
  Future<void> notify(String id, {required String subject, required String message}) async {
    failIfSet();
    notices.add((id: id, subject: subject, message: message));
  }

  @override
  Future<Session> setSummary(String id, String summaryMarkdown) async {
    failIfSet();
    summaryCalls.add((id: id, markdown: summaryMarkdown));
    final i = indexOf(id);
    final s = sessions[i];
    final blank = summaryMarkdown.trim().isEmpty;
    final updated = makeSession(
      id: s.id,
      number: s.number,
      title: s.title,
      startsAt: s.startsAt,
      status: s.status,
      campaignId: s.campaignId,
      campaignName: s.campaignName,
      location: s.location,
      notes: s.notes,
      summary: blank ? null : summaryMarkdown,
      durationMinutes: s.durationMinutes,
      myRsvp: s.myRsvp,
      rsvps: s.rsvps,
      counts: s.counts,
      reminders: s.reminders,
    );
    sessions[i] = updated;
    return view(updated);
  }
}

Override sessionsOverride(FakeSessionsRepository repository) =>
    sessionsRepositoryProvider.overrideWithValue(repository);
