import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../l10n/core_l10n.dart';
import 'table_islands.dart';

List<Widget> liveIndicator(BuildContext context, {required bool showBadge}) {
  final tokens = context.tokens;
  return [
    Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          key: const Key('table-live-border'),
          decoration: BoxDecoration(border: Border.all(color: tokens.moss, width: 3)),
        ),
      ),
    ),
    if (showBadge)
      Positioned(
        top: 16,
        left: 0,
        right: 0,
        child: Center(
          child: TableIsland(
            key: const Key('table-live'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 10, color: tokens.moss),
                const SizedBox(width: 8),
                Text(
                  context.l10n.mapsTableLive,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(color: tokens.mossText),
                ),
              ],
            ),
          ),
        ),
      ),
  ];
}
