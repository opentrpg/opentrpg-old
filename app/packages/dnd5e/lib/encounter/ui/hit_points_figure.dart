import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';
import 'combatant_hp_bar.dart';

class HitPointsFigure extends StatelessWidget {
  const HitPointsFigure({super.key, required this.combatant});

  final Combatant combatant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final c = combatant;
    final low = CombatantHpBar.isLow(c);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '${c.hitPointsCurrent}',
          key: Key('sheet-hp-${c.id}'),
          style: theme.textTheme.headlineMedium
              ?.merge(AppTypography.numeric)
              .copyWith(color: low ? tokens.bloodText : null, fontWeight: FontWeight.w700),
        ),
        Text(
          ' ${context.l5e.combatantHpOutOf(c.hitPointsMax)}',
          style: theme.textTheme.titleSmall
              ?.merge(AppTypography.numeric)
              .copyWith(color: tokens.boneMuted),
        ),
        const Spacer(),
        if (c.temporaryHitPoints > 0)
          Text(
            context.l5e.combatantTemporaryFigure(c.temporaryHitPoints),
            key: Key('sheet-temp-${c.id}'),
            style: theme.textTheme.labelLarge
                ?.merge(AppTypography.numeric)
                .copyWith(color: tokens.arcaneText),
          ),
      ],
    );
  }
}
