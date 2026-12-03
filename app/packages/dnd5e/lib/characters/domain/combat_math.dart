import '../../l10n/dnd5e_l10n.dart';

({int hp, int temp}) applyDamage({required int hp, required int temp, required int amount}) {
  final absorbed = amount < temp ? amount : temp;
  final rest = amount - absorbed;
  final next = hp - rest;
  return (hp: next < 0 ? 0 : next, temp: temp - absorbed);
}

int applyHealing({required int hp, required int max, required int amount}) {
  final next = hp + amount;
  return max > 0 && next > max ? max : next;
}

int toggleDeathSave(int current, int index) => index + 1 == current ? index : index + 1;

({int successes, int failures, bool revived, String message}) applyDeathSaveRoll({
  required Dnd5eLocalizations l,
  required int natural,
  required int successes,
  required int failures,
  int failuresToDie = 3,
}) {
  if (natural >= 20) {
    return (successes: 0, failures: 0, revived: true, message: l.combatMathNatural20);
  }
  if (natural <= 1) {
    final next = failures + 2 > failuresToDie ? failuresToDie : failures + 2;
    return (
      successes: successes,
      failures: next,
      revived: false,
      message: next >= failuresToDie ? l.combatMathNatural1Dead : l.combatMathNatural1,
    );
  }
  if (natural >= 10) {
    final next = successes + 1 > 3 ? 3 : successes + 1;
    return (
      successes: next,
      failures: failures,
      revived: false,
      message: next >= 3 ? l.combatMathSuccessStable(natural) : l.combatMathSuccess(natural),
    );
  }
  final next = failures + 1 > failuresToDie ? failuresToDie : failures + 1;
  return (
    successes: successes,
    failures: next,
    revived: false,
    message: next >= failuresToDie
        ? l.combatMathFailureDead(natural)
        : l.combatMathFailure(natural),
  );
}
