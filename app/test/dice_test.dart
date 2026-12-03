import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_dnd5e/dice/d20_rolls.dart';

import 'helpers/dice_helpers.dart';

export 'helpers/dice_helpers.dart';

void main() {
  final syntax = dnd5eDiceSyntax;

  group('DiceExpression.parse', () {
    test('2d6+3 da entre 5 y 15 con un generador fijo y con uno aleatorio', () {
      final fixed = DiceExpression.parse('2d6+3').roll(SequenceRandom.always(4));
      expect(fixed.total, 11);
      expect(fixed.pieces.first.dice.map((d) => d.value), [4, 4]);

      final random = Random(42);
      for (var i = 0; i < 300; i++) {
        final total = DiceExpression.parse('2d6+3').roll(random).total;
        expect(total, inInclusiveRange(5, 15));
      }
    });

    test('4d6kh3 descarta el más bajo y no pasa de 18', () {
      final result = DiceExpression.parse('4d6kh3').roll(SequenceRandom([6, 6, 6, 1]));
      expect(result.total, 18);
      final dice = result.pieces.single.dice;
      expect(dice, hasLength(4));
      expect(dice.where((d) => d.kept), hasLength(3));
      expect(dice.singleWhere((d) => !d.kept).value, 1);

      final random = Random(7);
      for (var i = 0; i < 300; i++) {
        expect(DiceExpression.parse('4d6kh3').roll(random).total, inInclusiveRange(3, 18));
      }
      expect(DiceExpression.parse('4d6kl1').roll(SequenceRandom([5, 2, 6, 3])).total, 2);
    });

    test('adv muestra dos d20 y toma el mayor; dis, el menor', () {
      final adv = DiceExpression.parse('adv', syntax).roll(SequenceRandom([5, 17]));
      final dice = adv.pieces.single.dice;
      expect(dice.map((d) => d.value), [5, 17]);
      expect(dice.map((d) => d.sides), [20, 20]);
      expect(adv.total, 17);
      expect(dice.firstWhere((d) => d.kept).value, 17);

      final dis = DiceExpression.parse('dis+2', syntax).roll(SequenceRandom([5, 17]));
      expect(dis.total, 7);
      expect(DiceExpression.parse('adv-1', syntax).toString(), 'adv-1');
      expect(DiceExpression.parse('1d20adv', syntax).toString(), 'adv');
      expect(() => DiceExpression.parse('adv'), throwsFormatException);
      expect(() => DiceExpression.parse('1d20adv'), throwsFormatException);
    });

    test('r2 repite una vez los 1 y los 2', () {
      final result = DiceExpression.parse('3d6r2').roll(SequenceRandom([1, 5, 6, 2, 2]));
      final dice = result.pieces.single.dice;
      expect(dice.map((d) => d.value), [5, 6, 2]);
      expect(dice.map((d) => d.rerolledFrom), [1, null, 2]);
      expect(result.total, 13);
      expect(result.breakdown, '[1>5 6 2>2]');
    });

    test('varias piezas, signos y desglose', () {
      final expression = DiceExpression.parse(' 1d8 + 1d6 + 3 ');
      expect(expression.toString(), '1d8+1d6+3');
      final result = expression.roll(SequenceRandom([8, 6]));
      expect(result.total, 17);
      expect(result.breakdown, '[8] + [6] + 3');

      final minus = DiceExpression.parse('2d4-1').roll(SequenceRandom.always(1));
      expect(minus.total, 1);
      expect(DiceExpression.parse('-1d4+10').roll(SequenceRandom.always(4)).total, 6);
      expect(DiceExpression.parse('d20').toString(), '1d20');
      expect(DiceExpression.parse('4D6KH3').toString(), '4d6kh3');
    });

    test('una expresión inválida lanza FormatException con un mensaje en español', () {
      final cases = {
        '': 'Type a dice expression',
        'abc': 'is not a valid part',
        '2d': 'is not a valid part',
        'd': 'is not a valid part',
        '1d0': 'between 2 and 1000 sides',
        '0d6': 'between 1 and 100 dice',
        '2d6++3': 'incomplete',
        '2d6+': 'incomplete',
        '4d6kh5': 'between 1 and 4 dice',
        '4d6kh': 'needs a number',
        '4d6kh1kl1': 'cannot combine',
        '3d6r6': 'must be between 1 and 5',
        '2d6adv': 'only apply to a d20',
        '1d20foo': 'unknown modifier',
      };
      for (final entry in cases.entries) {
        expect(
          () => DiceExpression.parse(entry.key, syntax),
          throwsA(
            isA<FormatException>().having((e) => e.message, 'message', contains(entry.value)),
          ),
          reason: 'expresión "${entry.key}"',
        );
      }
      expect(DiceExpression.tryParse('nope'), isNull);
      expect(DiceExpression.tryParse('1d4'), isNotNull);
    });

    test('crítico y pifia solo con un único d20', () {
      DiceResult roll(String text, List<int> faces) =>
          DiceExpression.parse(text, syntax).roll(SequenceRandom(faces));

      expect(isNaturalCritical(roll('1d20+5', [20])), isTrue);
      expect(isNaturalFumble(roll('1d20+5', [1])), isTrue);
      expect(isNaturalCritical(roll('1d20+5', [10])), isFalse);
      expect(isNaturalCritical(roll('adv', [3, 20])), isTrue);
      expect(isNaturalFumble(roll('adv', [1, 1])), isTrue);
      expect(isNaturalFumble(roll('adv', [1, 12])), isFalse);
      expect(isNaturalFumble(roll('dis', [1, 20])), isTrue);
      expect(isNaturalCritical(roll('1d20+1d4', [20, 2])), isTrue);
      expect(isNaturalCritical(roll('2d20', [20, 20])), isFalse);
      expect(isNaturalCritical(roll('1d20+1d20', [20, 20])), isFalse);
      expect(isNaturalCritical(roll('1d12', [12])), isFalse);
      expect(isNaturalCritical(roll('1d20+5', [19]), 19), isTrue);
      expect(isNaturalCritical(roll('1d20+5', [19]), 20), isFalse);
      expect(isNaturalCritical(roll('1d20+5', [18]), 19), isFalse);
      expect(isNaturalCritical(roll('2d20', [19, 19]), 19), isFalse);
    });

    test('doubleDice duplica los dados y deja las constantes', () {
      expect(DiceExpression.parse('1d8+3').doubleDice().toString(), '2d8+3');
      expect(DiceExpression.parse('1d8+1d6+2').doubleDice().toString(), '2d8+2d6+2');
      expect(DiceExpression.parse('2d6r2').doubleDice().toString(), '4d6r2');
      expect(DiceExpression.parse('adv', syntax).doubleDice().toString(), 'adv');
    });

    test('withAdvantage cambia el primer 1d20 y d20Expression compone ataques', () {
      expect(
        DiceExpression.parse('1d20+5').withAdvantage(AdvantageMode.advantage, syntax).toString(),
        'adv+5',
      );
      expect(
        DiceExpression.parse('1d20+1d4')
            .withAdvantage(AdvantageMode.disadvantage, syntax)
            .toString(),
        'dis+1d4',
      );
      expect(
        DiceExpression.parse('2d6').withAdvantage(AdvantageMode.advantage, syntax).toString(),
        '2d6',
      );
      expect(d20Expression(5), '1d20+5');
      expect(d20Expression(-1, mode: AdvantageMode.disadvantage), 'dis-1');
      expect(d20Expression(0, mode: AdvantageMode.advantage), 'adv');
    });
  });
}
