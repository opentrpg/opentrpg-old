import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/level_up_celebration.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/motion/rest_animations.dart';
import 'package:opentrpg_core/core/motion/wax_seal.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/motion_pump.dart';

void main() {
  for (final reduced in [false, true]) {
    final mode = reduced ? 'reducidas' : 'todas';

    group('animaciones $mode', () {
      for (final (name, build, duration) in [
        (
          'CampfireBurst',
          (VoidCallback done) =>
              CampfireBurst(playOnMount: true, onCompleted: done, child: motionBox),
          CampfireBurst.duration,
        ),
        (
          'MoonPass',
          (VoidCallback done) => MoonPass(playOnMount: true, onCompleted: done, child: motionBox),
          MoonPass.duration,
        ),
      ]) {
        testWidgets('$name se reproduce y termina', (tester) async {
          var completed = 0;
          await motionPump(
            tester,
            ValueNotifier(0),
            (_) => build(() => completed++),
            reduced: reduced,
          );
          await tester.pump(duration ~/ 2);
          expect(tester.hasRunningAnimations, !reduced);
          expect(tester.takeException(), isNull);

          await tester.pump(duration);
          await tester.pump();
          expect(tester.hasRunningAnimations, isFalse);
          expect(tester.takeException(), isNull);
          expect(completed, 1);
        });
      }

      testWidgets('LevelUpCelebration crece con rebote y se cierra', (tester) async {
        var dismissed = 0;
        await motionPump(
          tester,
          ValueNotifier(0),
          (_) => LevelUpCelebration(level: 5, title: 'Well done', onDismiss: () => dismissed++),
          reduced: reduced,
          fullScreen: true,
        );
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.hasRunningAnimations, !reduced);
        expect(find.byKey(const Key('level-up-number')), findsOneWidget);
        expect(find.text('5'), findsOneWidget);

        await tester.pump(LevelUpCelebration.duration);
        expect(tester.hasRunningAnimations, isFalse);
        final number = tester.widget<Transform>(
          find
              .ancestor(
                of: find.byKey(const Key('level-up-number')),
                matching: find.byType(Transform),
              )
              .first,
        );
        expect(number.transform.getMaxScaleOnAxis(), closeTo(1, 0.001));
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const Key('level-up-dismiss')));
        expect(dismissed, 1);
      });

      testWidgets('showLevelUpCelebration abre y cierra la superposición', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: MotionScope(
              reduced: reduced,
              child: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () => showLevelUpCelebration(context, level: 3, title: 'Well done'),
                    child: const Text('subir'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('subir'));
        await tester.pump();
        await tester.pump(LevelUpCelebration.duration);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byKey(const Key('level-up-celebration')), findsOneWidget);

        await tester.tap(find.byKey(const Key('level-up-dismiss')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('level-up-celebration')), findsNothing);
      });

      testWidgets('SealBreak rompe el sello y desaparece', (tester) async {
        final broken = ValueNotifier(false);
        var done = 0;
        await motionPump(
          tester,
          broken,
          (b) => Center(
            child: SealBreak(broken: b, onBroken: () => done++),
          ),
          reduced: reduced,
        );
        WaxSealPainter painter() => motionPainter<WaxSealPainter>(tester, SealBreak);
        expect(painter().progress.value, 0);

        broken.value = true;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(painter().progress.value, reduced ? 1 : inExclusiveRange(0, 1));

        await tester.pump(SealBreak.duration);
        await tester.pump();
        expect(painter().progress.value, 1);
        expect(tester.hasRunningAnimations, isFalse);
        expect(tester.takeException(), isNull);
        expect(done, 1);
        expect(tester.getSize(find.byType(SealBreak)), const Size(40, 40));
      });
    });
  }
}
