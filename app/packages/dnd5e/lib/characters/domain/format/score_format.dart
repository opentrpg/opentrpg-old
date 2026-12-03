int subclassUnlockLevel(String classIndex) => switch (classIndex) {
  'cleric' || 'sorcerer' || 'warlock' => 1,
  'druid' || 'wizard' => 2,
  _ => 3,
};

const typedScoreMin = 1;
const typedScoreMax = 30;

bool isTypedScore(int? score) => score != null && score >= typedScoreMin && score <= typedScoreMax;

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
