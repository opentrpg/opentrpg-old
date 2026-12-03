import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import '../data/sessions_controllers.dart';
import 'session_widgets.dart';

class SessionTile extends ConsumerWidget {
  const SessionTile({super.key, required this.campaignId, required this.session});

  final String campaignId;
  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = session;
    final ended = s.hasEnded(ref.watch(sessionsClockProvider)());
    return Card(
      key: Key('session-tile-${s.id}'),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(AppRoutes.session(campaignId, s.id)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      sessionHeading(s.number, s.title, context.l10n),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  SessionStatusBadge(status: s.status),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                sessionWhen(s, Localizations.localeOf(context)),
                key: Key('session-when-${s.id}'),
              ),
              if (s.location != null)
                Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 16),
                    const SizedBox(width: 4),
                    Expanded(child: Text(s.location!)),
                  ],
                ),
              if (!ended) ...[
                const SizedBox(height: 6),
                RsvpCountChips(key: Key('session-counts-${s.id}'), counts: s.counts),
                const SizedBox(height: 4),
              ],
              if (!ended && s.status != SessionStatus.cancelled)
                KeyedSubtree(
                  key: Key('session-my-rsvp-${s.id}'),
                  child: MyRsvpLabel(rsvp: s.myRsvp),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
