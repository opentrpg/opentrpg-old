import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import '../catalog/content_original.dart';
import 'original_text.dart';
import 'pack_markdown.dart';
import 'text_format.dart';

const readingMeasure = 640.0;

class Paragraphs extends StatelessWidget {
  const Paragraphs(this.texts, {super.key, this.style, this.onCatalogLink});

  Paragraphs.text(String text, {Key? key, TextStyle? style, CatalogLinkHandler? onCatalogLink})
    : this([text], key: key, style: style, onCatalogLink: onCatalogLink);

  final List<String> texts;
  final TextStyle? style;
  final CatalogLinkHandler? onCatalogLink;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: readingMeasure),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: PackMarkdown(
            joinRichText(texts),
            style: style ?? Theme.of(context).textTheme.bodyMedium,
            onCatalogLink: onCatalogLink,
          ),
        ),
      ),
    );
  }
}

class OriginalNameSuffix extends StatelessWidget {
  const OriginalNameSuffix(this.original, {super.key, this.separator = true});

  final String original;

  final bool separator;

  static bool differs(String shown, String? original) =>
      original != null && original.trim().isNotEmpty && original.trim() != shown.trim();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (separator) Text('· ', style: style),
        Flexible(
          child: Text(
            original,
            key: const Key('original-name-suffix'),
            style: style?.copyWith(fontStyle: FontStyle.italic),
          ),
        ),
      ],
    );
  }
}

class NameWithOriginal extends StatelessWidget {
  const NameWithOriginal(this.shown, {super.key, this.original, this.style});

  final String shown;
  final String? original;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (!OriginalNameSuffix.differs(shown, original)) return Text(shown, style: style);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        double width(String text, TextStyle? textStyle) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: textStyle),
            textDirection: direction,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final w = painter.width;
          painter.dispose();
          return w;
        }

        final inline =
            width(shown, style) +
                6 +
                width('· ', muted) +
                width(original!, muted?.copyWith(fontStyle: FontStyle.italic)) <=
            constraints.maxWidth;
        if (inline) {
          return Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(shown, style: style),
              OriginalNameSuffix(original!),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(shown, style: style),
            OriginalNameSuffix(original!, separator: false),
          ],
        );
      },
    );
  }
}

class ExpandableEntry extends StatelessWidget {
  const ExpandableEntry({
    super.key,
    required this.title,
    this.originalTitle,
    this.subtitle,
    required this.description,
    this.emptyText,
    this.original,
  });

  final String title;
  final String? originalTitle;
  final String? subtitle;
  final List<String> description;
  final String? emptyText;
  final ContentOriginal? original;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: NameWithOriginal(title, original: originalTitle ?? original?.name),
      subtitle: subtitle == null ? null : Text(subtitle!),
      children: [
        description.isEmpty
            ? Text(emptyText ?? context.l10n.expandableEntryEmpty)
            : Paragraphs(description),
        OriginalText(shown: description, original: original, field: 'description'),
      ],
    );
  }
}
