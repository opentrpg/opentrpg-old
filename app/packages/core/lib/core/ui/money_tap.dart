import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import '../systems/game_system_ui.dart';
import 'breakdown.dart';
import 'breakdown_sheet.dart';

class MoneyTap extends StatelessWidget {
  const MoneyTap({
    super.key,
    required this.minorUnits,
    required this.system,
    required this.child,
  });

  final int minorUnits;
  final GameSystemUi system;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final coins = system.moneyBreakdown(minorUnits);
    if (coins.isEmpty) return child;
    final l = context.l10n;
    return Semantics(
      button: true,
      hint: l.moneyBreakdownHint,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => showBreakdownSheet(
          context,
          title: l.moneyBreakdownTitle,
          breakdown: const ValueBreakdown(),
          totalText: system.formatMoney(minorUnits),
          lines: coins,
        ),
        child: child,
      ),
    );
  }
}
