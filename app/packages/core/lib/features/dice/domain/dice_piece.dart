import 'dart:math';

enum AdvantageMode { normal, advantage, disadvantage }

enum RollKind {
  attack,
  deathSave,
  check;

  static RollKind? fromStorage(Object? value) {
    for (final kind in values) {
      if (kind.name == value) return kind;
    }
    return null;
  }

  bool get hasNaturalEffects => this != check;
}

const maxDicePerPiece = 100;
const maxDieSides = 1000;
const maxDicePieces = 20;
const maxDiceConstant = 100000;

class DicePiece {
  const DicePiece.constant(this.constant, {this.sign = 1})
    : count = 0,
      sides = 0,
      keepHighest = null,
      keepLowest = null,
      rerollAtMost = null,
      advantage = AdvantageMode.normal;

  const DicePiece.dice({
    required this.count,
    required this.sides,
    this.sign = 1,
    this.keepHighest,
    this.keepLowest,
    this.rerollAtMost,
    this.advantage = AdvantageMode.normal,
  }) : constant = 0;

  factory DicePiece.advantage(AdvantageMode mode, {int sign = 1}) {
    assert(mode != AdvantageMode.normal);
    final adv = mode == AdvantageMode.advantage;
    return DicePiece.dice(
      count: 2,
      sides: 20,
      sign: sign,
      keepHighest: adv ? 1 : null,
      keepLowest: adv ? null : 1,
      advantage: mode,
    );
  }

  final int sign;
  final int count;
  final int sides;
  final int constant;
  final int? keepHighest;
  final int? keepLowest;
  final int? rerollAtMost;
  final AdvantageMode advantage;

  bool get isConstant => sides == 0;

  int get keptCount => keepHighest ?? keepLowest ?? count;

  bool get isD20Roll => sides == 20 && keptCount == 1;

  String get body {
    if (isConstant) return '$constant';
    if (advantage != AdvantageMode.normal) {
      return advantage == AdvantageMode.advantage ? 'adv' : 'dis';
    }
    final buffer = StringBuffer('${count}d$sides');
    if (keepHighest != null) buffer.write('kh$keepHighest');
    if (keepLowest != null) buffer.write('kl$keepLowest');
    if (rerollAtMost != null) buffer.write('r$rerollAtMost');
    return buffer.toString();
  }

  DicePiece _copyCount(int newCount) => DicePiece.dice(
    count: newCount,
    sides: sides,
    sign: sign,
    keepHighest: keepHighest,
    keepLowest: keepLowest,
    rerollAtMost: rerollAtMost,
  );

  DicePiece doubled() => isConstant || advantage != AdvantageMode.normal
      ? this
      : _copyCount(min(count * 2, maxDicePerPiece));
}

class DieResult {
  const DieResult({required this.sides, required this.value, this.rerolledFrom, this.kept = true});

  final int sides;
  final int value;
  final int? rerolledFrom;
  final bool kept;
}

class PieceResult {
  const PieceResult({required this.piece, required this.dice, required this.subtotal});

  final DicePiece piece;
  final List<DieResult> dice;
  final int subtotal;
}
