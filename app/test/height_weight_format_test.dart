import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/domain/height_weight.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'dice_test.dart' show SequenceRandom;
import 'height_weight_fixtures.dart';

void main() {
  final l = lookupDnd5eLocalizations(const Locale('en'));

  group('format', () {
    test('height in feet and inches with centimeters; weight in pounds with kilos', () {
      expect(formatHeight(67), '5\' 7" (170 cm)');
      expect(formatHeight(48), '4\' 0" (122 cm)');
      expect(formatWeight(165), '165 lb (75 kg)');
      expect(formatWeight(35), '35 lb (16 kg)');
      expect(formatHeightAndWeight(67, 165), '5\' 7" (170 cm) · 165 lb (75 kg)');
      expect(formatHeightAndWeight(67, null), '5\' 7" (170 cm)');
      expect(formatHeightAndWeight(null, 165), '165 lb (75 kg)');
      expect(formatHeightAndWeight(null, null), isNull);
    });

    test('the table is described as in the race detail', () {
      expect(describeHeightWeightTable(l, folkTable), 'base 4\' 2" + 2d8; 100 lb × 2d4');
    });

    test('the roll adds the height and multiplies the same roll by the weight one', () {
      final roll = rollHeightWeight(folkTable, SequenceRandom.always(4))!;
      expect((roll.heightRoll, roll.weightRoll), (8, 8));
      expect(roll.heightInches, 58);
      expect(roll.weightPounds, 100 + 8 * 8);
      expect(roll.summaryOf(l), 'Height 2d8 = 8 → 4\' 10" · Weight 2d4 = 8 → 164 lb');

      final constant = rollHeightWeight(tallTable, SequenceRandom.always(3))!;
      expect((constant.heightInches, constant.weightPounds), (66, 126));
    });

    test('validates what was typed', () {
      expect(parseMeasure('67', min: 1, max: 200), 67);
      expect(parseMeasure('', min: 1, max: 200), isNull);
      expect(parseMeasure('0', min: 1, max: 200), isNull);
      expect(measureError('', min: 1, max: 200, label: 'The height', unit: 'inches'), isNull);
      expect(
        measureError('201', min: 1, max: 200, label: 'The height', unit: 'inches'),
        'The height must be a whole number between 1 and 200 inches',
      );
    });
  });
}
