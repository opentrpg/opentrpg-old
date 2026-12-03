import '../i18n/glossary.dart';

String formatMoney(int copper) => formatCoins(copper);

int? parseGoldToCp(String text, {bool allowNegative = false}) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || !value.isFinite) return null;
  if (value < 0 && !allowNegative) return null;
  return (value * 100).round();
}
