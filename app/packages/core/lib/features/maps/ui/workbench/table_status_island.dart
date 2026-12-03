import 'package:material_ui/material_ui.dart';

import '../../../../core/projector/table_projector.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/components.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/core_l10n.dart';
import 'table_islands.dart';

class TableStatusIsland extends StatelessWidget {
  const TableStatusIsland({
    super.key,
    required this.width,
    required this.hasTable,
    required this.state,
    required this.live,
    required this.framed,
    required this.viewAsPlayers,
    required this.onViewAsPlayers,
    required this.onBring,
    required this.onPause,
    required this.onPower,
  });

  final double width;
  final bool hasTable;
  final TableProjectorState state;
  final bool live;
  final bool framed;
  final bool viewAsPlayers;
  final VoidCallback onViewAsPlayers;
  final VoidCallback? onBring;
  final VoidCallback onPause;
  final VoidCallback onPower;

  String _status(BuildContext context) {
    final l10n = context.l10n;
    final scene = state.live;
    if (!state.open) return l10n.mapsTableStatusOff;
    if (state.paused) return l10n.mapsTableStatusPaused;
    if (scene == null) return l10n.mapsTableStatusWaiting;
    if (live && framed) return l10n.mapsTableStatusLive(scene.mapName);
    if (live) return l10n.mapsTableStatusLiveReframed(scene.mapName);
    return l10n.mapsTableStatusOn(scene.mapName);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    return SizedBox(
      width: width,
      child: TableIsland(
        key: const Key('island-table'),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasTable) ...[
              Row(
                children: [
                  AppIcon(AppIcons.screen, size: 20, color: tokens.boneMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _status(context),
                      key: const Key('table-status'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: live ? tokens.mossText : tokens.bone,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Tooltip(
                message: l10n.mapsTableBringTooltip,
                child: FilledButton.icon(
                  key: const Key('table-bring'),
                  onPressed: onBring,
                  icon: const AppIcon(AppIcons.cast),
                  label: Text(l10n.mapsTableBring),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: state.paused
                          ? l10n.mapsTableResumeTooltip
                          : l10n.mapsTablePauseTooltip,
                      child: FilledButton.tonalIcon(
                        key: const Key('table-pause'),
                        style: tonalButtonStyle(context),
                        onPressed: state.open ? onPause : null,
                        icon: Icon(state.paused ? Icons.play_arrow : Icons.pause),
                        label: Text(state.paused ? l10n.mapsTableResume : l10n.mapsTablePause),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: state.open ? l10n.mapsTableCloseTooltip : l10n.mapsTableOpenTooltip,
                    child: TextButton(
                      key: const Key('table-power'),
                      onPressed: onPower,
                      child: Text(state.open ? l10n.mapsTableTurnOff : l10n.mapsTableTurnOn),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
            ],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilterChip(
                key: const Key('map-view-as-players'),
                label: Text(l10n.mapsTableViewAsPlayers),
                tooltip: l10n.mapsTableViewAsPlayersTooltip,
                selected: viewAsPlayers,
                onSelected: (_) => onViewAsPlayers(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
