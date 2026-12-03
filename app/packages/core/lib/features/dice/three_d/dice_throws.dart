import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/dice_expression.dart';
import 'die_painter.dart';

class DiceThrow {
  const DiceThrow({required this.id, required this.dice, required this.total, this.label});

  final int id;
  final List<TrayDie> dice;
  final int total;
  final String? label;
}

class DiceThrows extends Notifier<DiceThrow?> {
  var _next = 0;

  @override
  DiceThrow? build() => null;

  void add(DiceResult result, {String? label}) {
    final dice = trayDice(result);
    if (dice.isEmpty) return;
    state = DiceThrow(id: _next++, dice: dice, total: result.total, label: label);
  }
}

final diceThrowsProvider = NotifierProvider<DiceThrows, DiceThrow?>(DiceThrows.new);
