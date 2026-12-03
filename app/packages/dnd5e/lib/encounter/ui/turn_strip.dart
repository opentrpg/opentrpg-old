import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';
import 'initiative_column.dart';
import 'turn_pill.dart';

class TurnStrip extends StatelessWidget {
  const TurnStrip({
    super.key,
    required this.encounter,
    required this.onPrevious,
    required this.onNext,
  });

  final Encounter encounter;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final started = encounter.activeCombatantId != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: TurnPill(encounter: encounter),
            ),
          ),
          const SizedBox(height: 8),
          OfflineAware(
            builder: (context, canWrite) => Row(
              children: [
                IconButton(
                  key: const Key('encounter-previous'),
                  tooltip: l.encounterPreviousTurn,
                  onPressed: canWrite && started ? onPrevious : null,
                  icon: const Icon(Icons.skip_previous),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Tooltip(
                    message: started ? l.encounterNextTurnTooltip : l.encounterFirstTurnTooltip,
                    child: FilledButton(
                      key: const Key('encounter-next'),
                      style: encounterAddButtonStyle,
                      onPressed: canWrite ? onNext : null,
                      child: Text(started ? l.encounterNextTurn : l.encounterFirstTurn),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
