import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/features/dice/three_d/dice_pack.dart';
import 'package:opentrpg_core/features/dice/three_d/dice_tray.dart';
import 'package:opentrpg_core/features/dice/three_d/geometry.dart';
import 'package:shared_preferences/shared_preferences.dart';

DiceResult _result(String expression, List<DieResult> dice) {
  final parsed = DiceExpression.parse(expression);
  return DiceResult(
    expression: parsed,
    pieces: [PieceResult(piece: parsed.pieces.first, dice: dice, subtotal: 0)],
    total: 0,
  );
}

void main() {
  group('dados de la app', () {
    for (final sides in builtInSides) {
      test('el d$sides tiene sus $sides caras, cada valor una vez', () {
        final die = builtInDie(sides);
        expect(die.faces, hasLength(sides));
        expect(die.faces.map((f) => f.value).toSet(), {for (var v = 1; v <= sides; v++) v});
      });

      test('el d$sides cae con la cara pedida hacia quien mira, el número derecho', () {
        final die = builtInDie(sides);
        for (final face in die.faces) {
          final rotation = face.restingRotation;
          final out = rotation.apply(face.normal);
          final up = rotation.apply(face.up);
          expect(out.z, closeTo(1, 1e-9), reason: 'cara ${face.value}');
          expect(up.y, closeTo(1, 1e-9), reason: 'cara ${face.value}');
        }
      });
    }

    test('las caras opuestas suman lo de siempre', () {
      for (final sides in [6, 8, 10, 12, 20]) {
        final die = builtInDie(sides);
        for (final face in die.faces) {
          final opposite = die.faces.firstWhere((f) => f.normal.dot(face.normal) < -0.999);
          expect(face.value + opposite.value, sides + 1, reason: 'd$sides cara ${face.value}');
        }
      }
    });
  });

  test('un d100 se tira como decenas y unidades', () {
    final dice = trayDice(
      _result('1d100', const [
        DieResult(sides: 100, value: 37),
        DieResult(sides: 100, value: 100),
        DieResult(sides: 100, value: 40),
      ]),
    );
    expect([for (final d in dice) (d.sides, d.value)], [
      (100, 30), (10, 7), //
      (100, 0), (10, 10),
      (100, 40), (10, 10),
    ]);
  });

  test('los dados sin modelo 3D quedan fuera', () {
    final dice = trayDice(_result('2d3', const [DieResult(sides: 3, value: 2), DieResult(sides: 3, value: 1)]));
    expect(dice, isEmpty);
  });

  group('paquete de dados', () {
    // A 1×1 white PNG.
    const png = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4//8/AAX+Av4N70a4AAAAAElFTkSuQmCC';

    Map<String, Object> d4({int faces = 4}) => {
      'positions': [1, 1, 1, 1, -1, -1, -1, 1, -1, -1, -1, 1],
      'uvs': [0, 0, 1, 0, 0, 1, 1, 1],
      'triangles': [0, 1, 2, 0, 3, 1, 0, 2, 3, 1, 3, 2],
      'reads': [
        for (var v = 1; v <= faces; v++)
          {'value': v, 'direction': [v.isOdd ? 1 : -1, v < 3 ? 1 : -1, 1]},
      ],
    };

    testWidgets('lee los dados, la textura y quién los hizo', (tester) async {
      final pack = await tester.runAsync(
        () => DicePack.parse(jsonEncode({'name': 'Prueba', 'credit': 'Alguien', 'texture': png, 'dice': {'4': d4()}})),
      );
      expect(pack!.name, 'Prueba');
      expect(pack.credit, 'Alguien');
      expect(pack.dice.keys, [4]);
      expect(pack.dice[4]!.reads[2]!.length, closeTo(1, 1e-9));
    });

    test('dice qué le falta a un paquete roto', () async {
      await expectLater(DicePack.parse('no es json'), throwsA(isA<FormatException>()));
      await expectLater(
        DicePack.parse(jsonEncode({'texture': png, 'dice': {'4': d4(faces: 3)}})),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('la cara 4'))),
      );
    });
  });

  testWidgets('la bandeja pinta los dados y termina quieta', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: Scaffold(
            body: DiceTray(
              dice: [
                TrayDie(sides: 20, value: 20),
                TrayDie(sides: 6, value: 3, kept: false),
                TrayDie(sides: 100, value: 30, tens: true),
                TrayDie(sides: 10, value: 7),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dice-tray')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
