import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';
import 'attitude_filter.dart';
import 'turn_pill.dart';

enum _AddChoice { creature, group }

class InitiativeToolbar extends StatelessWidget {
  const InitiativeToolbar({
    super.key,
    required this.encounter,
    required this.filter,
    required this.onFilter,
    required this.onPrevious,
    required this.onNext,
    required this.onRoll,
    required this.onEnd,
    required this.onAddCreature,
    required this.onAddGroup,
  });

  static const rowHeight = 36.0;

  final Encounter encounter;
  final Attitude? filter;
  final ValueChanged<Attitude?> onFilter;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onRoll;
  final VoidCallback onEnd;
  final VoidCallback onAddCreature;
  final VoidCallback onAddGroup;

  static final _dense = IconButton.styleFrom(
    minimumSize: const Size.square(rowHeight),
    fixedSize: const Size.square(rowHeight),
    padding: EdgeInsets.zero,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final started = encounter.activeCombatantId != null;
    return OfflineAware(
      builder: (context, canWrite) => Padding(
        key: const Key('initiative-toolbar'),
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: rowHeight,
              child: Row(
                children: [
                  IconButton(
                    key: const Key('encounter-previous'),
                    style: _dense,
                    tooltip: l.encounterPreviousTurn,
                    onPressed: canWrite && started ? onPrevious : null,
                    icon: const Icon(Icons.skip_previous),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: TurnPill(encounter: encounter),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Tooltip(
                    message: started ? l.encounterNextTurnTooltip : l.encounterFirstTurnTooltip,
                    child: FilledButton(
                      key: const Key('encounter-next'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, rowHeight),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: canWrite ? onNext : null,
                      child: Text(started ? l.encounterNextTurn : l.encounterFirstTurn),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: rowHeight,
              child: Row(
                children: [
                  Expanded(
                    child: AttitudeFilter(
                      combatants: encounter.combatants,
                      value: filter,
                      onChanged: onFilter,
                      dense: true,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    key: const Key('encounter-roll'),
                    style: _dense,
                    tooltip:
                        '${l.encounterRollButton}: ${l.encounterRollTooltip(l.encounterShortcutShiftI)}',
                    onPressed: canWrite ? onRoll : null,
                    icon: const AppIcon(AppIcons.dice, size: 22),
                  ),
                  IconButton(
                    key: const Key('encounter-end'),
                    style: _dense,
                    tooltip: l.encounterEnd,
                    onPressed: canWrite ? onEnd : null,
                    icon: const Icon(Icons.stop_circle_outlined),
                  ),
                  PopupMenuButton<_AddChoice>(
                    key: const Key('encounter-add'),
                    tooltip: l.encounterAddMenu,
                    enabled: canWrite,
                    style: _dense,
                    icon: const Icon(Icons.add),
                    onSelected: (choice) => switch (choice) {
                      _AddChoice.creature => onAddCreature(),
                      _AddChoice.group => onAddGroup(),
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        key: const Key('encounter-add-creature'),
                        value: _AddChoice.creature,
                        child: Text(l.encounterAddCreature),
                      ),
                      PopupMenuItem(
                        key: const Key('encounter-add-group'),
                        value: _AddChoice.group,
                        child: Text(l.encounterAddGroup),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
