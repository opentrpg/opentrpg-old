import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/requirements/requirement.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

const requirementSamples = [
  Requirement(label: 'Nivel 3', state: RequirementState.met),
  Requirement(label: 'Nivel 5', state: RequirementState.unmet, reason: 'Tienes 3'),
  Requirement(label: 'Haber cruzado el mar de ejemplo', state: RequirementState.judged),
  Requirement(label: 'Fuerza 13', state: RequirementState.unknown),
];

Future<void> pumpRequirement(
  WidgetTester tester,
  Widget child, {
  double scale = 1,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(360 * 3, 800 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.dark(),
      home: Scaffold(
        body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}
