import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/dice/domain/roll_detail.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';
import 'package:opentrpg_core/l10n/core_localizations_en.dart';

void main() {
  final CoreLocalizations l = CoreLocalizationsEn();

  test('a critical roll survives build and parse', () {
    final raw = RollDetail.build(total: 25, breakdown: '1d20+5 → [20] + 5', critical: true);
    expect(raw, '25 · critical · 1d20+5 → [20] + 5');
    final roll = RollDetail.parse(raw);
    expect((roll.total, roll.critical, roll.fumble), ('25', true, false));
    expect(roll.rest, '1d20+5 → [20] + 5');
    expect(roll.describe(l), 'Critical! · 1d20+5 → [20] + 5');
  });

  test('a fumble keeps its marker out of the visible rest', () {
    final roll = RollDetail.parse(RollDetail.build(total: 6, breakdown: 'x', fumble: true));
    expect((roll.total, roll.critical, roll.fumble, roll.rest), ('6', false, true, 'x'));
    expect(roll.describe(l), 'Fumble · x');
  });

  test('a plain roll has no marker and a missing detail parses empty', () {
    final roll = RollDetail.parse(RollDetail.build(total: 7, breakdown: '1d20 → [7]'));
    expect((roll.critical, roll.fumble, roll.rest), (false, false, '1d20 → [7]'));
    expect(RollDetail.parse(null).total, '');
  });
}
