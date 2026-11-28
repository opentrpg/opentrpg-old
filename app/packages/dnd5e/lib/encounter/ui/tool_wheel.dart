import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

/// The tools of the table, each in its own floating window.
enum TableTool {
  characters('Personajes', AppIcons.users),
  initiative('Iniciativa', AppIcons.sword),
  documents('Documentos', AppIcons.scroll),
  npc('PNJ rápido', AppIcons.hood);

  const TableTool(this.label, this.icon);

  final String label;
  final AppIcons icon;
}

/// The wheel of tools of the table: a round button that, tapped, opens a
/// ring of the tools over the map (each with its name), with the open ones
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
        button: center,
        tools: tools,
        open: open,
        animation: CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        ),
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
  const _Wheel({
    required this.button,
    required this.tools,
    required this.open,
    required this.animation,
  });

  /// The centre of the gear.
  final Offset button;
  final List<TableTool> tools;
  final Set<TableTool> open;
  final Animation<double> animation;

  static const radius = 110.0;
  static const itemSize = 52.0;

  /// How far the hub of the ring goes out from the gear, towards the middle
  /// of the screen (the gear sits in a corner): room for the ring and the
  /// names on each side.
  static const offset = Offset(250, 190);

  /// Room for a name beside the ring ("PNJ rápido", "Documentos").
  static const labelRoom = 160.0;

  /// The first tool on top, the rest clockwise, evenly spaced.
  static double angleOf(int i, int count) => -math.pi / 2 + 2 * math.pi * i / count;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final margin = radius + itemSize / 2 + 8;
        // Sideways the names of the tools on the left and right go out too.
        final side = margin + labelRoom;
        final dx = button.dx < size.width / 2 ? offset.dx : -offset.dx;
        final dy = button.dy < size.height / 2 ? offset.dy : -offset.dy;
        final hub = Offset(
          (button.dx + dx).clamp(side, math.max(side, size.width - side)).toDouble(),
          (button.dy + dy).clamp(margin, math.max(margin, size.height - margin)).toDouble(),
        );
        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final t = animation.value;
            final fade = t.clamp(0.0, 1.0);
            // The hub travels from the gear to the middle of the ring.
            final centre = Offset.lerp(button, hub, fade)!;
            return Stack(
              children: [
                // The rim of the wheel.
                Positioned(
                  left: centre.dx - radius * t,
                  top: centre.dy - radius * t,
                  width: 2 * radius * t,
                  height: 2 * radius * t,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: fade,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: context.tokens.rune, width: 2),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: centre.dx - 24,
                  top: centre.dy - 24,
                  child: Transform.rotate(
                    angle: t * math.pi / 2,
                    child: IgnorePointer(child: _Hub()),
                  ),
                ),
                for (final (i, tool) in tools.indexed) ...[
                  _item(centre, angleOf(i, tools.length), tool, t, fade),
                  _label(size, centre, angleOf(i, tools.length), tool, t, fade),
                ],
              ],
            );
          },
        );
      },
    );
  }

  Widget _item(Offset centre, double angle, TableTool tool, double t, double fade) {
    final at = centre + Offset(math.cos(angle), math.sin(angle)) * radius * t;
    return Positioned(
      left: at.dx - itemSize / 2,
      top: at.dy - itemSize / 2,
      width: itemSize,
      height: itemSize,
      child: Opacity(
        opacity: fade,
        child: _Item(tool: tool, open: open.contains(tool)),
      ),
    );
  }

  /// The name, outside the ring along the same ray: to the right of the
  /// tools on the right, to the left of those on the left, above or below
  /// the ones on top and at the bottom.
  Widget _label(Size size, Offset centre, double angle, TableTool tool, double t, double fade) {
    final dx = math.cos(angle);
    final dy = math.sin(angle);
    final at = centre + Offset(dx, dy) * (radius * t + itemSize / 2 + 6);
    final pill = Opacity(
      opacity: fade,
      child: _Label(text: tool.label),
    );
    if (dx > 0.3) return Positioned(left: at.dx, top: at.dy - 14, child: pill);
    if (dx < -0.3) return Positioned(right: size.width - at.dx, top: at.dy - 14, child: pill);
    return Positioned(
      left: at.dx - 80,
      width: 160,
      top: dy < 0 ? at.dy - 30 : at.dy,
      child: Center(child: pill),
    );
  }
}

class _Hub extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: 48,
      height: 48,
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
        shape: CircleBorder(
          side: BorderSide(color: open ? tokens.arcane : tokens.rune, width: open ? 2 : 1),
        ),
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
