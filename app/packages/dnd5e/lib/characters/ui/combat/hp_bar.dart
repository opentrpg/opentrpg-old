import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/hp_meter.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';

class HpBar extends StatelessWidget {
  const HpBar({super.key, required this.fraction, required this.current, required this.max});

  final double fraction;
  final int current;
  final int max;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      label: context.l5e.vitalsBarLabel,
      value: context.l5e.vitalsBarValue(current, max),
      excludeSemantics: true,
      child: HpMeter(
        key: const Key('hp-bar'),
        current: current,
        max: max,
        height: 12,
        color: fraction <= .25 ? tokens.blood : tokens.moss,
      ),
    );
  }
}
