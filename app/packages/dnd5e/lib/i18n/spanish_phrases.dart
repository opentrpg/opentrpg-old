/// Small Spanish grammar for the phrases the app composes from glossary terms
/// ("un arma marcial y un escudo", "dos armas marciales", "20 flechas"): the
/// plural of a noun phrase, the indefinite article and the numbers in words.
///
/// It only covers the vocabulary of the glossary (lower-case noun phrases
/// such as "espada larga" or "hacha de mano"); it is not a general Spanish
/// grammar.
library;

/// Words that end the part of a noun phrase that agrees in number: what
/// comes after them stays as it is ("hachas de mano", "armas cuerpo a
/// cuerpo").
const _phraseStops = {'de', 'del', 'a', 'al', 'para', 'con', 'en', 'cuerpo'};

const _unaccent = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u'};

/// The plural of one word ("espada" → "espadas", "bastón" → "bastones",
/// "hoz" → "hoces", "gran" → "grandes").
String _pluralWord(String word) {
  if (word.isEmpty) return word;
  if (word == 'gran') return 'grandes';
  final last = word[word.length - 1];
  // Already plural or invariable ("semiplacas", "caltrops"-like words).
  if (last == 's' || last == 'x') return word;
  if ('aeiouáéó'.contains(last)) return '${word}s';
  if ('íú'.contains(last)) return '${word}es';
  if (last == 'z') return '${word.substring(0, word.length - 1)}ces';
  if (last == 'y') return '${word}es';
  // A consonant: an accent on the last syllable goes away ("bastón" →
  // "bastones", "ración" → "raciones").
  if (word.length >= 2) {
    final before = word[word.length - 2];
    final plain = _unaccent[before];
    if (plain != null) return '${word.substring(0, word.length - 2)}$plain${last}es';
  }
  return '${word}es';
}

/// The plural of a lower-case noun phrase of the glossary: every word up to
/// the first preposition or parenthesis agrees ("espada larga" → "espadas
/// largas", "hacha de mano" → "hachas de mano", "ración (1 día)" →
/// "raciones (1 día)", "arma marcial cuerpo a cuerpo" → "armas marciales
/// cuerpo a cuerpo").
String spanishPlural(String phrase) {
  final words = phrase.split(' ');
  final stop = words.indexWhere((w) => _phraseStops.contains(w) || w.startsWith('('));
  final agrees = stop < 0 ? words.length : stop;
  return [
    for (var i = 0; i < words.length; i++) i < agrees ? _pluralWord(words[i]) : words[i],
  ].join(' ');
}

/// Feminine nouns that do not end in "a" ("hoz", "red", "ración").
const _feminine = {'hoz', 'red', 'ración', 'raciones', 'semiplacas', 'llave', 'lente', 'tiza'};

/// Masculine nouns that end in "a" ("mapa", "día").
const _masculineInA = {'mapa', 'día', 'emblema', 'problema', 'sistema'};

/// Feminine nouns that start with a stressed "a" and take "un" ("un arma",
/// "un hacha").
const _stressedA = {'arma', 'armas', 'hacha', 'arpa', 'agua', 'alma', 'águila'};

/// Whether the noun phrase [phrase] is feminine, by its first word.
bool spanishIsFeminine(String phrase) {
  final first = phrase.split(' ').first;
  if (_feminine.contains(first)) return true;
  if (_masculineInA.contains(first)) return false;
  return first.endsWith('a') ||
      first.endsWith('ión') ||
      first.endsWith('dad') ||
      first.endsWith('tud');
}

/// The indefinite article of [phrase] ("un escudo", "una cota de malla", "un
/// arma marcial").
String spanishIndefinite(String phrase) {
  if (!spanishIsFeminine(phrase)) return 'un';
  return _stressedA.contains(phrase.split(' ').first) ? 'un' : 'una';
}

const _numberWords = [
  '',
  'un',
  'dos',
  'tres',
  'cuatro',
  'cinco',
  'seis',
  'siete',
  'ocho',
  'nueve',
  'diez',
];

/// "[count] [noun]" in Spanish: "un escudo", "una cota de malla", "dos armas
/// marciales", "20 flechas". Up to ten the number goes in words; above, in
/// figures. [singular] is the lower-case noun phrase; [plural] defaults to
/// [spanishPlural] of it.
String spanishCount(int count, String singular, {String? plural}) {
  if (count == 1) return '${spanishIndefinite(singular)} $singular';
  final many = plural ?? spanishPlural(singular);
  if (count > 1 && count < _numberWords.length) return '${_numberWords[count]} $many';
  return '$count $many';
}

/// [parts] joined as a Spanish list: "a", "a y b", "a, b y c".
String spanishList(List<String> parts) {
  if (parts.isEmpty) return '';
  if (parts.length == 1) return parts.single;
  return '${parts.sublist(0, parts.length - 1).join(', ')} y ${parts.last}';
}
