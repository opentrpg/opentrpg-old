import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/ui/feedback.dart';
import '../data/models.dart';
import '../data/sessions_controllers.dart';
import 'session_widgets.dart';

class SessionRsvpSection extends ConsumerStatefulWidget {
  const SessionRsvpSection({super.key, required this.session});

  final Session session;

  @override
  ConsumerState<SessionRsvpSection> createState() => _SessionRsvpSectionState();
}

class _SessionRsvpSectionState extends ConsumerState<SessionRsvpSection> {
  late final TextEditingController _comment;
  bool _busy = false;

  String get _myUserId {
    final auth = ref.read(authControllerProvider);
    return auth is AuthSignedIn ? auth.user.id : '';
  }

  @override
  void initState() {
    super.initState();
    _comment = TextEditingController(text: widget.session.commentOf(_myUserId) ?? '');
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _answer(RsvpStatus status) async {
    final strings = context.l10n;
    setState(() => _busy = true);
    await runAction(
      context,
      () => ref
          .read(sessionControllerProvider(widget.session.id).notifier)
          .rsvp(status, comment: _comment.text),
      success: strings.sessionsRsvpSaved,
      errors: {409: strings.sessionsIsCancelled},
      describe: describeSessionError,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final session = widget.session;
    final cancelled = session.status == SessionStatus.cancelled;
    final mine = session.myRsvp;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.sessionsRsvpQuestion, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            MyRsvpLabel(key: const Key('session-my-rsvp'), rsvp: mine),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final status in RsvpStatus.values)
                  ChoiceChip(
                    key: Key('rsvp-${status.apiValue.toLowerCase()}'),
                    label: Text(status.label(strings)),
                    avatar: Icon(rsvpIcon(status), size: 18),
                    selected: mine == status,
                    onSelected: cancelled || _busy ? null : (_) => _answer(status),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('rsvp-comment'),
              controller: _comment,
              enabled: !cancelled,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: strings.sessionsCommentLabel,
                helperText: strings.sessionsCommentHelper,
              ),
            ),
            if (mine != null && !cancelled)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const Key('rsvp-save-comment'),
                  onPressed: _busy ? null : () => _answer(mine),
                  child: Text(strings.sessionsCommentSave),
                ),
              ),
            if (cancelled) Text(strings.sessionsIsCancelled, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
