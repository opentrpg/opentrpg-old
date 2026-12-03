import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';
import '../../content_packs/ui/translation_pack_chip.dart';
import '../domain/content_pack.dart';
import '../domain/content_pack_report.dart';

class TranslationReportSection extends StatelessWidget {
  const TranslationReportSection({
    super.key,
    required this.report,
    required this.names,
    required this.system,
  });

  final ContentPackReport report;
  final Map<String, String> names;
  final GameSystemUi system;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final translated = report.translated ?? const <String, int>{};
    return Column(
      key: const Key('content-report-translation'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TranslationPackChip(language: report.language),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.contentPacksTranslates(packNamesOf(report.translates, names)),
          key: const Key('content-report-translates'),
        ),
        const SizedBox(height: 12),
        Text(l10n.adminContentReportTranslated, style: theme.textTheme.titleSmall),
        for (final entry in translated.entries)
          if (contentPackCountsSummary({entry.key: entry.value}, system, l10n) case final label
              when label.isNotEmpty)
            Padding(
              key: Key('content-report-translated-${entry.key}'),
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: Text(label),
            ),
      ],
    );
  }
}

class WithoutTargetSection extends StatelessWidget {
  const WithoutTargetSection({super.key, required this.elements});

  final List<ContentPackElement> elements;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      key: const Key('content-report-without-target'),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.adminContentReportWithoutTarget(elements.length),
                  style: theme.textTheme.titleSmall?.copyWith(color: scheme.onErrorContainer),
                ),
              ),
            ],
          ),
          for (final element in elements)
            Padding(
              padding: const EdgeInsets.only(left: 32, top: 4),
              child: Text(
                l10n.adminContentReportElement(element.name, element.type),
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
        ],
      ),
    );
  }
}
