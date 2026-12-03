import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/motion/page_transitions.dart';
import 'package:opentrpg_core/core/motion/shake.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/motion_pump.dart';

void main() {
  for (final reduced in [false, true]) {
    final mode = reduced ? 'reducidas' : 'todas';

    group('animaciones $mode', () {
      testWidgets('fadeSlidePage desvanece y desplaza 12 px', (tester) async {
        final router = GoRouter(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const Text('inicio')),
            GoRoute(
              path: '/b',
              pageBuilder: (context, state) =>
                  fadeSlidePage(key: state.pageKey, child: const Text('destino')),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.dark(),
            routerConfig: router,
            builder: (context, child) => MotionScope(reduced: reduced, child: child!),
          ),
        );
        router.push('/b');
        await tester.pump();
        await tester.pump(pageTransitionDuration ~/ 2);
        final fades = find.ancestor(
          of: find.text('destino'),
          matching: find.byType(FadeTransition),
        );
        if (reduced) {
          expect(
            find.ancestor(
              of: find.text('destino'),
              matching: find.byWidgetPredicate(
                (w) => w is Transform && w.transform.getTranslation().y != 0,
              ),
            ),
            findsNothing,
          );
        } else {
          final opacity = tester.widget<FadeTransition>(fades.first).opacity.value;
          expect(opacity, inExclusiveRange(0, 1));
        }

        await tester.pumpAndSettle();
        expect(find.text('destino'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('el tema usa la transición en las rutas Material', (tester) async {
        final navigator = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            navigatorKey: navigator,
            builder: (context, child) => MotionScope(reduced: reduced, child: child!),
            home: const Text('inicio'),
          ),
        );
        final route = MaterialPageRoute<void>(builder: (_) => const Text('destino'));
        navigator.currentState!.push(route);
        await tester.pump();
        expect(route.transitionDuration, pageTransitionDuration);
        await tester.pump(pageTransitionDuration ~/ 2);
        expect(
          find.ancestor(of: find.text('destino'), matching: find.byType(FadeTransition)),
          reduced ? findsNothing : findsWidgets,
        );
        await tester.pumpAndSettle();
        expect(find.text('destino'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('enabled: false salta al final aunque las animaciones estén activas', (tester) async {
    final trigger = ValueNotifier(0);
    var completed = 0;
    await motionPump(
      tester,
      trigger,
      (t) => ShakeAndTint(
        trigger: t,
        enabled: false,
        onCompleted: () => completed++,
        child: motionBox,
      ),
      reduced: false,
    );
    trigger.value++;
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(completed, 1);
  });

  testWidgets('el sistema sin animaciones también las reduce', (tester) async {
    late bool reduced;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) {
            reduced = MotionScope.reducedOf(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(reduced, isTrue);
  });
}
