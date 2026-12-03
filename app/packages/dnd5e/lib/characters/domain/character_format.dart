export 'format/ability_format.dart';
export 'format/alignment_format.dart';
export 'format/override_format.dart';
export 'format/score_format.dart';
export 'format/skill_format.dart';
export 'format/term_format.dart';

String foldForSort(String text) {
  const from = 'áàäâéèëêíìïîóòöôúùüûñç';
  const to = 'aaaaeeeeiiiioooouuuunc';
  final lower = text.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    final i = from.indexOf(char);
    buffer.write(i < 0 ? char : to[i]);
  }
  return buffer.toString();
}

String catalogKeyOf(String text) =>
    foldForSort(text)
        .replaceAll(RegExp(r"['’]"), '')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
