import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_icon.dart';
import '../theme/icons.dart';
import '../theme/tokens.dart';

/// A window inside the app, floating over a page (the map of the table):
/// a header with its icon, its title and a close button, dragged by the
/// header and resized by the bottom right corner. The page keeps where it is
/// ([rect]) and the order of the windows; [FloatingPanel.clamp] keeps it
/// inside the area.
class FloatingPanel extends StatelessWidget {
  const FloatingPanel({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    required this.onClose,
    required this.onMove,
    required this.onResize,
    this.onFocus,
    this.actions = const [],
    this.closeKey,
  });

  final String title;
  final AppIcons icon;
  final Widget child;
  final VoidCallback onClose;

  /// The header was dragged by this much.
  final ValueChanged<Offset> onMove;

  /// The corner was dragged by this much.
  final ValueChanged<Offset> onResize;

  /// A click anywhere on the window: it comes to the front.
  final VoidCallback? onFocus;

  /// Buttons before the close one.
  final List<Widget> actions;
  final Key? closeKey;

  static const minSize = Size(260, 200);
  static const headerHeight = 44.0;

  /// [rect] moved and shrunk to fit in [area] (with at least [minSize]).
  static Rect clamp(Rect rect, Size area) {
    final width = math.max(minSize.width, math.min(rect.width, area.width));
    final height = math.max(minSize.height, math.min(rect.height, area.height));
    final left = rect.left.clamp(0.0, math.max(0.0, area.width - width)).toDouble();
    final top = rect.top.clamp(0.0, math.max(0.0, area.height - height)).toDouble();
    return Rect.fromLTWH(left, top, width, height);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Listener(
      onPointerDown: (_) => onFocus?.call(),
      child: Material(
        color: tokens.obsidian,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tokens.rune),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.move,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanUpdate: (d) => onMove(d.delta),
                    child: Container(
                      height: headerHeight,
                      padding: const EdgeInsets.only(left: 12, right: 4),
                      decoration: BoxDecoration(
                        color: tokens.stoneRaised,
                        border: Border(bottom: BorderSide(color: tokens.rune)),
                      ),
                      child: Row(
                        children: [
                          AppIcon(icon, size: 18, color: tokens.boneMuted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          ...actions,
                          IconButton(
                            key: closeKey,
                            tooltip: 'Cerrar',
                            visualDensity: VisualDensity.compact,
                            onPressed: onClose,
                            icon: const Icon(Icons.close, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeDownRight,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (d) => onResize(d.delta),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CustomPaint(painter: _CornerPainter(tokens.rune)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two short diagonal lines in the corner that resizes.
class _CornerPainter extends CustomPainter {
  const _CornerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (final inset in [5.0, 10.0]) {
      canvas.drawLine(
        Offset(size.width - 4, size.height - 4 - inset),
        Offset(size.width - 4 - inset, size.height - 4),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.color != color;
}
