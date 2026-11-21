import '../i18n/glossary.dart';

/// Money in copper with the Spanish coins of the glossary, as "1 ppt 5 po
/// 5 pp" (electrum is left out on purpose); "0 pc" for zero and a leading
/// "-" for negative amounts.
String formatMoney(int copper) => formatCoins(copper);

/// Parses a gold amount ("15", "15.5", "15,5", "-2") into copper; null when it
/// is not a number, is not finite or (unless [allowNegative]) is negative.
int? parseGoldToCp(String text, {bool allowNegative = false}) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || !value.isFinite) return null;
  if (value < 0 && !allowNegative) return null;
  return (value * 100).round();
}
