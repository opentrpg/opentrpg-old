import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_icon.dart';
import '../theme/icons.dart';
import '../theme/tokens.dart';

/// A window inside the app, floating over a page (the map of the table):
/// a header with its icon, its title, its help ("?"), its pin and a close
/// button, dragged by the header and resized by the bottom right corner. It
/// floats as a raised layer: the body on `stone` with a shadow, and a faint
/// arcane border while it has the focus ([focused]). The page keeps where it is
/// and the order of the windows; [FloatingPanel.clamp] keeps it inside the
/// area.
///
/// Docked to a side panel ([pinned], without [onMove] and [onResize]) it
/// neither moves nor resizes nor casts a shadow: the panel sizes it.
class FloatingPanel extends StatelessWidget {
  const FloatingPanel({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    required this.onClose,
    this.onMove,
    this.onResize,
    this.onFocus,
    this.actions = const [],
    this.closeKey,
    this.focused = false,
    this.pinned,
    this.onPin,
    this.onHelp,
    this.pinKey,
    this.helpKey,
  });

  final String title;
  final AppIcons icon;
  final Widget child;
  final VoidCallback onClose;

  /// The header was dragged by this much; null for a docked window.
  final ValueChanged<Offset>? onMove;

  /// The corner was dragged by this much; null for a docked window.
  final ValueChanged<Offset>? onResize;

  /// A click anywhere on the window: it comes to the front.
  final VoidCallback? onFocus;

  /// Buttons before the close one.
  final List<Widget> actions;
  final Key? closeKey;

  /// Whether the window has the focus (the arcane border).
  final bool focused;

  /// Whether the window is pinned to a side panel of the page ("Fijar al
  /// costado"; again, "Soltar" lets it float); null for a window without a
  /// pin.
  final bool? pinned;
  final VoidCallback? onPin;

  /// Opens a short card of what the window is for; null for no "?".
  final VoidCallback? onHelp;
  final Key? pinKey;
  final Key? helpKey;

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
    final floats = onMove != null;
    return Listener(
      onPointerDown: (_) => onFocus?.call(),
      child: Material(
        color: tokens.stone,
        elevation: floats ? 10 : 0,
        shadowColor: tokens.obsidian,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: focused ? tokens.arcane.withValues(alpha: 0.7) : tokens.rune,
            width: focused ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MouseRegion(
                  cursor: floats ? SystemMouseCursors.move : MouseCursor.defer,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanUpdate: floats ? (d) => onMove!(d.delta) : null,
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
                          if (onHelp != null)
                            IconButton(
                              key: helpKey,
                              tooltip: 'Ayuda',
                              visualDensity: VisualDensity.compact,
                              onPressed: onHelp,
                              icon: const Icon(Icons.help_outline, size: 20),
                            ),
                          if (pinned != null)
                            IconButton(
                              key: pinKey,
                              tooltip: pinned! ? 'Soltar' : 'Fijar al costado',
                              visualDensity: VisualDensity.compact,
                              isSelected: pinned,
                              onPressed: onPin,
                              icon: Icon(Icons.push_pin_outlined, size: 20, color: tokens.boneMuted),
                              selectedIcon: Icon(Icons.push_pin, size: 20, color: tokens.arcaneText),
                            ),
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
            if (onResize case final onResize?)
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
