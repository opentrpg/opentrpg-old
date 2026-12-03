import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';

import '../../models.dart';

String attackDamageExpression(
  CombatAttack attack, {
  required bool twoHanded,
  required bool critical,
  required int rageBonus,
  required PowerAttack? power,
}) {
  final base = twoHanded && attack.versatileDamage != null
      ? attack.versatileDamage!
      : attack.damage;
  final parsed = DiceExpression.tryParse(base);
  var expression = parsed != null && critical ? parsed.doubleDice().toString() : base;
  if (rageBonus != 0) expression += bonusSuffix(rageBonus);
  if (power != null) expression += bonusSuffix(power.damageBonus);
  return expression;
}
