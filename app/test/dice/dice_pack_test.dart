import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/dice/three_d/dice_pack.dart';

void main() {
  group('paquete de dados', () {
    const png =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4//8/AAX+Av4N70a4AAAAAElFTkSuQmCC';

    Map<String, Object> d4({int faces = 4}) => {
      'positions': [1, 1, 1, 1, -1, -1, -1, 1, -1, -1, -1, 1],
      'uvs': [0, 0, 1, 0, 0, 1, 1, 1],
      'triangles': [0, 1, 2, 0, 3, 1, 0, 2, 3, 1, 3, 2],
      'reads': [
        for (var v = 1; v <= faces; v++)
          {
            'value': v,
            'direction': [v.isOdd ? 1 : -1, v < 3 ? 1 : -1, 1],
          },
      ],
    };

    testWidgets('lee los dados, la textura y quién los hizo', (tester) async {
      final pack = await tester.runAsync(
        () => DicePack.parse(
          jsonEncode({
            'name': 'Prueba',
            'credit': 'Alguien',
            'texture': png,
            'dice': {'4': d4()},
          }),
        ),
      );
      expect(pack!.name, 'Prueba');
      expect(pack.credit, 'Alguien');
      expect(pack.dice.keys, [4]);
      expect(pack.dice[4]!.reads[2]!.length, closeTo(1, 1e-9));
    });

    test('dice qué le falta a un paquete roto', () async {
      await expectLater(DicePack.parse('no es json'), throwsA(isA<FormatException>()));
      await expectLater(
        DicePack.parse(
          jsonEncode({
            'texture': png,
            'dice': {'4': d4(faces: 3)},
          }),
        ),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('face 4'))),
      );
    });
  });
}
