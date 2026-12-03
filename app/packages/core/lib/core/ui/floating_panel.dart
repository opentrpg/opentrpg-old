import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import '../theme/app_icon.dart';
import '../theme/icons.dart';
import '../theme/tokens.dart';
import 'panel_corner_painter.dart';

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

  final ValueChanged<Offset>? onMove;

  final ValueChanged<Offset>? onResize;

  final VoidCallback? onFocus;

  final List<Widget> actions;
  final Key? closeKey;

  final bool focused;

  final bool? pinned;
  final VoidCallback? onPin;

  final VoidCallback? onHelp;
  final Key? pinKey;
  final Key? helpKey;

  static const minSize = Size(260, 200);
  static const headerHeight = 44.0;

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
                              tooltip: context.l10n.floatingPanelHelp,
                              visualDensity: VisualDensity.compact,
                              onPressed: onHelp,
                              icon: const Icon(Icons.help_outline, size: 20),
                            ),
                          if (pinned != null)
                            IconButton(
                              key: pinKey,
                              tooltip: pinned!
                                  ? context.l10n.floatingPanelUnpin
                                  : context.l10n.floatingPanelPin,
                              visualDensity: VisualDensity.compact,
                              isSelected: pinned,
                              onPressed: onPin,
                              icon: Icon(
                                Icons.push_pin_outlined,
                                size: 20,
                                color: tokens.boneMuted,
                              ),
                              selectedIcon: Icon(
                                Icons.push_pin,
                                size: 20,
                                color: tokens.arcaneText,
                              ),
                            ),
                          IconButton(
                            key: closeKey,
                            tooltip: context.l10n.floatingPanelClose,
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
                      child: CustomPaint(painter: PanelCornerPainter(tokens.rune)),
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
