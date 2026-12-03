import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/markdown_view.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import '../domain/journal_entries.dart';
import '../domain/sessions_format.dart';
import 'session_widgets.dart';

class JournalEntryTile extends StatelessWidget {
  const JournalEntryTile({
    super.key,
    required this.campaignId,
    required this.entry,
    required this.isDm,
    required this.expanded,
    required this.onToggle,
  });

  final String campaignId;
  final JournalEntry entry;
  final bool isDm;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final heading =
        '${sessionHeading(entry.number, entry.title, strings)} · ${formatDate(entry.localStart, Localizations.localeOf(context))}';
    return Card(
      key: Key('journal-entry-${entry.id}'),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            key: Key('journal-toggle-${entry.id}'),
            title: Text(
              heading,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall,
            ),
            trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
            onTap: onToggle,
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entry.status != SessionStatus.scheduled)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(entry.status.label(strings), style: theme.textTheme.bodySmall),
                    ),
                  if (entry.hasSummary)
                    MarkdownView(
                      key: Key('journal-summary-${entry.id}'),
                      data: entry.summaryMarkdown!,
                    )
                  else
                    Text(
                      strings.sessionsSummaryNone,
                      key: Key('journal-empty-${entry.id}'),
                      style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                    ),
                  if (isDm)
                    TextButton.icon(
                      key: Key('journal-edit-${entry.id}'),
                      onPressed: () => context.push(AppRoutes.sessionSummary(campaignId, entry.id)),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(
                        entry.hasSummary
                            ? strings.sessionsSummaryEdit
                            : strings.sessionsSummaryWrite,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
