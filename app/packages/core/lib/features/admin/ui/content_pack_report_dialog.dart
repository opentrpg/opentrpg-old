import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import '../domain/content_pack_report.dart';

Future<bool> confirmContentPackReport(BuildContext context, ContentPackReport report) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => ContentPackReportDialog(report: report),
    ) ??
    false;

class ContentPackReportDialog extends StatelessWidget {
  const ContentPackReportDialog({super.key, required this.report});

  final ContentPackReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AlertDialog(
      key: const Key('content-import-report'),
      title: Text(l10n.adminContentReportTitle(report.packId, report.previousVersion ?? '', report.version)),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              l10n.adminContentReportSummary(
                report.added.length,
                report.changed.length,
                report.removed.length,
                report.renamed.length,
              ),
              key: const Key('content-report-summary'),
            ),
            const SizedBox(height: 12),
            Text(
              report.campaigns.isEmpty
                  ? l10n.adminContentReportNoCharacters
                  : l10n.adminContentReportAffected(report.affectedCharacters),
              key: const Key('content-report-affected'),
              style: theme.textTheme.titleSmall,
            ),
            for (final campaign in report.campaigns) ...[
              const SizedBox(height: 8),
              Text(campaign.name, style: theme.textTheme.labelLarge),
              for (final character in campaign.characters)
                Padding(
                  key: Key('content-report-character-${character.id}'),
                  padding: const EdgeInsets.only(left: 12, top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(character.name, style: theme.textTheme.bodyMedium),
                      for (final use in character.uses)
                        Text(
                          l10n.adminContentReportUse(use.index, use.change),
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('content-report-cancel'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.adminContentReportCancel),
        ),
        FilledButton(
          key: const Key('content-report-confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.adminContentReportConfirm),
        ),
      ],
    );
  }
}
