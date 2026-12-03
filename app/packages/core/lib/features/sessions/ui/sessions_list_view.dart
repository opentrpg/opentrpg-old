import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../data/models.dart';
import '../data/sessions_controllers.dart';
import '../domain/sessions_format.dart';
import 'session_tile.dart';

class SessionsListView extends ConsumerWidget {
  const SessionsListView({super.key, required this.campaign, required this.sessions});

  final CampaignDetail campaign;
  final List<Session> sessions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final now = ref.watch(sessionsClockProvider)();
    final split = splitSessions(sessions, now);
    final theme = Theme.of(context);

    Widget header(String text, Key key) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(text, key: key, style: theme.textTheme.titleMedium),
    );

    Widget empty(String text) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        header(strings.sessionsUpcoming, const Key('sessions-upcoming-header')),
        if (split.upcoming.isEmpty)
          empty(strings.sessionsNoneUpcoming)
        else
          for (final s in split.upcoming) SessionTile(campaignId: campaign.id, session: s),
        header(strings.sessionsPast, const Key('sessions-past-header')),
        if (split.past.isEmpty)
          empty(strings.sessionsNonePast)
        else
          for (final s in split.past) SessionTile(campaignId: campaign.id, session: s),
      ],
    );
  }
}
