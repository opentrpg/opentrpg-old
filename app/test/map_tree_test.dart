import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/maps/domain/map_tree.dart';

/// Phase 45: the tree of maps comes from the pins that lead to another map,
/// as in the first desktop client.
void main() {
  test('los puntos arman el árbol y un punto de "volver" no lo da vuelta', () {
    const order = ['mundo', 'ciudad', 'mazmorra', 'salon', 'suelto'];
    final tree = MapTree.build(order, {
      'mundo': ['ciudad', 'mazmorra'],
      'ciudad': ['salon', 'mundo'],
      'salon': ['ciudad'],
    });
    expect(tree.parent['ciudad'], 'mundo');
    expect(tree.parent['salon'], 'ciudad');
    expect(tree.parent['mazmorra'], 'mundo');
    expect(tree.parent.containsKey('mundo'), isFalse);
    expect(tree.parent.containsKey('suelto'), isFalse);
    expect([for (final n in tree.flatten()) (n.id, n.depth)], [
      ('mundo', 0),
      ('ciudad', 1),
      ('salon', 2),
      ('mazmorra', 1),
      ('suelto', 0),
    ]);
    expect(tree.ancestors('salon'), ['mundo', 'ciudad']);
    expect(tree.ancestors('mundo'), isEmpty);
  });

  test('el padre elegido a mano gana, pero nunca cierra un ciclo', () {
    const order = ['mundo', 'ciudad', 'salon', 'suelto'];
    final tree = MapTree.build(
      order,
      {
        'mundo': ['ciudad'],
        'ciudad': ['salon'],
      },
      overrides: {'suelto': 'salon', 'mundo': 'salon', 'ciudad': ''},
    );
    expect(tree.parent['suelto'], 'salon');
    expect(tree.parent.containsKey('mundo'), isFalse);
    expect(tree.parent.containsKey('ciudad'), isFalse);
    expect(tree.descendants('ciudad'), {'salon', 'suelto'});
  });

  test('en un ciclo, la raíz es el mapa que alcanza a más', () {
    const order = ['ciudad', 'mundo', 'region', 'otra', 'suelto'];
    final tree = MapTree.build(order, {
      'mundo': ['ciudad', 'region', 'otra'],
      'region': ['mundo'],
    });
    expect(tree.parent.containsKey('mundo'), isFalse);
    expect(tree.parent['ciudad'], 'mundo');
    expect(tree.parent['region'], 'mundo');
    expect(tree.parent.containsKey('suelto'), isFalse);
  });

  test('un ciclo cerrado empieza en el primer mapa del orden', () {
    const order = ['a', 'b', 'c'];
    final tree = MapTree.build(order, {
      'a': ['b'],
      'b': ['c'],
      'c': ['a'],
      'x': ['a'],
    });
    expect(tree.parent.containsKey('a'), isFalse);
    expect(tree.parent['c'], 'b');
    expect(tree.flatten(), hasLength(3));
  });
}
