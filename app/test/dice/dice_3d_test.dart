import 'dart:math';

import 'package:material_ui/material_ui.dart';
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
  group('app dice', () {
    for (final sides in builtInSides) {
      test('the d$sides has its $sides faces, each value once', () {
        final die = builtInDie(sides);
        expect(die.faces, hasLength(sides));
        expect(die.faces.map((f) => f.value).toSet(), {for (var v = 1; v <= sides; v++) v});
      });

      test('the d$sides lands with the requested face toward the viewer, the number upright', () {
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

    test('opposite faces add up to the usual', () {
      for (final sides in [6, 8, 10, 12, 20]) {
        final die = builtInDie(sides);
        for (final face in die.faces) {
          final opposite = die.faces.firstWhere((f) => f.normal.dot(face.normal) < -0.999);
          expect(face.value + opposite.value, sides + 1, reason: 'd$sides cara ${face.value}');
        }
      }
    });
  });

  test('a d100 is rolled as tens and units', () {
    final dice = trayDice(
      _result('1d100', const [
        DieResult(sides: 100, value: 37),
        DieResult(sides: 100, value: 100),
        DieResult(sides: 100, value: 40),
      ]),
    );
    expect(
      [for (final d in dice) (d.sides, d.value)],
      [(100, 30), (10, 7), (100, 0), (10, 10), (100, 40), (10, 10)],
    );
  });

  test('dice without a 3D model are left out', () {
    final dice = trayDice(
      _result('2d3', const [DieResult(sides: 3, value: 2), DieResult(sides: 3, value: 1)]),
    );
    expect(dice, isEmpty);
  });

  test('the die rolls, bounces inside the screen and stops on the result', () {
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
        expect(
          last.rotation.apply(face.normal).z,
          closeTo(1, 1e-6),
          reason: 'd$sides ${face.value}',
        );
        expect(frames.length, lessThan(60 * 4));
        expect(frames.first.position.dy, greaterThan(size.height));
        expect(size.contains(last.position), isTrue);
        expect(frames.first.rotation.apply(face.normal).z, lessThan(0.999));
      }
    }
  });

  testWidgets('any registered roll is thrown across the screen and shows the total', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [localPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: DiceThrowLayer(child: Scaffold(body: Text('ficha'))),
        ),
      ),
    );
    expect(find.byKey(const Key('dice-throw')), findsNothing);

    container
        .read(diceThrowsProvider.notifier)
        .add(_result('1d20', const [DieResult(sides: 20, value: 17)]), label: 'Sigilo');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('dice-throw')), findsOneWidget);
    expect(find.byKey(const Key('dice-throw-total')), findsNothing);
    expect(find.text('ficha').hitTestable(), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.text('Sigilo: 0'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dice-throw')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with 3D dice off nothing is thrown', (tester) async {
    SharedPreferences.setMockInitialValues({DiceLookSettings.threeDKey: false});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [localPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: DiceThrowLayer(child: Scaffold(body: Text('ficha'))),
        ),
      ),
    );
    container
        .read(diceThrowsProvider.notifier)
        .add(_result('1d6', const [DieResult(sides: 6, value: 4)]));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('dice-throw')), findsNothing);
  });
}
