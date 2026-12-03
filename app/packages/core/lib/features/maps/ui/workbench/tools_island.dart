import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/theme/typography.dart';
import '../../../../l10n/core_l10n.dart';
import '../fog_shape_controls.dart';
import 'fog_brush.dart';
import 'table_islands.dart';
import 'table_shortcuts.dart';

class ToolsIsland extends StatelessWidget {
  const ToolsIsland({
    super.key,
    required this.compact,
    required this.tool,
    required this.brush,
    required this.editable,
    required this.onTool,
    required this.onHelp,
  });

  final bool compact;
  final MapTool tool;
  final FogBrush? brush;
  final bool editable;
  final ValueChanged<MapTool> onTool;
  final VoidCallback onHelp;

  static const _icons = {
    MapTool.move: AppIcons.hand,
    MapTool.pin: AppIcons.pin,
    MapTool.reveal: AppIcons.eye,
    MapTool.cover: AppIcons.fog,
  };

  static String _key(MapTool tool) => tableShortcuts
      .firstWhere(
        (s) =>
            s.command ==
            switch (tool) {
              MapTool.move => TableCommand.move,
              MapTool.pin => TableCommand.newPin,
              MapTool.reveal => TableCommand.reveal,
              MapTool.cover => TableCommand.cover,
            },
      )
      .keyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final brush = this.brush;
    final status = switch (brush?.status) {
      FogSaveStatus.pending => l10n.mapsToolsUnsaved,
      FogSaveStatus.saving => l10n.mapsToolsSaving,
      FogSaveStatus.saved => l10n.mapsToolsSaved,
      _ => null,
    };
    final undo = brush != null && brush.canUndo ? brush.undo : null;
    return TableIsland(
      key: const Key('island-tools'),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedButton<MapTool>(
              showSelectedIcon: false,
              segments: [
                for (final t in MapTool.values)
                  ButtonSegment(
                    value: t,
                    icon: AppIcon(_icons[t]!),
                    label: compact ? null : Text(t.labelIn(l10n), key: Key('tool-${t.name}')),
                    tooltip: '${t.labelIn(l10n)} (${_key(t)})',
                    enabled: t == MapTool.move || editable,
                  ),
              ],
              selected: {tool},
              onSelectionChanged: (selection) => onTool(selection.first),
            ),
            if (brush != null && tool.paintsFog) ...[
              const SizedBox(width: 8),
              FogShapeSelector(brush: brush, compact: compact),
            ],
            if (brush != null && tool.paintsFog && brush.shape == FogShape.brush) ...[
              const SizedBox(width: 8),
              IconButton(
                key: const Key('brush-smaller'),
                tooltip: l10n.mapsToolsSmallerTooltip,
                onPressed: brush.shrink,
                icon: const Icon(Icons.remove),
              ),
              Text(
                '${brush.size.round()} px',
                key: const Key('brush-size'),
                style: theme.textTheme.labelLarge?.merge(AppTypography.numeric),
              ),
              IconButton(
                key: const Key('brush-bigger'),
                tooltip: l10n.mapsToolsBiggerTooltip,
                onPressed: brush.grow,
                icon: const Icon(Icons.add),
              ),
            ],
            if (brush != null && editable) ...[
              const SizedBox(width: 8),
              CoverAllButton(brush: brush, compact: compact),
            ],
            const SizedBox(width: 8),
            Tooltip(
              message: l10n.mapsToolsUndoTooltip,
              child: compact
                  ? TextButton(
                      key: const Key('tool-undo'),
                      onPressed: undo,
                      child: const AppIcon(AppIcons.undo),
                    )
                  : TextButton.icon(
                      key: const Key('tool-undo'),
                      onPressed: undo,
                      icon: const AppIcon(AppIcons.undo),
                      label: Text(l10n.mapsToolsUndo),
                    ),
            ),
            if (status != null) ...[
              const SizedBox(width: 8),
              Text(
                status,
                key: const Key('fog-status'),
                style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
              ),
            ],
            IconButton(
              key: const Key('table-help'),
              tooltip: l10n.mapsToolsHelp,
              onPressed: onHelp,
              icon: const Icon(Icons.keyboard_outlined),
            ),
          ],
        ),
      ),
    );
  }
}
