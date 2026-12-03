import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

Future<void> motionPump<T>(
  WidgetTester tester,
  ValueNotifier<T> value,
  Widget Function(T value) builder, {
  required bool reduced,
  bool fullScreen = false,
}) async {
  final content = ValueListenableBuilder<T>(
    valueListenable: value,
    builder: (context, v, _) => builder(v),
  );
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: MotionScope(
        reduced: reduced,
        child: Scaffold(
          body: fullScreen
              ? content
              : Center(child: SizedBox(width: 300, height: 200, child: content)),
        ),
      ),
    ),
  );
}

const motionBox = ColoredBox(
  color: Colors.blue,
  child: SizedBox.expand(key: Key('content')),
);

P motionPainter<P extends CustomPainter>(WidgetTester tester, Type of, {bool foreground = false}) {
  final paints = tester.widgetList<CustomPaint>(
    find.descendant(of: find.byType(of), matching: find.byType(CustomPaint)),
  );
  return paints.map((p) => foreground ? p.foregroundPainter : p.painter).whereType<P>().first;
}

double motionTranslation(WidgetTester tester, Type of) {
  final transform = tester.widget<Transform>(
    find.descendant(of: find.byType(of), matching: find.byType(Transform)).first,
  );
  return transform.transform.getTranslation().x;
}

double motionScale(WidgetTester tester, Type of) {
  final transform = tester.widget<Transform>(
    find.descendant(of: find.byType(of), matching: find.byType(Transform)).first,
  );
  return transform.transform.getMaxScaleOnAxis();
}
