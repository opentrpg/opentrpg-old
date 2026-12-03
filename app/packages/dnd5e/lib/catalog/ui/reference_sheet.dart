import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/text_format.dart';

import '../../l10n/dnd5e_l10n.dart';

Future<void> showReferenceSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  List<String> description = const [],
  Key sheetKey = const Key('reference-sheet'),
  String? emptyText,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final reading = theme.textTheme.bodyLarge?.copyWith(height: 1.45);
      final measure = (reading?.fontSize ?? 16) * 34;
      final paragraphs = [
        for (final p in description)
          if (p.trim().isNotEmpty) p,
      ];
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.95,
        builder: (context, scroll) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: measure + 32),
            child: ListView(
              key: sheetKey,
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                Text(
                  title,
                  key: const Key('reference-sheet-title'),
                  style: theme.textTheme.titleLarge,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                ],
                const SizedBox(height: 12),
                if (paragraphs.isEmpty)
                  Text(
                    emptyText ?? sheetContext.l5e.catalogReferenceEmpty,
                    key: const Key('reference-sheet-empty'),
                  )
                else
                  for (final p in paragraphs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SelectableText(cleanText(p), style: reading),
                    ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
