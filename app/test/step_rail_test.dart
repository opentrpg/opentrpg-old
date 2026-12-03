import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/characters/ui/step_rail.dart';

Widget _rail({required int count, required int current, double width = 400}) => MaterialApp(
  theme: AppTheme.dark(),
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: width,
        child: StepRail(
          count: count,
          current: current,
          dot: (context, i) => const SizedBox.square(dimension: 32),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('con todos los pasos a la vista no hay degradado', (tester) async {
    await tester.pumpWidget(_rail(count: 4, current: 0));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('step-rail-fade-start')), findsNothing);
    expect(find.byKey(const Key('step-rail-fade-end')), findsNothing);
  });

  testWidgets('los pasos ocultos se anuncian con un degradado en su borde', (tester) async {
    await tester.pumpWidget(_rail(count: 11, current: 0));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('step-rail-fade-start')), findsNothing);
    expect(find.byKey(const Key('step-rail-fade-end')), findsOneWidget);

    await tester.pumpWidget(_rail(count: 11, current: 10));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('step-rail-fade-start')), findsOneWidget);
    expect(find.byKey(const Key('step-rail-fade-end')), findsNothing);

    await tester.pumpWidget(_rail(count: 11, current: 5));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('step-rail-fade-start')), findsOneWidget);
    expect(find.byKey(const Key('step-rail-fade-end')), findsOneWidget);
  });
}
