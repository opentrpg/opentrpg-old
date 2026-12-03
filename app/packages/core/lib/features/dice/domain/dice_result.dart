import 'dice_expression.dart';

class DiceResult {
  const DiceResult({required this.expression, required this.pieces, required this.total});

  final DiceExpression expression;
  final List<PieceResult> pieces;
  final int total;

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
