import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

void main() {
  group('foldForSearch', () {
    test('drops accents like the server, after lowercasing', () {
      expect(foldForSearch('Ãõå Ýÿ'), 'aoa yy');
      expect(foldForSearch('ÁRBOL Ñandú Çà'), 'arbol nandu ca');
    });

    test('collapses whitespace and trims', () {
      expect(foldForSearch('  Bosque \t  Brumoso\n'), 'bosque brumoso');
    });

    test('names match across accents and spacing', () {
      expect(matchesAnyName(['São Corvo'], 'sao   corvo'), isTrue);
      expect(matchesAnyName(['Ålvik'], 'ALVIK'), isTrue);
      expect(matchesAnyName(['Ålvik'], 'brisa'), isFalse);
    });
  });
}
