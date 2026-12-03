import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/resin.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';

class CombatantHpBar extends StatelessWidget {
  const CombatantHpBar({super.key, required this.combatant, this.height = 6});

  final Combatant combatant;
  final double height;

  static bool isLow(Combatant c) {
    final max = c.hitPointsMax < 1 ? 1 : c.hitPointsMax;
    return c.hitPointsCurrent.clamp(0, max) / max <= 0.25;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final c = combatant;
    final current = c.hitPointsCurrent.clamp(0, c.hitPointsMax < 1 ? 1 : c.hitPointsMax);
    final temp = c.temporaryHitPoints < 0 ? 0 : c.temporaryHitPoints;
    final max = c.hitPointsMax < 1 ? 1 : c.hitPointsMax;
    final missing = max - current;
    return Semantics(
      label: context.l5e.combatantHpBarLabel,
      value: context.l5e.combatantHpBarValue(current, max, temp),
      child: ClipRRect(
        key: Key('combatant-hp-bar-${c.id}'),
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: ColoredBox(
            color: tokens.stoneRaised,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (current > 0)
                  Expanded(
                    flex: current,
                    child: isLow(c)
                        ? ColoredBox(color: tokens.blood, child: const SizedBox.expand())
                        : const ResinSurface(shape: RoundedRectangleBorder(), seed: 7),
                  ),
                if (temp > 0)
                  Expanded(
                    flex: temp,
                    child: ColoredBox(color: tokens.arcane, child: const SizedBox.expand()),
                  ),
                if (missing > 0) Spacer(flex: missing),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
