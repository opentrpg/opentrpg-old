import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/library/ui/library_pdf_view.dart';

bool _finds(String query, String text) =>
    (libraryPdfSearchPattern(query)! as RegExp).hasMatch(text);

void main() {
  test('sin palabras no hay búsqueda', () {
    expect(libraryPdfSearchPattern(''), isNull);
    expect(libraryPdfSearchPattern('   '), isNull);
  });

  test('no distingue mayúsculas ni tildes', () {
    expect(_finds('conjuro', 'El Conjuró final'), isTrue);
    expect(_finds('ACCIÓN', 'una accion adicional'), isTrue);
    expect(_finds('dano', 'el daño'), isFalse, reason: 'la ñ no es una n');
    expect(_finds('daño', 'DAÑO de fuego'), isTrue);
  });

  test('las frases se encuentran aunque el PDF corte la línea', () {
    expect(_finds('tirada de salvación', 'una tirada\nde  salvacion'), isTrue);
  });

  test('los signos se buscan tal cual', () {
    expect(_finds('1d6+2', 'inflige 1d6+2 de daño'), isTrue);
    expect(_finds('(CD 13)', 'salvación (CD 13)'), isTrue);
    expect(_finds('a.b', 'axb'), isFalse);
  });
}
