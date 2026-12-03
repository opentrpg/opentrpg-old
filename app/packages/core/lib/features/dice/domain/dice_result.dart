import 'dice_expression.dart';

class DiceResult {
  const DiceResult({required this.expression, required this.pieces, required this.total});

  final DiceExpression expression;
  final List<PieceResult> pieces;
  final int total;

  int? get d20Value {
    PieceResult? only;
    for (final p in pieces) {
      if (p.piece.isD20Roll) {
        if (only != null) return null;
        only = p;
      }
    }
    if (only == null) return null;
    return only.dice.firstWhere((d) => d.kept).value;
  }

  bool get isCritical => d20Value == 20;

  bool isCriticalFrom(int criticalRange) {
    final natural = d20Value;
    return natural != null && natural >= criticalRange;
  }

  bool get isFumble => d20Value == 1;

  String get breakdown {
    final buffer = StringBuffer();
    for (var i = 0; i < pieces.length; i++) {
      final p = pieces[i];
      final sign = p.piece.sign < 0 ? '-' : '+';
      if (i == 0) {
        if (p.piece.sign < 0) buffer.write('-');
      } else {
        buffer.write(' $sign ');
      }
      if (p.piece.isConstant) {
        buffer.write(p.piece.constant);
      } else {
        buffer.write('[');
        buffer.write(
          p.dice
              .map((d) {
                final text = d.rerolledFrom == null ? '${d.value}' : '${d.rerolledFrom}>${d.value}';
                return d.kept ? text : '($text)';
              })
              .join(' '),
        );
        buffer.write(']');
      }
    }
    return buffer.toString();
  }
}
