import '../../l10n/core_localizations.dart';
import 'requirement.dart';

enum RechargeKind {
  shortRest('ShortRest'),
  longRest('LongRest'),
  dawn('Dawn'),
  day('Day'),
  scene('Scene'),
  session('Session'),
  turnStart('TurnStart'),
  roundStart('RoundStart'),
  initiative('Initiative'),
  never('Never'),
  custom('Custom');

  const RechargeKind(this.apiValue);

  final String apiValue;

  String labelOf(CoreLocalizations l) => switch (this) {
    shortRest => l.rechargeShortRest,
    longRest => l.rechargeLongRest,
    dawn => l.rechargeDawn,
    day => l.rechargeDay,
    scene => l.rechargeScene,
    session => l.rechargeSession,
    turnStart => l.rechargeTurnStart,
    roundStart => l.rechargeRoundStart,
    initiative => l.rechargeInitiative,
    never => l.rechargeNever,
    custom => l.rechargeCustom,
  };

  static RechargeKind? maybeFromApi(Object? value) {
    for (final kind in values) {
      if (kind.apiValue == value) return kind;
    }
    return null;
  }
}

String rechargeLabelOf(CoreLocalizations l, String recharge, [String? rechargeText]) {
  final kind = RechargeKind.maybeFromApi(recharge);
  final text = rechargeText?.trim() ?? '';
  if (kind == RechargeKind.custom && text.isNotEmpty) return text;
  return kind?.labelOf(l) ?? recharge;
}

String elementUsesLabel(CoreLocalizations l, ElementUses uses) {
  final recharge = rechargeLabelOf(l, uses.recharge, uses.rechargeText);
  final count = '${l.elementUsesPrefix(uses.current)}${uses.max}';
  return recharge.isEmpty ? count : '$count · $recharge';
}
