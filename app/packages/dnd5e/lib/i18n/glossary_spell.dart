import 'glossary.dart';

String? _amountOf(String amount, String unit) {
  final singular = unit == 'feet'
      ? 'foot'
      : unit.endsWith('s')
      ? unit.substring(0, unit.length - 1)
      : unit;
  final term = glossaryUnits[singular];
  if (term == null) return null;
  return '$amount ${amount == '1' ? term.one : term.many}';
}

String spellMeasureLabel(String text, {String? language}) {
  if (!isSpanishGlossary(language)) return text;
  final value = text.trim();
  final lower = value.toLowerCase();
  if (glossarySpellMeasures[lower] case final word?) return word;

  final amount = RegExp(r'^(\d+) ([a-z ]+?)$').firstMatch(lower);
  if (amount != null) return _amountOf(amount[1]!, amount[2]!) ?? value;

  final upTo = RegExp(r'^(concentration, )?up to (\d+) ([a-z ]+?)$').firstMatch(lower);
  if (upTo != null) {
    final measure = _amountOf(upTo[2]!, upTo[3]!);
    if (measure == null) return value;
    return upTo[1] == null ? 'Hasta $measure' : 'Concentración, hasta $measure';
  }

  final area = RegExp(r'^self \((\d+)-(foot|mile)(?:-radius)? ([a-z]+)\)$').firstMatch(lower);
  if (area != null) {
    final shape = glossaryAreaShapes[area[3]!];
    final measure = _amountOf(area[1]!, area[2]!);
    if (shape == null || measure == null) return value;
    return 'Personal ($shape de $measure)';
  }
  return value;
}
