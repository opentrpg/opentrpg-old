import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import '../l10n/dnd5e_l10n.dart';

abstract final class Dnd5eRollKind {
  static const attack = 'attack';
  static const deathSave = 'deathSave';
  static const check = 'check';
}

abstract final class Dnd5eRollSystem {
  static const criticalRange = 'criticalRange';
}

DiceSyntax get dnd5eDiceSyntax {
  final l = lookupDnd5eLocalizations(deviceLocale());
  return DiceSyntax.advantage(
    sides: 20,
    advantageError: l.diceErrorAdvantageOnlyD20,
    advantageNote: l.diceAdvantageNote,
  );
}

int? naturalD20(DiceResult result) {
  PieceResult? only;
  for (final p in result.pieces) {
    if (p.piece.sides == 20 && p.piece.keptCount == 1) {
      if (only != null) return null;
      only = p;
    }
  }
  if (only == null) return null;
  return only.dice.firstWhere((d) => d.kept).value;
}

bool isNaturalCritical(DiceResult result, [int criticalRange = 20]) {
  final natural = naturalD20(result);
  return natural != null && natural >= criticalRange;
}

bool isNaturalFumble(DiceResult result) => naturalD20(result) == 1;

String d20Expression(int bonus, {AdvantageMode mode = AdvantageMode.normal}) {
  final base = switch (mode) {
    AdvantageMode.normal => '1d20',
    AdvantageMode.advantage => 'adv',
    AdvantageMode.disadvantage => 'dis',
  };
  return '$base${bonusSuffix(bonus)}';
}
