import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import '../domain/content_pack_report.dart';

const _shownNames = 10;

String contentPackReportNames(CoreLocalizations l10n, List<ContentPackElement> elements) {
  final shown = elements.take(_shownNames).map((e) => e.name).join(', ');
  return elements.length > _shownNames
      ? l10n.adminContentReportMore(shown, elements.length - _shownNames)
      : shown;
}

String contentPackUseAction(CoreLocalizations l10n, ContentPackUse use) => switch (use.change) {
  'removed' => l10n.adminContentReportRemovedUse(use.type, use.name),
  'renamed' => l10n.adminContentReportRenamedUse(use.name),
  _ => l10n.adminContentReportChangedUse(use.name),
};

class ContentPackChangesSection extends StatelessWidget {
  const ContentPackChangesSection({super.key, required this.report});

  final ContentPackReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lines = [
      if (report.added.isNotEmpty)
        ('added', l10n.adminContentReportAdded(contentPackReportNames(l10n, report.added))),
      if (report.changed.isNotEmpty)
        ('changed', l10n.adminContentReportChanged(contentPackReportNames(l10n, report.changed))),
      if (report.removed.isNotEmpty)
        ('removed', l10n.adminContentReportRemoved(contentPackReportNames(l10n, report.removed))),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (key, text) in lines)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(text, key: Key('content-report-$key')),
          ),
      ],
    );
  }
}

class AffectedCharacterEntry extends StatelessWidget {
  const AffectedCharacterEntry({super.key, required this.character});

  final AffectedCharacter character;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      key: Key('content-report-character-${character.id}'),
      padding: const EdgeInsets.only(left: 12, top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.adminContentReportCharacter(
              character.name,
              character.owner ?? l10n.adminContentReportNoPlayer,
            ),
            style: theme.textTheme.bodyMedium,
          ),
          for (final use in character.uses)
            Text(contentPackUseAction(l10n, use), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
