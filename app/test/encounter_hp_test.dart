import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/encounter/hp_change.dart';

void main() {
  group('Hit point change', () {
    test('"-7" is damage, "+5" healing and "t8" temporary hit points', () {
      expect(parseHpEntry('-7'), const HpEntry(HpChangeKind.damage, 7));
      expect(parseHpEntry('−7'), const HpEntry(HpChangeKind.damage, 7));
      expect(parseHpEntry('+5'), const HpEntry(HpChangeKind.heal, 5));
      expect(parseHpEntry('t8'), const HpEntry(HpChangeKind.temporary, 8));
      expect(parseHpEntry(' T + 8 '), const HpEntry(HpChangeKind.temporary, 8));
    });

    test('a number without sign takes the button; without a button it is not valid', () {
      expect(parseHpEntry('7'), isNull);
      expect(parseHpEntry('7', fallback: HpChangeKind.heal), const HpEntry(HpChangeKind.heal, 7));
      expect(parseHpEntry('-7', fallback: HpChangeKind.heal), const HpEntry(HpChangeKind.heal, 7));
      expect(parseHpEntry('0', fallback: HpChangeKind.damage), isNull);
      expect(parseHpEntry('1000', fallback: HpChangeKind.damage), isNull);
      expect(parseHpEntry('abc'), isNull);
    });

    test('5e rules: damage uses temporary first, stops at 0 and healing stops at the maximum', () {
      const damage = HpEntry(HpChangeKind.damage, 7);
      expect(applyHpEntry(current: 10, temporary: 5, max: 16, entry: damage), (
        current: 8,
        temporary: 0,
      ));
      expect(applyHpEntry(current: 3, temporary: 0, max: 16, entry: damage), (
        current: 0,
        temporary: 0,
      ));
      expect(
        applyHpEntry(
          current: 10,
          temporary: 3,
          max: 16,
          entry: const HpEntry(HpChangeKind.heal, 50),
        ),
        (current: 16, temporary: 3),
      );
      expect(
        applyHpEntry(
          current: 10,
          temporary: 5,
          max: 16,
          entry: const HpEntry(HpChangeKind.temporary, 3),
        ),
        (current: 10, temporary: 5),
      );
      expect(
        applyHpEntry(
          current: 10,
          temporary: 5,
          max: 16,
          entry: const HpEntry(HpChangeKind.temporary, 8),
        ),
        (current: 10, temporary: 8),
      );
    });
  });
}
