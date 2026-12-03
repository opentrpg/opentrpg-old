import 'dart:math';

import 'dice_parser.dart';
import 'dice_piece.dart';
import 'dice_result.dart';
import 'dice_syntax.dart';

export 'dice_piece.dart';
export 'dice_result.dart';
export 'dice_syntax.dart';

class DiceExpression {
  const DiceExpression(this.pieces);

  final List<DicePiece> pieces;

  factory DiceExpression.parse(String input, [DiceSyntax syntax = const DiceSyntax.plain()]) =>
      DiceExpression(parseDicePieces(input, syntax));

  static DiceExpression? tryParse(String input, [DiceSyntax syntax = const DiceSyntax.plain()]) {
    try {
      return DiceExpression.parse(input, syntax);
    } on FormatException {
      return null;
    }
  }

  @override
  String toString() {
    final buffer = StringBuffer();
    for (var i = 0; i < pieces.length; i++) {
      final p = pieces[i];
      if (i == 0) {
        if (p.sign < 0) buffer.write('-');
      } else {
        buffer.write(p.sign < 0 ? '-' : '+');
      }
      buffer.write(p.body);
    }
    return buffer.toString();
  }

  DiceResult roll([Random? random]) {
    final rng = random ?? Random();
    final results = <PieceResult>[];
    var total = 0;
    for (final piece in pieces) {
      if (piece.isConstant) {
        final value = piece.sign * piece.constant;
        results.add(PieceResult(piece: piece, dice: const [], subtotal: value));
        total += value;
        continue;
      }
      final rolled = <({int value, int? from})>[];
      for (var i = 0; i < piece.count; i++) {
        var value = rng.nextInt(piece.sides) + 1;
        int? from;
        final threshold = piece.rerollAtMost;
        if (threshold != null && value <= threshold) {
          from = value;
          value = rng.nextInt(piece.sides) + 1;
        }
        rolled.add((value: value, from: from));
      }
      final kept = List<bool>.filled(rolled.length, true);
      final keepHigh = piece.keepHighest;
      final keepLow = piece.keepLowest;
      if (keepHigh != null || keepLow != null) {
        final order = List<int>.generate(rolled.length, (i) => i)
          ..sort((a, b) {
            final byValue = rolled[a].value.compareTo(rolled[b].value);
            final cmp = keepHigh != null ? -byValue : byValue;
            return cmp != 0 ? cmp : a.compareTo(b);
          });
        final keep = keepHigh ?? keepLow!;
        for (var i = keep; i < order.length; i++) {
          kept[order[i]] = false;
        }
      }
      final dice = [
        for (var i = 0; i < rolled.length; i++)
          DieResult(
            sides: piece.sides,
            value: rolled[i].value,
            rerolledFrom: rolled[i].from,
            kept: kept[i],
          ),
      ];
      final sum = dice.where((d) => d.kept).fold<int>(0, (s, d) => s + d.value);
      results.add(PieceResult(piece: piece, dice: dice, subtotal: piece.sign * sum));
      total += piece.sign * sum;
    }
    return DiceResult(expression: this, pieces: results, total: total);
  }

  DiceExpression doubleDice() => DiceExpression([for (final p in pieces) p.doubled()]);

  DiceExpression withAdvantage(AdvantageMode mode, DiceSyntax syntax) {
    final sides = syntax.advantageSides;
    if (mode == AdvantageMode.normal || sides == null) return this;
    final index = pieces.indexWhere(
      (p) =>
          p.sides == sides &&
          p.count == 1 &&
          p.advantage == AdvantageMode.normal &&
          p.rerollAtMost == null,
    );
    if (index < 0) return this;
    return DiceExpression([
      for (var i = 0; i < pieces.length; i++)
        i == index ? DicePiece.advantage(mode, sides: sides, sign: pieces[i].sign) : pieces[i],
    ]);
  }
}

String bonusSuffix(int bonus) => bonus == 0 ? '' : (bonus > 0 ? '+$bonus' : '$bonus');
