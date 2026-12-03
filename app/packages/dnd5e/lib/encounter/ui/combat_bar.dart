import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';
import 'turn_pill.dart';

class CombatBar extends StatelessWidget {
  const CombatBar({
    super.key,
    required this.encounter,
    required this.idleTitle,
    required this.leading,
    required this.toggle,
    required this.fightControls,
    required this.panelOpen,
    required this.onTogglePanel,
    required this.onPrevious,
    required this.onNext,
    required this.onStart,
  });

  final Encounter? encounter;
  final String? idleTitle;
  final Widget? leading;

  final bool toggle;

  final bool fightControls;
  final bool panelOpen;
  final VoidCallback onTogglePanel;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onStart;

  static const height = 56.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final e = encounter;
    final fighting = e != null && !e.isEmpty;
    return Container(
      key: const Key('encounter-bar'),
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: theme.appBarTheme.backgroundColor ?? tokens.stone,
        border: Border(bottom: BorderSide(color: tokens.rune)),
      ),
      child: NavigationToolbar(
        middleSpacing: 12,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?leading,
            if (toggle && (fighting || panelOpen))
              IconButton(
                key: const Key('encounter-toggle-panel'),
                tooltip: panelOpen ? l.encounterHideInitiative : l.encounterShowInitiative,
                onPressed: onTogglePanel,
                icon: Icon(panelOpen ? Icons.menu_open : Icons.menu),
              ),
          ],
        ),
        middle: Text(
          fighting ? l.encounterTitle : idleTitle ?? l.encounterTitle,
          key: const Key('encounter-title'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleLarge,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!fightControls)
              const SizedBox.shrink()
            else if (fighting) ...[
              TurnPill(encounter: e),
              const SizedBox(width: 8),
              OfflineAware(
                builder: (context, canWrite) => IconButton(
                  key: const Key('encounter-previous'),
                  tooltip: l.encounterPreviousTurn,
                  onPressed: canWrite && e.activeCombatantId != null ? onPrevious : null,
                  icon: const Icon(Icons.skip_previous),
                ),
              ),
              OfflineAware(
                builder: (context, canWrite) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Tooltip(
                    message: e.activeCombatantId == null
                        ? l.encounterFirstTurnTooltip
                        : l.encounterNextTurnTooltip,
                    child: FilledButton(
                      key: const Key('encounter-next'),
                      onPressed: canWrite ? onNext : null,
                      child: Text(
                        e.activeCombatantId == null ? l.encounterFirstTurn : l.encounterNextTurn,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ] else if (e != null)
              OfflineAware(
                builder: (context, canWrite) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilledButton.icon(
                    key: const Key('encounter-start'),
                    onPressed: canWrite ? onStart : null,
                    icon: const AppIcon(AppIcons.sword, size: 18),
                    label: Text(l.encounterStart),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
