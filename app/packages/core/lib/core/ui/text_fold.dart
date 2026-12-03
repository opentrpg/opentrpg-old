const _accented = 'áàäâéèëêíìïîóòöôúùüûñç';
const _plain = 'aaaaeeeeiiiioooouuuunc';

String foldText(String text) {
  final lower = text.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    final i = _accented.indexOf(char);
    buffer.write(i < 0 ? char : _plain[i]);
  }
  return buffer.toString();
}

bool foldedContains(String text, String query) {
  final q = foldText(query.trim());
  return q.isEmpty || foldText(text).contains(q);
}
