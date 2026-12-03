import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/hp_meter.dart';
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
    final max = c.hitPointsMax < 1 ? 1 : c.hitPointsMax;
    final current = c.hitPointsCurrent.clamp(0, max);
    final temp = c.temporaryHitPoints < 0 ? 0 : c.temporaryHitPoints;
    return Semantics(
      label: context.l5e.combatantHpBarLabel,
      value: context.l5e.combatantHpBarValue(current, max, temp),
      excludeSemantics: true,
      child: HpMeter(
        key: Key('combatant-hp-bar-${c.id}'),
        current: current,
        max: max,
        temporary: temp,
        height: height,
        color: isLow(c) ? tokens.blood : tokens.moss,
      ),
    );
  }
}
