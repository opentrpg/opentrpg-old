import 'package:flutter/material.dart';

import 'text_format.dart';

// Building blocks of the detail pages (compendium entries, items, notes).

/// Bottom padding of a list under the dice button (56 dp and its 16 dp
/// margin) so that its last entry, "Ver más" included, scrolls clear of it.
const fabClearance = 96.0;

/// Scrollable detail layout with a standard padding.
class DetailList extends StatelessWidget {
  const DetailList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
      children: children,
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

/// "Label: value" row. Renders nothing when [value] is null or empty.
class FactRow extends StatelessWidget {
  const FactRow(this.label, this.value, {super.key});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final text = value;
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: text),
          ],
        ),
        style: theme.textTheme.bodyMedium,
      ),
    );
  }
}

/// One selectable paragraph per entry.
class Paragraphs extends StatelessWidget {
  const Paragraphs(this.texts, {super.key});

  final List<String> texts;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final text in texts)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SelectableText(cleanText(text), style: style),
          ),
      ],
    );
  }
}

/// "· *Second Wind*": the name the content gives, attenuated and in italics,
/// after a name shown in Spanish ("Segundo aliento"), as the compendium shows
/// it (ADR 0013). It goes in a [Wrap] after the name, so it drops to the next
/// line as a whole when it does not fit.
class OriginalNameSuffix extends StatelessWidget {
  const OriginalNameSuffix(this.original, {super.key, this.separator = true});

  final String original;

  /// Whether to draw the leading "· ". [NameWithOriginal] attaches it to the
  /// translated name instead, so a wrapped original never starts its line
  /// with a dangling separator.
  final bool separator;

  /// Whether [original] says something [shown] does not.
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

/// [shown] in [style] followed, when it differs, by [original]
/// ([OriginalNameSuffix]): "Segundo aliento · *Second Wind*".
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
    // Inline "Name · *Original*" when both fit on one line; otherwise the
    // original goes below without the separator, so no line starts with a
    // dangling "·" and the name never breaks to make room for it.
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

/// Collapsible entry (name, optional subtitle) with description paragraphs.
/// [originalTitle] is the content's name when [title] translates it.
class ExpandableEntry extends StatelessWidget {
  const ExpandableEntry({
    super.key,
    required this.title,
    this.originalTitle,
    this.subtitle,
    required this.description,
    this.emptyText = 'Sin descripción.',
  });

  final String title;
  final String? originalTitle;
  final String? subtitle;
  final List<String> description;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: NameWithOriginal(title, original: originalTitle),
      subtitle: subtitle == null ? null : Text(subtitle!),
      children: [description.isEmpty ? Text(emptyText) : Paragraphs(description)],
    );
  }
}
