import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';

import '../helpers/dice_helpers.dart';
import '../support/stress_system/stress_app.dart';
import '../support/stress_system/stress_system.dart';

DiceResult _roll(String expression, List<int> faces) =>
    DiceExpression.parse(expression).roll(SequenceRandom(faces));

void main() {
  const system = StressSystem();

  test('a d6 showing 5 or 6 is a success', () {
    final result = _roll('3d6', [6, 2, 5]);
    expect(system.rollOutcome(result, const RollContext())?.key, 'success');
    expect(system.rollOutcome(result, const RollContext())?.tone, RollTone.success);
    expect(system.rollBadges(result, const RollContext()).single.values, {'count': 2});
    expect(
      system.rollBadgeLabel(system.rollBadges(result, const RollContext()).single.data),
      'Successes: 2',
    );
  });

  test('a pool without fives or sixes has no outcome', () {
    final result = _roll('3d6', [1, 2, 4]);
    expect(system.rollOutcome(result, const RollContext()), isNull);
    expect(system.rollBadges(result, const RollContext()).single.label, 'Successes: 0');
  });

  test('declares a plain system without money, rests or advantage', () {
    expect(system.supportsAdvantage, isFalse);
    expect(system.diceSyntax.hasAdvantage, isFalse);
    expect(system.usesMoney, isFalse);
    expect(system.restOptions, isEmpty);
    expect(system.shopPresets, isEmpty);
    expect(stressGameSystem.items.categories.map((c) => c.key), ['gear']);
    expect(stressGameSystem.items.filters, isEmpty);
    expect(system.formatMeterChange(1, 2, 6), 'stress 1 → 2 / 6');
    expect(stressOf(const {'stress': 9}), stressMax);
  });
}
