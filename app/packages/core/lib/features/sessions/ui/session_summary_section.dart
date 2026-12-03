import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/markdown_view.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

class SessionSummarySection extends StatelessWidget {
  const SessionSummarySection({
    super.key,
    required this.campaignId,
    required this.session,
    required this.isDm,
  });

  final String campaignId;
  final Session session;
  final bool isDm;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(strings.sessionsSummary, style: theme.textTheme.titleMedium)),
            if (isDm)
              OfflineAware(
                builder: (context, canWrite) => TextButton.icon(
                  key: const Key('session-summary-edit'),
                  onPressed: !canWrite
                      ? null
                      : () => context.push(AppRoutes.sessionSummary(campaignId, session.id)),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(
                    session.hasSummary ? strings.sessionsSummaryEdit : strings.sessionsSummaryWrite,
                  ),
                ),
              ),
          ],
        ),
        if (session.hasSummary)
          MarkdownView(key: const Key('session-summary'), data: session.summaryMarkdown!)
        else
          Text(
            isDm ? strings.sessionsSummaryEmptyDm : strings.sessionsSummaryEmptyPlayer,
            key: const Key('session-summary-empty'),
            style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
          ),
      ],
    );
  }
}
