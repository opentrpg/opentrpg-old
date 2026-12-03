import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'short_screen.dart';

export 'detail_text.dart';
export 'horizontal_scroll_hint.dart';
export 'original_text.dart';

const fabClearance = 96.0;

const diceDockHeight = 72.0;

bool docksDiceButton(BuildContext context) => !isShortScreen(context);

double sheetListBottomPadding(BuildContext context) =>
    (docksDiceButton(context) ? 24.0 : fabClearance) + MediaQuery.paddingOf(context).bottom;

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

class FactGrid extends StatelessWidget {
  const FactGrid(this.facts, {super.key});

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
