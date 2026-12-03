import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';

class TurnPill extends StatelessWidget {
  const TurnPill({super.key, required this.encounter});

  final Encounter encounter;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final active = encounter.active;
    return Container(
      key: const Key('encounter-turn'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: tokens.stoneRaised,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tokens.rune),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: l.encounterRound(encounter.round)),
            if (active != null) ...[
              TextSpan(text: ' · ${l.encounterTurnOf} '),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: ReservedGold(
                  reason: GoldReason.turn,
                  child: Text(
                    active.displayName,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: tokens.oldGoldText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ] else
              TextSpan(
                text:
                    ' · ${l.encounterTurnPending(encounter.combatants.where((c) => c.initiative == null).length)}',
              ),
          ],
        ),
        style: theme.textTheme.labelLarge?.merge(AppTypography.numeric),
      ),
    );
  }
}
