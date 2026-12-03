import 'package:material_ui/material_ui.dart';

import 'app_icon.dart';
import 'app_style.dart';
import 'component_widgets.dart' show tonalAlpha;
import 'icons.dart';
import 'tokens.dart';

class RowIcon extends StatelessWidget {
  const RowIcon(this.icon, {super.key, this.color, this.size = 20, this.semanticLabel});

  final AppIcons icon;
  final Color? color;
  final double size;
  final String? semanticLabel;

  static const double padding = 4;
  static const double radius = 4;

  static double extentOf(BuildContext context, {double size = 20}) =>
      context.appStyle.rowIconFrame == RowIconFrame.none ? size : size + 2 * padding + 2;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final tint = color ?? Theme.of(context).colorScheme.primary;
    final glyph = AppIcon(icon, size: size, color: tint, semanticLabel: semanticLabel);
    final decoration = switch (context.appStyle.rowIconFrame) {
      RowIconFrame.none => null,
      RowIconFrame.outlined => BoxDecoration(
        border: Border.all(color: tokens.edge),
        borderRadius: BorderRadius.circular(radius),
      ),
      RowIconFrame.filled => BoxDecoration(
        color: Color.alphaBlend(tint.withValues(alpha: tonalAlpha), tokens.stone),
        borderRadius: BorderRadius.circular(radius),
      ),
    };
    if (decoration == null) return glyph;
    return Container(
      key: const Key('row-icon-frame'),
      padding: const EdgeInsets.all(padding),
      decoration: decoration,
      child: glyph,
    );
  }
}
