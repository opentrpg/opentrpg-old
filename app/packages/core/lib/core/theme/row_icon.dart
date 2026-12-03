import 'package:material_ui/material_ui.dart';

import 'app_icon.dart';
import 'app_style.dart';
import 'contrast.dart';
import 'icons.dart';
import 'tokens.dart';

({Color? fill, Color? border, Color icon}) rowIconColors(
  AppTokens tokens,
  StyleTokens style,
  Color? meaning,
) => switch (style.rowIcon) {
  RowIconContainer.outline => (fill: null, border: tokens.rune, icon: meaning ?? tokens.bone),
  RowIconContainer.filled => (
    fill: meaning ?? tokens.rune,
    border: null,
    icon: bestOn(meaning ?? tokens.rune, [tokens.obsidian, tokens.bone]),
  ),
};

class RowIcon extends StatelessWidget {
  const RowIcon(this.icon, {super.key, this.color, this.semanticLabel});

  final AppIcons icon;

  final Color? color;
  final String? semanticLabel;

  static double extentOf(BuildContext context) =>
      context.styleTokens.rowIcon == RowIconContainer.filled ? 32 : 28;

  @override
  Widget build(BuildContext context) {
    final style = context.styleTokens;
    final colors = rowIconColors(context.tokens, style, color);
    final filled = style.rowIcon == RowIconContainer.filled;
    final border = colors.border;
    final extent = extentOf(context);
    return Container(
      width: extent,
      height: extent,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.fill,
        border: border == null ? null : Border.all(color: border),
        borderRadius: BorderRadius.circular(filled ? 6 : 2),
      ),
      child: AppIcon(
        icon,
        size: filled ? 20 : 18,
        color: colors.icon,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
