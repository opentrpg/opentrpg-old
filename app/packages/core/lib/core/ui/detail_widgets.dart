import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'short_screen.dart';
import 'text_format.dart';

// Building blocks of the detail pages (compendium entries, items, notes).

/// Bottom padding of a list under the dice button (56 dp and its 16 dp
/// margin) so that its last entry, "Ver más" included, scrolls clear of it.
const fabClearance = 96.0;

/// Height of the dock that holds the dice button under the content of the
/// character sheet (the 56 dp die and 8 dp above and below), so that the
/// button never covers a control of the sheet.
const diceDockHeight = 72.0;

/// Whether the character sheet docks the dice button under its content
/// instead of floating it over the lists: always but on a short screen (a
/// phone in landscape), where the dock would take too much of the height.
bool docksDiceButton(BuildContext context) => !isShortScreen(context);

/// Bottom padding of a list of the character sheet: the 24 dp of a detail
/// list when the dice button sits in its dock below ([docksDiceButton]), and
/// [fabClearance] when it floats over the list. Plus the system inset.
double sheetListBottomPadding(BuildContext context) =>
    (docksDiceButton(context) ? 24.0 : fabClearance) + MediaQuery.paddingOf(context).bottom;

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

/// The key facts of a detail page, at its top: a card with a grid of label
/// over value, two cells per row on a phone and three from 600 dp. A value
/// that does not fit in two lines of its cell takes the whole row. Facts with
/// a null or empty value are left out; with none, nothing is drawn.
class FactGrid extends StatelessWidget {
  const FactGrid(this.facts, {super.key});

  /// (label, value) pairs, in reading order.
  final List<(String, String?)> facts;

  static const _gap = 12.0;
  static const _padding = 12.0;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final (label, value) in facts)
        if (value != null && value.trim().isNotEmpty) (label, value),
    ];
    if (shown.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final labelStyle = theme.textTheme.labelMedium?.copyWith(color: tokens.boneMuted);
    final valueStyle = theme.textTheme.bodyLarge?.copyWith(color: tokens.bone);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return Container(
      key: const Key('fact-grid'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: tokens.stone,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.rune.withValues(alpha: 0.8)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final columns = width >= 600 - 2 * _padding ? 3 : 2;
          final cell = ((width - _gap * (columns - 1)) / columns).floorToDouble();
          bool fits(String value) {
            final painter = TextPainter(
              text: TextSpan(text: value, style: valueStyle),
              textDirection: direction,
              textScaler: scaler,
              maxLines: 2,
            )..layout(maxWidth: cell);
            final ok = !painter.didExceedMaxLines;
            painter.dispose();
            return ok;
          }

          return Wrap(
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (final (label, value) in shown)
                SizedBox(
                  key: Key('fact-$label'),
                  width: fits(value) ? cell : width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: labelStyle),
                      const SizedBox(height: 2),
                      Text(value, style: valueStyle),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Longest line of the running text of a detail page: about 70 characters
/// of the body, a comfortable reading measure on a tablet or a window.
const readingMeasure = 640.0;

/// One selectable paragraph per entry, within the [readingMeasure].
class Paragraphs extends StatelessWidget {
  const Paragraphs(this.texts, {super.key});

  final List<String> texts;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: readingMeasure),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final text in texts)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SelectableText(cleanText(text), style: style),
              ),
          ],
        ),
      ),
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

/// A [child] wider than the page (a level table) that scrolls sideways and
/// says so: a fade to the page colour on the edge where there is more, which
/// goes away once that edge is reached.
class HorizontalScrollHint extends StatefulWidget {
  const HorizontalScrollHint({super.key, required this.child});

  final Widget child;

  /// Width of the fade on each edge.
  static const fadeWidth = 40.0;

  @override
  State<HorizontalScrollHint> createState() => _HorizontalScrollHintState();
}

class _HorizontalScrollHintState extends State<HorizontalScrollHint> {
  final _controller = ScrollController();
  bool _moreBefore = false;
  bool _moreAfter = false;

  @override
  void initState() {
    super.initState();
    // The first layout tells whether the child is wider than the page.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.hasClients) _update(_controller.position);
    });
  }

  bool _update(ScrollMetrics metrics) {
    final before = metrics.pixels > metrics.minScrollExtent + 1;
    final after = metrics.pixels < metrics.maxScrollExtent - 1;
    if (before != _moreBefore || after != _moreAfter) {
      setState(() {
        _moreBefore = before;
        _moreAfter = after;
      });
    }
    return false;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = Theme.of(context).scaffoldBackgroundColor;
    Widget fade({required bool start}) => IgnorePointer(
      child: Container(
        key: Key(start ? 'scroll-hint-start' : 'scroll-hint-end'),
        width: HorizontalScrollHint.fadeWidth,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: start ? Alignment.centerRight : Alignment.centerLeft,
            end: start ? Alignment.centerLeft : Alignment.centerRight,
            colors: [page.withValues(alpha: 0), page],
          ),
        ),
      ),
    );
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => n.depth == 0 && _update(n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => n.depth == 0 && _update(n.metrics),
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              child: widget.child,
            ),
            if (_moreBefore) Positioned(left: 0, top: 0, bottom: 0, child: fade(start: true)),
            if (_moreAfter) Positioned(right: 0, top: 0, bottom: 0, child: fade(start: false)),
          ],
        ),
      ),
    );
  }
}
