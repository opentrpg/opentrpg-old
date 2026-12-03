import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';
import 'dice_piece.dart';
import 'dice_syntax.dart';

List<DicePiece> parseDicePieces(String input, [DiceSyntax syntax = const DiceSyntax.plain()]) {
  final l = lookupCoreLocalizations(deviceLocale());
  final text = input.toLowerCase().replaceAll(RegExp(r'\s+'), '');
  if (text.isEmpty) throw FormatException(l.diceErrorEmpty);
  final pieces = <DicePiece>[];
  var sign = 1;
  var start = 0;
  for (var i = 0; i <= text.length; i++) {
    final atEnd = i == text.length;
    if (!atEnd && text[i] != '+' && text[i] != '-') continue;
    final term = text.substring(start, i);
    if (term.isEmpty) {
      if (i == 0 && !atEnd) {
        sign = text[i] == '-' ? -1 : 1;
        start = i + 1;
        continue;
      }
      throw FormatException(l.diceErrorIncomplete);
    }
    pieces.add(_parsePiece(l, syntax, term, sign));
    if (!atEnd) sign = text[i] == '-' ? -1 : 1;
    start = i + 1;
  }
  if (pieces.length > maxDicePieces) throw FormatException(l.diceErrorTooManyParts);
  return pieces;
}

DicePiece _parsePiece(CoreLocalizations l, DiceSyntax syntax, String term, int sign) {
  if (RegExp(r'^\d+$').hasMatch(term)) {
    final value = int.tryParse(term);
    if (value == null || value > maxDiceConstant) {
      throw FormatException(l.diceErrorNumberTooBig(term));
    }
    return DicePiece.constant(value, sign: sign);
  }
  final advantageSides = syntax.advantageSides;
  if (advantageSides != null && (term == 'adv' || term == 'dis')) {
    final mode = term == 'adv' ? AdvantageMode.advantage : AdvantageMode.disadvantage;
    return DicePiece.advantage(mode, sides: advantageSides, sign: sign);
  }

  final match = RegExp(r'^(\d*)d(\d+)(.*)$').firstMatch(term);
  if (match == null) throw FormatException(l.diceErrorInvalidPart(term));
  final count = match.group(1)!.isEmpty ? 1 : int.tryParse(match.group(1)!);
  final sides = int.tryParse(match.group(2)!);
  if (count == null || count < 1 || count > maxDicePerPiece) {
    throw FormatException(l.diceErrorCount);
  }
  if (sides == null || sides < 2 || sides > maxDieSides) {
    throw FormatException(l.diceErrorSides);
  }

  int? keepHighest;
  int? keepLowest;
  int? reroll;
  var advantage = AdvantageMode.normal;
  var rest = match.group(3)!;
  final modifier = RegExp(advantageSides == null ? r'^(kh|kl|r)(\d*)' : r'^(kh|kl|r|adv|dis)(\d*)');
  while (rest.isNotEmpty) {
    final m = modifier.firstMatch(rest);
    if (m == null) throw FormatException(l.diceErrorUnknownModifier(term, rest));
    final name = m.group(1)!;
    final digits = m.group(2)!;
    rest = rest.substring(m.end);
    if (name == 'adv' || name == 'dis') {
      if (digits.isNotEmpty) throw FormatException(l.diceErrorNoNumber(name));
      if (advantage != AdvantageMode.normal) {
        throw FormatException(l.diceErrorAdvantageRepeated);
      }
      advantage = name == 'adv' ? AdvantageMode.advantage : AdvantageMode.disadvantage;
      continue;
    }
    final n = digits.isEmpty ? null : int.tryParse(digits);
    if (n == null) throw FormatException(l.diceErrorNeedsNumber(name));
    switch (name) {
      case 'kh':
        if (keepHighest != null) throw FormatException(l.diceErrorKeepHighestTwice);
        keepHighest = n;
      case 'kl':
        if (keepLowest != null) throw FormatException(l.diceErrorKeepLowestTwice);
        keepLowest = n;
      default:
        if (reroll != null) throw FormatException(l.diceErrorRerollTwice);
        reroll = n;
    }
  }

  if (keepHighest != null && keepLowest != null) throw FormatException(l.diceErrorKeepBoth);
  final keep = keepHighest ?? keepLowest;
  if (keep != null && (keep < 1 || keep > count)) {
    throw FormatException(l.diceErrorKeepRange(count, term));
  }
  if (reroll != null && (reroll < 1 || reroll >= sides)) {
    throw FormatException(l.diceErrorRerollRange(reroll, sides - 1, term));
  }
  if (advantage != AdvantageMode.normal) {
    if (count != 1 || sides != advantageSides || keep != null || reroll != null) {
      throw FormatException(syntax.advantageError);
    }
    return DicePiece.advantage(advantage, sides: sides, sign: sign);
  }
  return DicePiece.dice(
    count: count,
    sides: sides,
    sign: sign,
    keepHighest: keepHighest,
    keepLowest: keepLowest,
    rerollAtMost: reroll,
  );
}
