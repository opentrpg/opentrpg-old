import 'package:material_ui/material_ui.dart';

import '../../../catalog/ui/reference_sheet.dart';
import '../../../l10n/dnd5e_l10n.dart';

class ClampedDescription extends StatelessWidget {
  const ClampedDescription(
    this.text, {
    super.key,
    required this.title,
    this.textKey,
    this.style,
    this.maxLines = 3,
    this.fullText,
  });

  final String text;

  final String? fullText;
  final String title;
  final Key? textKey;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? Theme.of(context).textTheme.bodySmall;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final full = fullText;
        final cut = painter.didExceedMaxLines || (full != null && full.trim() != text.trim());
        painter.dispose();
        final shown = Text(
          text,
          key: textKey,
          style: style,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        );
        if (!cut) return shown;
        final moreKey = textKey is ValueKey<String>
            ? Key('${(textKey! as ValueKey<String>).value}-more')
            : const Key('description-more');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            shown,
            TextButton(
              key: moreKey,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: () => showRulesTextSheet(context, title, full ?? text),
              child: Text(context.l5e.combatRowsViewMore),
            ),
          ],
        );
      },
    );
  }
}

Future<void> showRulesTextSheet(BuildContext context, String title, String text) =>
    showReferenceSheet(
      context,
      title: title,
      description: text.split('\n\n'),
      sheetKey: const Key('rules-text-sheet'),
      emptyText: context.l5e.combatRowsNoDescription,
    );
