import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/resin.dart';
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
    final low = isLow(member);
    return Semantics(
      label: l.hpBarLabel,
      value: l.hpBarValue(current, max),
      child: ClipRRect(
        key: Key('party-hp-bar-${member.id}'),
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
                    child: low
                        ? ColoredBox(
                            key: Key('party-hp-low-${member.id}'),
                            color: tokens.blood,
                            child: const SizedBox.expand(),
                          )
                        : ResinSurface(
                            key: Key('party-hp-fill-${member.id}'),
                            shape: const RoundedRectangleBorder(),
                            seed: 7,
                          ),
                  ),
                if (temp > 0)
                  Expanded(
                    flex: temp,
                    child: ColoredBox(
                      key: Key('party-temp-bar-${member.id}'),
                      color: tokens.arcane,
                      child: const SizedBox.expand(),
                    ),
                  ),
                if (max - current > 0) Spacer(flex: max - current),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
