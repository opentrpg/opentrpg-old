import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/features/dice/domain/roll_detail.dart';

void main() {
  const outcomes = [
    RollOutcome(key: 'critical', tone: RollTone.success, label: 'Critical!'),
    RollOutcome(key: 'fumble', tone: RollTone.failure, label: 'Fumble'),
  ];

  test('a critical roll survives build and parse', () {
    final raw = RollDetail.build(total: 25, breakdown: '1d20+5 → [20] + 5', outcome: 'critical');
    expect(raw, '25 · critical · 1d20+5 → [20] + 5');
    final roll = RollDetail.parse(raw, outcomes);
    expect((roll.total, roll.outcome?.key), ('25', 'critical'));
    expect(roll.rest, '1d20+5 → [20] + 5');
    expect(roll.describe(), 'Critical! · 1d20+5 → [20] + 5');
  });

  test('a fumble keeps its marker out of the visible rest', () {
    final roll = RollDetail.parse(
      RollDetail.build(total: 6, breakdown: 'x', outcome: 'fumble'),
      outcomes,
    );
    expect((roll.total, roll.outcome?.key, roll.rest), ('6', 'fumble', 'x'));
    expect(roll.describe(), 'Fumble · x');
  });

  test('a plain roll has no marker and a missing detail parses empty', () {
    final roll = RollDetail.parse(RollDetail.build(total: 7, breakdown: '1d20 → [7]'), outcomes);
    expect((roll.outcome, roll.rest), (null, '1d20 → [7]'));
    expect(RollDetail.parse(null, outcomes).total, '');
  });

  test('a marker the system does not know stays in the visible rest', () {
    final roll = RollDetail.parse('9 · critical · x', const []);
    expect((roll.outcome, roll.rest), (null, 'critical · x'));
  });
}
