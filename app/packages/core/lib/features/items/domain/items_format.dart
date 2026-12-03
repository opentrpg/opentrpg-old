import '../data/models.dart';

int sellPayoutCp({required int unitCp, required int quantity, required int buybackPercent}) =>
    unitCp * quantity * buybackPercent ~/ 100;

String formatPlainNumber(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toString();

List<String> splitLines(String text) => [
  for (final line in text.split('\n'))
    if (line.trim().isNotEmpty) line.trim(),
];

List<String> splitCommas(String text) => [
  for (final part in text.split(','))
    if (part.trim().isNotEmpty) part.trim(),
];

bool canUse(CharacterItem item) => item.effective.isConsumable || item.charges != null;

enum InventoryGroup { equipped, backpack, consumables }

InventoryGroup groupOf(CharacterItem item) {
  if (item.equipped) return InventoryGroup.equipped;
  if (item.effective.isConsumable) return InventoryGroup.consumables;
  return InventoryGroup.backpack;
}

int? sellUnitPrice({int? templateCost, int? shopPrice}) => templateCost ?? shopPrice;
