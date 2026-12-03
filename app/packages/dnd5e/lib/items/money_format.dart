import '../i18n/glossary.dart';

const _groupSeparator = '\u202F';
const _groupFrom = 10000;

String formatMoney(int copper, {String? language}) => formatGold(copper, language: language);

List<String> moneyBreakdown(int copper, {String? language}) {
  final sign = copper < 0 ? '-' : '';
  var rest = copper.abs();
  final parts = <String>[];
  for (final coin in const ['pp', 'gp', 'sp', 'cp']) {
    final value = coinValuesCp[coin]!;
    final amount = rest ~/ value;
    rest -= amount * value;
    if (amount > 0) parts.add('$sign$amount ${coinLabel(coin, language: language)}');
  }
  return parts;
}

String formatGold(int copper, {String? language}) {
  final spanish = isSpanishGlossary(language);
  final whole = copper.abs() ~/ 100;
  final cents = copper.abs() % 100;
  final digits = '$whole';
  final grouped = whole < _groupFrom
      ? digits
      : digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => _groupSeparator);
  final fraction = cents == 0
      ? ''
      : '${spanish ? ',' : '.'}${cents % 10 == 0 ? cents ~/ 10 : cents.toString().padLeft(2, '0')}';
  final sign = copper < 0 ? '-' : '';
  return '$sign$grouped$fraction ${coinLabel('gp', language: language)}';
}

int? parseGoldToCp(String text, {bool allowNegative = false}) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || !value.isFinite) return null;
  if (value < 0 && !allowNegative) return null;
  return (value * 100).round();
}
