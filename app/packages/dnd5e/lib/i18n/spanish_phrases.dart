const _phraseStops = {'de', 'del', 'a', 'al', 'para', 'con', 'en', 'cuerpo'};

const _unaccent = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u'};

String _pluralWord(String word) {
  if (word.isEmpty) return word;
  if (word == 'gran') return 'grandes';
  final last = word[word.length - 1];
  if (last == 's' || last == 'x') return word;
  if ('aeiouáéó'.contains(last)) return '${word}s';
  if ('íú'.contains(last)) return '${word}es';
  if (last == 'z') return '${word.substring(0, word.length - 1)}ces';
  if (last == 'y') return '${word}es';
  if (word.length >= 2) {
    final before = word[word.length - 2];
    final plain = _unaccent[before];
    if (plain != null) return '${word.substring(0, word.length - 2)}$plain${last}es';
  }
  return '${word}es';
}

String spanishPlural(String phrase) {
  final words = phrase.split(' ');
  final stop = words.indexWhere((w) => _phraseStops.contains(w) || w.startsWith('('));
  final agrees = stop < 0 ? words.length : stop;
  return [for (var i = 0; i < words.length; i++) i < agrees ? _pluralWord(words[i]) : words[i]]
      .join(' ');
}

const _feminine = {'hoz', 'red', 'ración', 'raciones', 'semiplacas', 'llave', 'lente', 'tiza'};

const _masculineInA = {'mapa', 'día', 'emblema', 'problema', 'sistema'};

const _stressedA = {'arma', 'armas', 'hacha', 'arpa', 'agua', 'alma', 'águila'};

bool spanishIsFeminine(String phrase) {
  final first = phrase.split(' ').first;
  if (_feminine.contains(first)) return true;
  if (_masculineInA.contains(first)) return false;
  return first.endsWith('a') ||
      first.endsWith('ión') ||
      first.endsWith('dad') ||
      first.endsWith('tud');
}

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

String spanishCount(int count, String singular, {String? plural}) {
  if (count == 1) return '${spanishIndefinite(singular)} $singular';
  final many = plural ?? spanishPlural(singular);
  if (count > 1 && count < _numberWords.length) return '${_numberWords[count]} $many';
  return '$count $many';
}

String spanishList(List<String> parts) {
  if (parts.isEmpty) return '';
  if (parts.length == 1) return parts.single;
  return '${parts.sublist(0, parts.length - 1).join(', ')} y ${parts.last}';
}
