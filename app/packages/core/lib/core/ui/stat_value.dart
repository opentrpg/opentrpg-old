import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import '../theme/tokens.dart';
import 'breakdown.dart';
import 'breakdown_sheet.dart';

export 'breakdown_sheet.dart';

class StatValue extends StatelessWidget {
  const StatValue({
    super.key,
    required this.statKey,
    required this.text,
    required this.title,
    this.breakdown,
    this.style,
    this.totalText,
    this.textKey,
    this.lines = const [],
    this.inline = false,
  });

  final String statKey;

  final String text;

  final String title;
  final ValueBreakdown? breakdown;
  final TextStyle? style;

  final String? totalText;

  final Key? textKey;

  final List<String> lines;

  final bool inline;

  @override
  Widget build(BuildContext context) {
    final b = breakdown ?? (lines.isEmpty ? null : const ValueBreakdown());
    if (b == null) return Text(text, key: textKey, style: style);
    final marked = b.hasItemOrOverride;
    return Semantics(
      button: true,
      hint: context.l10n.statValueHint,
      child: InkWell(
        key: Key('stat-$statKey'),
        borderRadius: BorderRadius.circular(6),
        onTap: () => showBreakdownSheet(
          context,
          title: title,
          breakdown: b,
          totalText: totalText ?? text,
          lines: lines,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: inline ? 0 : 4, vertical: inline ? 0 : 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, key: textKey, style: style),
              if (marked)
                Padding(
                  padding: const EdgeInsets.only(left: 2, top: 2),
                  child: DecoratedBox(
                    key: Key('stat-mark-$statKey'),
                    decoration: BoxDecoration(color: context.tokens.ember, shape: BoxShape.circle),
                    child: const SizedBox.square(dimension: 6),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
