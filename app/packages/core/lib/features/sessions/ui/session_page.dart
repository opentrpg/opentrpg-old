import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/stale_data.dart';
import '../../../core/ui/markdown_view.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../data/sessions_controllers.dart';
import '../data/sessions_repository.dart';
import 'session_actions_menu.dart';
import 'session_header.dart';
import 'session_reminders_section.dart';
import 'session_responses_section.dart';
import 'session_rsvp_section.dart';
import 'session_summary_section.dart';
import 'session_widgets.dart';

class SessionPage extends ConsumerWidget {
  const SessionPage({super.key, required this.campaignId, required this.sessionId});

  final String campaignId;
  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final session = ref.watch(sessionControllerProvider(sessionId));
    final campaign = ref.watch(campaignDetailControllerProvider(campaignId)).value;
    final isDm = campaign?.myRole.isAtLeastDm ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          session.hasValue && session.requireValue.number > 0
              ? strings.sessionsNumber(session.requireValue.number)
              : strings.sessionsTitle,
        ),
        actions: [
          if (isDm && session.hasValue)
            SessionActionsMenu(campaignId: campaignId, session: session.requireValue),
        ],
      ),
      body: OfflineBannerLayout(
        scopes: [staleTree(SessionsRepository.sessionPath(sessionId))],
        child: session.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => SessionErrorView(
            error: error,
            onRetry: () => ref.invalidate(sessionControllerProvider(sessionId)),
          ),
          data: (s) => RefreshIndicator(
            onRefresh: () async => ref.invalidate(sessionControllerProvider(sessionId)),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SessionHeader(session: s),
                if (s.notes != null) ...[
                  const SizedBox(height: 16),
                  Text(strings.sessionsNotes, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  MarkdownView(key: const Key('session-notes'), data: s.notes!),
                ],
                const SizedBox(height: 16),
                SessionRsvpSection(session: s),
                const SizedBox(height: 16),
                SessionResponsesSection(session: s, members: campaign?.members ?? const []),
                if (isDm && s.reminders != null) ...[
                  const SizedBox(height: 16),
                  SessionRemindersSection(session: s),
                ],
                const SizedBox(height: 16),
                SessionSummarySection(campaignId: campaignId, session: s, isDm: isDm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
