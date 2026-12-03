import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../campaigns/ui/feedback.dart';
import '../data/models.dart';
import '../data/sessions_controllers.dart';
import 'notify_dialog.dart';
import 'session_widgets.dart';

enum _SessionAction { edit, start, markDone, cancel, reactivate, notify, delete }

class SessionActionsMenu extends ConsumerWidget {
  const SessionActionsMenu({super.key, required this.campaignId, required this.session});

  final String campaignId;
  final Session session;

  SessionController _controller(WidgetRef ref) =>
      ref.read(sessionControllerProvider(session.id).notifier);

  Future<void> _setStatus(
    BuildContext context,
    WidgetRef ref,
    SessionStatus status,
    String success,
  ) => runAction(
    context,
    () => _controller(ref).patch(SessionPatch(status: status)),
    success: success,
    describe: describeSessionError,
  );

  Future<void> _notify(BuildContext context, WidgetRef ref) async {
    final strings = context.l10n;
    final data = await showDialog<NoticeData>(
      context: context,
      builder: (_) => const NotifyDialog(),
    );
    if (data == null || !context.mounted) return;
    await runAction(
      context,
      () => _controller(ref).notify(subject: data.subject, message: data.message),
      success: strings.sessionsNoticeSent,
      describe: describeSessionError,
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final strings = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: strings.sessionsDeleteTitle,
      message: strings.sessionsDeleteMessage(session.title),
      confirmLabel: strings.sessionsDelete,
    );
    if (!confirmed || !context.mounted) return;
    final router = GoRouter.of(context);
    final done = await runAction(
      context,
      () => _controller(ref).delete(),
      success: strings.sessionsDeleted,
      describe: describeSessionError,
    );
    if (done && router.canPop()) router.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final scheduled = session.status == SessionStatus.scheduled;
    return PopupMenuButton<_SessionAction>(
      key: const Key('session-menu'),
      tooltip: strings.sessionsActionsTooltip,
      onSelected: (action) => switch (action) {
        _SessionAction.edit => context.push(AppRoutes.sessionEdit(campaignId, session.id)),
        _SessionAction.start => runAction(
          context,
          () => _controller(ref).start(),
          success: strings.sessionsStarted,
          describe: describeSessionError,
        ),
        _SessionAction.markDone => _setStatus(
          context,
          ref,
          SessionStatus.done,
          strings.sessionsMarkedDone,
        ),
        _SessionAction.cancel => _setStatus(
          context,
          ref,
          SessionStatus.cancelled,
          strings.sessionsCancelled,
        ),
        _SessionAction.reactivate => _setStatus(
          context,
          ref,
          SessionStatus.scheduled,
          strings.sessionsRescheduled,
        ),
        _SessionAction.notify => _notify(context, ref),
        _SessionAction.delete => _delete(context, ref),
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          key: const Key('session-edit'),
          value: _SessionAction.edit,
          child: Text(strings.sessionsEdit),
        ),
        if (scheduled && session.startedAt == null)
          PopupMenuItem(
            key: const Key('session-start'),
            value: _SessionAction.start,
            child: Text(strings.sessionsStart),
          ),
        if (scheduled)
          PopupMenuItem(
            key: const Key('session-mark-done'),
            value: _SessionAction.markDone,
            child: Text(strings.sessionsMarkDone),
          ),
        if (scheduled)
          PopupMenuItem(
            key: const Key('session-cancel'),
            value: _SessionAction.cancel,
            child: Text(strings.sessionsCancel),
          ),
        if (!scheduled)
          PopupMenuItem(
            key: const Key('session-reactivate'),
            value: _SessionAction.reactivate,
            child: Text(strings.sessionsReschedule),
          ),
        PopupMenuItem(
          key: const Key('session-notify'),
          value: _SessionAction.notify,
          child: Text(strings.sessionsNotify),
        ),
        PopupMenuItem(
          key: const Key('session-delete'),
          value: _SessionAction.delete,
          child: Text(strings.sessionsDelete),
        ),
      ],
    );
  }
}
