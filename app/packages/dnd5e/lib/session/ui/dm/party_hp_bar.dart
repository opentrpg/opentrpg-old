import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/hp_meter.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../party_models.dart';

class HpBar extends StatelessWidget {
  const HpBar({super.key, required this.member});

  final PartyMember member;

  static const height = 6.0;

  static bool isLow(PartyMember member) {
    final max = member.hitPointsMax < 1 ? 1 : member.hitPointsMax;
    return member.hitPointsCurrent.clamp(0, max) / max <= 0.25;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l = context.l5e;
    final max = member.hitPointsMax < 1 ? 1 : member.hitPointsMax;
    final current = member.hitPointsCurrent.clamp(0, max);
    final temp = member.temporaryHitPoints < 0 ? 0 : member.temporaryHitPoints;
    return Semantics(
      label: l.hpBarLabel,
      value: l.hpBarValue(current, max),
      excludeSemantics: true,
      child: HpMeter(
        key: Key('party-hp-bar-${member.id}'),
        current: current,
        max: max,
        temporary: temp,
        height: height,
        color: isLow(member) ? tokens.blood : tokens.moss,
      ),
    );
  }
}
