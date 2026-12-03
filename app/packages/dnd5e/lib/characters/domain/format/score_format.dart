int subclassUnlockLevel(String classIndex) => switch (classIndex) {
  'cleric' || 'sorcerer' || 'warlock' => 1,
  'druid' || 'wizard' => 2,
  _ => 3,
};

const pointBuyBudget = 27;
const pointBuyMin = 8;
const pointBuyMax = 15;

int pointBuyCost(int score) => switch (score) {
  <= 8 => 0,
  9 => 1,
  10 => 2,
  11 => 3,
  12 => 4,
  13 => 5,
  14 => 7,
  _ => 9,
};

int pointBuyTotal(Iterable<int> scores) => scores.fold(0, (sum, s) => sum + pointBuyCost(s));

String copperToGoldText(int copper) {
  final gold = copper / 100;
  if (copper % 100 == 0) return (copper ~/ 100).toString();
  final text = gold.toStringAsFixed(2);
  return text.endsWith('0') ? text.substring(0, text.length - 1) : text;
}

int? goldTextToCopper(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || value < 0 || !value.isFinite) return null;
  return (value * 100).round();
}
