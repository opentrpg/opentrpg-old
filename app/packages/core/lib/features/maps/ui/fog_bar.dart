import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import 'fog_shape_controls.dart';
import 'workbench/fog_brush.dart';

class FogBar extends StatelessWidget {
  const FogBar({
    super.key,
    required this.brush,
    required this.tool,
    required this.onTool,
    required this.onDone,
  });

  final FogBrush brush;
  final MapTool tool;
  final ValueChanged<MapTool> onTool;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final status = switch (brush.status) {
      FogSaveStatus.pending => l10n.mapsFogBarUnsaved,
      FogSaveStatus.saving => l10n.mapsFogBarSaving,
      FogSaveStatus.saved => l10n.mapsFogBarSaved,
      FogSaveStatus.idle => null,
    };
    return Material(
      key: const Key('map-fog-bar'),
      color: tokens.stoneRaised.withValues(alpha: 0.94),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: tokens.rune.withValues(alpha: 0.8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            SegmentedButton<MapTool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: MapTool.cover,
                  icon: const AppIcon(AppIcons.fog),
                  label: Text(l10n.mapsFogBarCover, key: const Key('map-fog-cover')),
                ),
                ButtonSegment(
                  value: MapTool.reveal,
                  icon: const AppIcon(AppIcons.eye),
                  label: Text(l10n.mapsFogBarReveal, key: const Key('map-fog-reveal')),
                ),
              ],
              selected: {tool},
              onSelectionChanged: (selection) => onTool(selection.first),
            ),
            FogShapeSelector(brush: brush),
            if (brush.shape == FogShape.brush)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    key: const Key('map-fog-smaller'),
                    tooltip: l10n.mapsFogBarSmaller,
                    onPressed: brush.shrink,
                    icon: const Icon(Icons.remove),
                  ),
                  Text(
                    '${brush.size.round()} px',
                    key: const Key('map-fog-size'),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  IconButton(
                    key: const Key('map-fog-bigger'),
                    tooltip: l10n.mapsFogBarBigger,
                    onPressed: brush.grow,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            CoverAllButton(brush: brush),
            TextButton.icon(
              key: const Key('map-fog-undo'),
              onPressed: brush.canUndo ? brush.undo : null,
              icon: const AppIcon(AppIcons.undo),
              label: Text(l10n.mapsFogBarUndo),
            ),
            if (status != null)
              Text(
                status,
                key: const Key('map-fog-status'),
                style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
              ),
            FilledButton(
              key: const Key('map-fog-done'),
              onPressed: onDone,
              child: Text(l10n.mapsFogBarDone),
            ),
          ],
        ),
      ),
    );
  }
}
