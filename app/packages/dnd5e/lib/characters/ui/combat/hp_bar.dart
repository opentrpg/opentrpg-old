import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/resin.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';

class HpBar extends StatelessWidget {
  const HpBar({super.key, required this.fraction, required this.current, required this.max});

  final double fraction;
  final int current;
  final int max;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(6));
    return Semantics(
      label: context.l5e.vitalsBarLabel,
      value: context.l5e.vitalsBarValue(current, max),
      child: ClipRRect(
        key: const Key('hp-bar'),
        borderRadius: radius,
        child: SizedBox(
          height: 12,
          child: ColoredBox(
            color: context.tokens.stoneRaised,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                key: const Key('hp-bar-fill'),
                widthFactor: fraction,
                heightFactor: 1,
                child: ResinSurface(
                  shape: const RoundedRectangleBorder(borderRadius: radius),
                  seed: 7,
                  depth: fraction <= .25 ? 0.7 : 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
