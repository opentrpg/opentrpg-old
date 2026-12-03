import 'package:material_ui/material_ui.dart';

import '../../../core/characters/change_detail.dart';
import '../../../l10n/core_l10n.dart';

Widget changeDetailLines(ThemeData theme, List<PayloadLine> lines) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (final line in lines)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${line.label}: ',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              TextSpan(text: line.value),
            ],
          ),
          style: theme.textTheme.bodyMedium,
        ),
      ),
  ],
);

class ChangeFieldTable extends StatelessWidget {
  const ChangeFieldTable({super.key, required this.fields});

  final List<FieldChange> fields;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headerStyle = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final hasBefore = fields.any((f) => f.before != null);
    return Table(
      key: const Key('change-field-table'),
      columnWidths: const {0: FlexColumnWidth(1.2), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1)},
      defaultVerticalAlignment: TableCellVerticalAlignment.top,
      children: [
        TableRow(
          children: [
            Text(context.l10n.changeRequestsFieldColumn, style: headerStyle),
            Text(context.l10n.changeRequestsBeforeColumn, style: headerStyle),
            Text(context.l10n.changeRequestsAfterColumn, style: headerStyle),
          ],
        ),
        for (final f in fields)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(f.label, style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  f.before ?? (hasBefore ? '—' : '?'),
                  key: Key('change-before-${f.label}'),
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(f.after, key: Key('change-after-${f.label}')),
              ),
            ],
          ),
        if (!hasBefore)
          TableRow(
            children: [
              Text(context.l10n.changeRequestsNoBefore, style: theme.textTheme.bodySmall),
              const SizedBox.shrink(),
              const SizedBox.shrink(),
            ],
          ),
      ],
    );
  }
}

class ChangeItemDetailCard extends StatelessWidget {
  const ChangeItemDetailCard({super.key, required this.detail});

  final ItemChangeDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const Key('change-item-card'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                detail.quantity > 1 ? '${detail.quantity} × ${detail.name}' : detail.name,
                style: theme.textTheme.titleMedium,
              ),
            ),
            Chip(
              label: Text(
                detail.custom
                    ? context.l10n.changeRequestsCustom
                    : context.l10n.changeRequestsCatalog,
              ),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            ),
          ],
        ),
        const SizedBox(height: 4),
        changeDetailLines(theme, detail.lines),
        if (detail.modifiers.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(context.l10n.changeRequestsModifiers, style: theme.textTheme.labelLarge),
          for (final m in detail.modifiers) Text('• $m'),
        ],
      ],
    );
  }
}
