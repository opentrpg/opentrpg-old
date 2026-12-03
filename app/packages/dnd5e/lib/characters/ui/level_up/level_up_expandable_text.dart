import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show Paragraphs;
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';

class ExpandableText extends StatefulWidget {
  const ExpandableText(this.paragraphs, {super.key, this.collapsedLines = 3});

  final List<String> paragraphs;
  final int collapsedLines;

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final paragraphs = widget.paragraphs.where((p) => p.trim().isNotEmpty).toList();
    if (paragraphs.isEmpty) return const SizedBox.shrink();
    final style = Theme.of(context).textTheme.bodySmall;
    final text = paragraphs.join('\n\n');
    final long = text.length > 160 || paragraphs.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_expanded || !long)
          Paragraphs(paragraphs, style: style)
        else
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: _collapsedHeight(context, style)),
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Paragraphs(paragraphs, style: style),
            ),
          ),
        if (long)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(_expanded ? context.l5e.levelUpViewLess : context.l5e.levelUpViewMore),
            ),
          ),
      ],
    );
  }

  double _collapsedHeight(BuildContext context, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(text: '\n' * (widget.collapsedLines - 1), style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }
}

class EffectChip extends StatelessWidget {
  const EffectChip({super.key, required this.effect});

  final EffectPreview effect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tokens.moss.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.moss.withValues(alpha: 0.6)),
      ),
      child: ArrowText(effect.text, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}
