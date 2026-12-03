import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_registry.dart';
import '../../../l10n/core_l10n.dart';
import '../domain/content_pack_report.dart';
import 'content_pack_report_translations.dart';

Future<bool> confirmContentPackReport(
  BuildContext context,
  ContentPackReport report, {
  Map<String, String> names = const {},
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => ContentPackReportDialog(report: report, names: names),
    ) ??
    false;

class ContentPackReportDialog extends ConsumerWidget {
  const ContentPackReportDialog({super.key, required this.report, this.names = const {}});

  final ContentPackReport report;
  final Map<String, String> names;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AlertDialog(
      key: const Key('content-import-report'),
      title: Text(
        report.replacesInstalled
            ? l10n.adminContentReportTitle(report.packId, report.previousVersion!, report.version)
            : l10n.adminContentReportImportTitle(report.packId, report.version),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            if (report.isTranslation)
              TranslationReportSection(
                report: report,
                names: names,
                system: ref.watch(defaultGameSystemUiProvider),
              )
            else ...[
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
            if (report.translationsWithoutTarget.isNotEmpty)
              WithoutTargetSection(elements: report.translationsWithoutTarget),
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
          child: Text(
            report.replacesInstalled
                ? l10n.adminContentReportConfirm
                : l10n.adminContentReportImport,
          ),
        ),
      ],
    );
  }
}
