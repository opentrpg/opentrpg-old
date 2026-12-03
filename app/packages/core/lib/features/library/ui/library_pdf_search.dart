Pattern? libraryPdfSearchPattern(String text) {
  final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return null;
  const variants = {
    'a': '[a\u00e1\u00e0\u00e2\u00e4]',
    'e': '[e\u00e9\u00e8\u00ea\u00eb]',
    'i': '[i\u00ed\u00ec\u00ee\u00ef]',
    'o': '[o\u00f3\u00f2\u00f4\u00f6]',
    'u': '[u\u00fa\u00f9\u00fb\u00fc]',
  };
  const plain = {
    '\u00e1': 'a',
    '\u00e0': 'a',
    '\u00e2': 'a',
    '\u00e4': 'a',
    '\u00e9': 'e',
    '\u00e8': 'e',
    '\u00ea': 'e',
    '\u00eb': 'e',
    '\u00ed': 'i',
    '\u00ec': 'i',
    '\u00ee': 'i',
    '\u00ef': 'i',
    '\u00f3': 'o',
    '\u00f2': 'o',
    '\u00f4': 'o',
    '\u00f6': 'o',
    '\u00fa': 'u',
    '\u00f9': 'u',
    '\u00fb': 'u',
    '\u00fc': 'u',
  };
  String word(String w) => w.toLowerCase().split('').map((c) {
    final base = plain[c] ?? c;
    return variants[base] ?? RegExp.escape(c);
  }).join();
  return RegExp(words.map(word).join(r'\s+'), caseSensitive: false, unicode: true);
}
