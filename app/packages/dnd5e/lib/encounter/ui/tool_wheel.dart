import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

/// The tools of the table, each in its own floating window.
enum TableTool {
  characters('Personajes', AppIcons.users),
  initiative('Iniciativa', AppIcons.sword);

  const TableTool(this.label, this.icon);

  final String label;
  final AppIcons icon;
}

/// The wheel of tools of the table: a round button that, tapped, fans the
/// tools out in an arc around it (each with its name), with the open ones
/// marked. Choosing one calls [onPick]; a click outside or Esc folds it.
class ToolWheelButton extends StatelessWidget {
  const ToolWheelButton({super.key, required this.tools, required this.open, required this.onPick});

  final List<TableTool> tools;

  /// The tools whose window is open.
  final Set<TableTool> open;
  final ValueChanged<TableTool> onPick;

  Future<void> _show(BuildContext context) async {
    final box = context.findRenderObject()! as RenderBox;
    // In the space of the navigator that shows the wheel: on the desktop each
    // tab has its own, away from the corner of the window.
    final overlay = Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final center = box.localToGlobal(box.size.center(Offset.zero), ancestor: overlay);
    final tokens = context.tokens;
    final picked = await showGeneralDialog<TableTool>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: true,
      barrierLabel: 'Cerrar la rueda',
      barrierColor: tokens.obsidian.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, _) => _Wheel(
        center: center,
        tools: tools,
        open: open,
        animation: CurvedAnimation(parent: animation, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn),
      ),
    );
    if (picked != null) onPick(picked);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tooltip(
      message: 'Herramientas',
      child: Material(
        color: open.isEmpty ? tokens.stoneRaised : tokens.arcane.withValues(alpha: 0.18),
        shape: CircleBorder(side: BorderSide(color: open.isEmpty ? tokens.rune : tokens.arcane)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('encounter-tool-wheel'),
          onTap: () => _show(context),
          child: SizedBox.square(
            dimension: 40,
            child: Center(child: AppIcon(AppIcons.gear, size: 22, color: tokens.bone)),
          ),
        ),
      ),
    );
  }
}

class _Wheel extends StatelessWidget {
  const _Wheel({required this.center, required this.tools, required this.open, required this.animation});

  final Offset center;
  final List<TableTool> tools;
  final Set<TableTool> open;
  final Animation<double> animation;

  static const radius = 132.0;
  static const itemSize = 48.0;

  /// The arc goes from the right of the button (0°) to below it (90°): the
  /// button sits in the top left corner of the table.
  static List<double> angles(int count) => switch (count) {
    0 => const [],
    1 => const [math.pi / 4],
    2 => const [math.pi / 9, math.pi * 7 / 18],
    _ => [for (var i = 0; i < count; i++) math.pi / 2 * i / (count - 1)],
  };

  @override
  Widget build(BuildContext context) {
    final angle = angles(tools.length);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        final fade = t.clamp(0.0, 1.0);
        return Stack(
          children: [
            // The hub: the same gear, turned as the wheel opens.
            Positioned(
              left: center.dx - 20,
              top: center.dy - 20,
              child: Transform.rotate(
                angle: t * math.pi / 2,
                child: IgnorePointer(child: _Hub()),
              ),
            ),
            for (final (i, tool) in tools.indexed) ...[
              _place(
                Offset(math.cos(angle[i]), math.sin(angle[i])) * radius * t,
                itemSize,
                Opacity(opacity: fade, child: _Item(tool: tool, open: open.contains(tool))),
              ),
              _label(context, angle[i], tool, fade, t),
            ],
          ],
        );
      },
    );
  }

  Widget _place(Offset offset, double size, Widget child) => Positioned(
    left: center.dx + offset.dx - size / 2,
    top: center.dy + offset.dy - size / 2,
    width: size,
    height: size,
    child: child,
  );

  /// The name, outside the arc along the same ray: to the right of the
  /// tools on the right, centred under the one straight below.
  Widget _label(BuildContext context, double angle, TableTool tool, double fade, double t) {
    final at = center + Offset(math.cos(angle), math.sin(angle)) * (radius + itemSize / 2 + 8) * t;
    final below = angle > math.pi * 0.4;
    final pill = Opacity(opacity: fade, child: _Label(text: tool.label));
    if (below) {
      return Positioned(
        left: at.dx - 80,
        top: at.dy - 4,
        width: 160,
        child: Center(child: pill),
      );
    }
    return Positioned(left: at.dx - 4, top: at.dy - 14, child: pill);
  }
}

class _Hub extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tokens.arcane.withValues(alpha: 0.25),
        border: Border.all(color: tokens.arcane),
      ),
      child: Center(child: AppIcon(AppIcons.gear, size: 22, color: tokens.bone)),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.tool, required this.open});

  final TableTool tool;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tooltip(
      message: open ? 'Cerrar ${tool.label.toLowerCase()}' : 'Abrir ${tool.label.toLowerCase()}',
      child: Material(
        color: open ? tokens.arcane.withValues(alpha: 0.25) : tokens.stoneRaised,
        shape: CircleBorder(side: BorderSide(color: open ? tokens.arcane : tokens.rune, width: open ? 2 : 1)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('tool-wheel-${tool.name}'),
          onTap: () => Navigator.of(context).pop(tool),
          child: Center(child: AppIcon(tool.icon, size: 22, color: tokens.bone)),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: tokens.stoneRaised,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tokens.rune),
        ),
        child: Text(text, style: Theme.of(context).textTheme.labelLarge),
      ),
    );
  }
}
