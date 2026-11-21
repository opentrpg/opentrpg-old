import 'package:flutter/material.dart';
import 'package:opentrpg_core/core/ui/text_format.dart';

/// Shows a catalog entry (a tool, a language, a feature...) in a draggable
/// bottom sheet that scrolls: [title], an optional [subtitle] and the
/// paragraphs of [description], selectable, in a reading measure of about 70
/// characters with a 1.45 line height; an empty description says so.
/// [sheetKey] keys the scrolling body (`reference-sheet` by default).
Future<void> showReferenceSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  List<String> description = const [],
  Key sheetKey = const Key('reference-sheet'),
  String emptyText = 'Sin descripción en el catálogo.',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final reading = theme.textTheme.bodyLarge?.copyWith(height: 1.45);
      // About 70 characters of the body face per line.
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
                  Text(emptyText, key: const Key('reference-sheet-empty'))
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
