import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../l10n/core_l10n.dart';
import 'workbench/fog_brush.dart';

class FogShapeSelector extends StatelessWidget {
  const FogShapeSelector({super.key, required this.brush, this.compact = false});

  final FogBrush brush;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SegmentedButton<FogShape>(
      key: const Key('fog-shape'),
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: FogShape.rectangle,
          icon: const Icon(Icons.crop_square),
          tooltip: l10n.mapsFogShapeRectangle,
          label: compact
              ? null
              : Text(l10n.mapsFogShapeRectangle, key: const Key('fog-shape-rectangle')),
        ),
        ButtonSegment(
          value: FogShape.brush,
          icon: const AppIcon(AppIcons.quill),
          tooltip: l10n.mapsFogShapeBrush,
          label: compact ? null : Text(l10n.mapsFogShapeBrush, key: const Key('fog-shape-brush')),
        ),
      ],
      selected: {brush.shape},
      onSelectionChanged: (selection) => brush.selectShape(selection.first),
    );
  }
}

class CoverAllButton extends StatelessWidget {
  const CoverAllButton({super.key, required this.brush, this.compact = false});

  final FogBrush brush;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.mapsFogCoverAll;
    return Tooltip(
      message: label,
      child: compact
          ? TextButton(
              key: const Key('fog-cover-all'),
              onPressed: brush.coverAll,
              child: const AppIcon(AppIcons.fog),
            )
          : TextButton.icon(
              key: const Key('fog-cover-all'),
              onPressed: brush.coverAll,
              icon: const AppIcon(AppIcons.fog),
              label: Text(label),
            ),
    );
  }
}
