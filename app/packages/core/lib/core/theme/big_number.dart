import 'package:material_ui/material_ui.dart';

import 'app_style.dart';
import 'tokens.dart';
import 'typography.dart';

class BigNumber extends StatelessWidget {
  const BigNumber(this.value, {super.key, this.unit, this.color});

  final String value;

  final String? unit;

  final Color? color;

  static TextStyle valueStyle(BuildContext context) => AppTypography.numeric.copyWith(
    fontSize: context.styleTokens.numberSize,
    fontWeight: FontWeight.w700,
    fontVariations: const [FontVariation.weight(700)],
    height: 1.0,
    color: context.tokens.bone,
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final unit = this.unit;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(value, style: valueStyle(context).copyWith(color: color)),
        if (unit != null) ...[
          const SizedBox(width: 6),
          Text(
            unit,
            style: AppTypography.sans(
              weight: FontWeight.w600,
              fontSize: 16,
              color: tokens.boneMuted,
            ).copyWith(letterSpacing: 0.6),
          ),
        ],
      ],
    );
  }
}
