import '../domain/dice_expression.dart';
import 'geometry.dart';

class TrayDie {
  const TrayDie({required this.sides, required this.value, this.kept = true, this.tens = false});

  final int sides;

  final int value;
  final bool kept;
  final bool tens;
}

List<TrayDie> trayDice(DiceResult result, {int max = 8}) {
  final dice = <TrayDie>[];
  for (final piece in result.pieces) {
    for (final die in piece.dice) {
      if (die.sides == 100) {
        final rest = die.value % 100;
        dice
          ..add(TrayDie(sides: 100, value: rest ~/ 10 * 10, kept: die.kept, tens: true))
          ..add(TrayDie(sides: 10, value: rest % 10 == 0 ? 10 : rest % 10, kept: die.kept));
      } else if (builtInSides.contains(die.sides)) {
        dice.add(TrayDie(sides: die.sides, value: die.value, kept: die.kept));
      }
    }
  }
  return dice.length > max ? dice.sublist(0, max) : dice;
}
