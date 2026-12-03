import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../data/models.dart';
import 'session_widgets.dart';

class SessionResponsesSection extends StatelessWidget {
  const SessionResponsesSection({super.key, required this.session, required this.members});

  final Session session;
  final List<Member> members;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final answered = {for (final r in session.rsvps) r.userId};
    final pending = [
      for (final m in members)
        if (!answered.contains(m.userId)) m,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.sessionsResponses, style: theme.textTheme.titleMedium),
        const SizedBox(height: 6),
        RsvpCountChips(counts: session.counts, showPending: true),
        const SizedBox(height: 4),
        for (final r in session.rsvps)
          ListTile(
            key: Key('response-${r.userId}'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(rsvpIcon(r.status), color: rsvpColor(context, r.status)),
            title: Text(r.displayName),
            subtitle: r.comment == null ? null : Text(r.comment!),
            trailing: Text(r.status.label(strings)),
          ),
        for (final m in pending)
          ListTile(
            key: Key('pending-${m.userId}'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.hourglass_empty),
            title: Text(m.displayName),
            trailing: Text(strings.sessionsMemberPending),
          ),
      ],
    );
  }
}
