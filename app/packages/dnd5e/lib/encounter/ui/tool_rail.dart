import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/table_islands.dart';

/// The tools of the table, each in its own floating window, with the key
/// that opens it on the map table.
enum TableTool {
  initiative('Iniciativa', AppIcons.sword, 'I', LogicalKeyboardKey.keyI),
  characters('Personajes', AppIcons.users, 'P', LogicalKeyboardKey.keyP),
  documents('Documentos', AppIcons.scroll, 'D', LogicalKeyboardKey.keyD),
  npc('PNJ rápido', AppIcons.hood, 'G', LogicalKeyboardKey.keyG);

  const TableTool(this.label, this.icon, this.keyLabel, this.key);

  final String label;
  final AppIcons icon;
  final String keyLabel;
  final LogicalKeyboardKey key;

  static TableTool? ofKey(LogicalKeyboardKey key) {
    for (final tool in values) {
      if (tool.key == key) return tool;
    }
    return null;
  }
}

/// The bar of tools of the table: a narrow island on the left edge of the
/// map with a round button per tool (the open ones with an arcane ring).
/// A click opens the window in front, or closes it when it is already in
/// front ([onPick] decides). The island folds into one button.
class ToolRail extends StatelessWidget {
  const ToolRail({
    super.key,
    required this.tools,
    required this.open,
    required this.onPick,
    required this.folded,
    required this.onFold,
    this.footer,
  });

  final List<TableTool> tools;

  /// The tools whose window is open.
  final Set<TableTool> open;
  final ValueChanged<TableTool> onPick;
  final bool folded;
  final ValueChanged<bool> onFold;

  /// Below the tools (the help of the table).
  final Widget? footer;

  static const buttonSize = 44.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (folded) {
      return TableIsland(
        key: const Key('tool-rail-folded'),
        padding: const EdgeInsets.all(4),
        child: IconButton(
          key: const Key('tool-rail-unfold'),
          tooltip: 'Mostrar las herramientas',
          onPressed: () => onFold(false),
          icon: Icon(
            Icons.chevron_right,
            color: open.isEmpty ? tokens.bone : tokens.arcaneText,
          ),
        ),
      );
    }
    return TableIsland(
      key: const Key('tool-rail'),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final tool in tools)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: _RailButton(tool: tool, open: open.contains(tool), onTap: () => onPick(tool)),
            ),
          if (footer != null) ...[
            const SizedBox(height: 2),
            SizedBox(width: buttonSize - 12, child: Divider(height: 9, color: tokens.rune)),
            footer!,
          ],
          IconButton(
            key: const Key('tool-rail-fold'),
            tooltip: 'Plegar las herramientas',
            visualDensity: VisualDensity.compact,
            onPressed: () => onFold(true),
            icon: Icon(Icons.chevron_left, size: 20, color: tokens.boneMuted),
          ),
        ],
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({required this.tool, required this.open, required this.onTap});

  final TableTool tool;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tooltip(
      message: '${tool.label} · ${tool.keyLabel}',
      preferBelow: false,
      child: Semantics(
        button: true,
        toggled: open,
        label: tool.label,
        child: Material(
          color: open ? tokens.arcane.withValues(alpha: 0.25) : tokens.stoneRaised,
          shape: CircleBorder(
            side: BorderSide(color: open ? tokens.arcane : tokens.rune, width: open ? 2 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('tool-rail-${tool.name}'),
            onTap: onTap,
            child: SizedBox.square(
              dimension: ToolRail.buttonSize,
              child: Center(child: AppIcon(tool.icon, size: 22, color: tokens.bone)),
            ),
          ),
        ),
      ),
    );
  }
}
