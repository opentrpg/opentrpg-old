import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/features/dice/three_d/dice_pack.dart';
import 'package:opentrpg_core/features/dice/three_d/dice_throw.dart';
import 'package:opentrpg_core/features/dice/three_d/die_painter.dart';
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

  test('el dado rueda, rebota dentro de la pantalla y frena en el resultado', () {
    const size = Size(400, 800);
    for (final sides in builtInSides) {
      for (final face in builtInDie(sides).faces) {
        final frames = simulateThrow(
          size: size,
          radius: 30,
          resting: face.restingRotation,
          random: Random(sides * 100 + face.value),
        );
        final last = frames.last;
        expect(last.height, 0);
        expect(last.rotation.apply(face.normal).z, closeTo(1, 1e-6), reason: 'd$sides ${face.value}');
        expect(frames.length, lessThan(60 * 4));
        // It comes from below the screen and ends on it.
        expect(frames.first.position.dy, greaterThan(size.height));
        expect(size.contains(last.position), isTrue);
        // And it really moves while it turns (it is not set at the end).
        expect(frames.first.rotation.apply(face.normal).z, lessThan(0.999));
      }
    }
  });

  testWidgets('cualquier tirada registrada se lanza por la pantalla y muestra el total', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [localPreferencesProvider.overrideWithValue(prefs)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: DiceThrowLayer(child: Scaffold(body: Text('ficha')))),
      ),
    );
    expect(find.byKey(const Key('dice-throw')), findsNothing);

    container.read(diceThrowsProvider.notifier).add(
      _result('1d20', const [DieResult(sides: 20, value: 17)]),
      label: 'Sigilo',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('dice-throw')), findsOneWidget);
    expect(find.byKey(const Key('dice-throw-total')), findsNothing);
    // Taps go through to the page below.
    expect(find.text('ficha').hitTestable(), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.text('Sigilo: 0'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dice-throw')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('con los dados 3D apagados no se lanza nada', (tester) async {
    SharedPreferences.setMockInitialValues({DiceLookSettings.threeDKey: false});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [localPreferencesProvider.overrideWithValue(prefs)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: DiceThrowLayer(child: Scaffold(body: Text('ficha')))),
      ),
    );
    container.read(diceThrowsProvider.notifier).add(_result('1d6', const [DieResult(sides: 6, value: 4)]));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('dice-throw')), findsNothing);
  });
}
