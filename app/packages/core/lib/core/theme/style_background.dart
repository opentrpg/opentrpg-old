import 'package:material_ui/material_ui.dart';

import 'app_style.dart';
import 'tokens.dart';

class StyleBackground extends StatelessWidget {
  const StyleBackground({super.key, required this.child, this.color});

  final Widget child;

  final Color? color;

  static Color gridColor(AppTokens tokens) => tokens.rune.withValues(alpha: StyleTokens.gridAlpha);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final child = Material(type: MaterialType.transparency, child: this.child);
    final background = ColoredBox(color: color ?? tokens.obsidian, child: child);
    if (!context.styleTokens.grid || !context.appStyle.textures) return background;
    return ColoredBox(
      color: color ?? tokens.obsidian,
      child: CustomPaint(
        painter: StyleGridPainter(color: gridColor(tokens)),
        isComplex: true,
        child: child,
      ),
    );
  }
}

class StyleGridPainter extends CustomPainter {
  const StyleGridPainter({required this.color, this.spacing = StyleTokens.gridSpacing});

  final Color color;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.5; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.5; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(StyleGridPainter old) => old.color != color || old.spacing != spacing;
}
