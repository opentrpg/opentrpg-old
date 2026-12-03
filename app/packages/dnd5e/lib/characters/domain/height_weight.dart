import 'dart:math';

import 'package:opentrpg_core/features/characters/domain/measures.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';

import '../../catalog/data/models.dart' show HeightWeightTable;
import '../../l10n/dnd5e_l10n.dart';

export 'package:opentrpg_core/features/characters/domain/measures.dart';

String describeHeightWeightTable(Dnd5eLocalizations l, HeightWeightTable table) =>
    l.heightWeightTableRow(
      feetAndInches(table.baseHeightInches),
      table.heightModifier,
      table.baseWeightPounds,
      table.weightModifier,
    );

class HeightWeightRoll {
  const HeightWeightRoll({required this.table, required this.heightRoll, required this.weightRoll});

  final HeightWeightTable table;
  final int heightRoll;
  final int weightRoll;

  int get heightInches => table.baseHeightInches + heightRoll;

  int get weightPounds => table.baseWeightPounds + heightRoll * weightRoll;

  String summaryOf(Dnd5eLocalizations l) => l.heightWeightRollSummary(
    table.heightModifier,
    heightRoll,
    feetAndInches(heightInches),
    table.weightModifier,
    weightRoll,
    weightPounds,
  );
}

HeightWeightRoll? rollHeightWeight(HeightWeightTable table, Random random) {
  final height = DiceExpression.tryParse(table.heightModifier);
  final weight = DiceExpression.tryParse(table.weightModifier);
  if (height == null || weight == null) return null;
  return HeightWeightRoll(
    table: table,
    heightRoll: height.roll(random).total,
    weightRoll: weight.roll(random).total,
  );
}
