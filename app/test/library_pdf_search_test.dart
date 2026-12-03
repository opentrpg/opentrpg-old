import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/library/ui/library_pdf_view.dart';

bool _finds(String query, String text) =>
    (libraryPdfSearchPattern(query)! as RegExp).hasMatch(text);

void main() {
  test('without words there is no search', () {
    expect(libraryPdfSearchPattern(''), isNull);
    expect(libraryPdfSearchPattern('   '), isNull);
  });

  test('ignores case and accents', () {
    expect(_finds('conjuro', 'El Conjuró final'), isTrue);
    expect(_finds('ACCIÓN', 'una accion adicional'), isTrue);
    expect(_finds('dano', 'el daño'), isFalse, reason: 'ñ is not n');
    expect(_finds('daño', 'DAÑO de fuego'), isTrue);
  });

  test('phrases are found even when the PDF breaks the line', () {
    expect(_finds('tirada de salvación', 'una tirada\nde  salvacion'), isTrue);
  });

  test('signs are searched as they are', () {
    expect(_finds('1d6+2', 'inflige 1d6+2 de daño'), isTrue);
    expect(_finds('(CD 13)', 'salvación (CD 13)'), isTrue);
    expect(_finds('a.b', 'axb'), isFalse);
  });
}
