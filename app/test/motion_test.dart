import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/flames.dart';
import 'package:opentrpg_core/core/motion/flash.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/motion/pulse.dart';
import 'package:opentrpg_core/core/motion/shake.dart';
import 'package:opentrpg_core/core/motion/vignette.dart';

import 'helpers/motion_pump.dart';

void main() {
  test('MotionScope.reducedOf combina el ajuste y el sistema', () {
    expect(const MotionScope(reduced: true, child: SizedBox()).reduced, isTrue);
  });

  for (final reduced in [false, true]) {
    final mode = reduced ? 'reducidas' : 'todas';

    group('animaciones $mode', () {
      testWidgets('PulseSeal late solo mientras está activo', (tester) async {
        final active = ValueNotifier(true);
        await motionPump(tester, active, (a) => PulseSeal(active: a), reduced: reduced);
        await tester.pump(const Duration(milliseconds: 1200));

        expect(tester.takeException(), isNull);
        expect(tester.hasRunningAnimations, !reduced);
        expect(motionScale(tester, PulseSeal), reduced ? 1 : closeTo(1.12, 0.01));

        active.value = false;
        await tester.pump();
        await tester.pump(PulseSeal.defaultPeriod);
        expect(tester.hasRunningAnimations, isFalse);
        expect(motionScale(tester, PulseSeal), 1);
      });

      testWidgets('FlameBorder enciende, mantiene la brasa y se apaga', (tester) async {
        final active = ValueNotifier(false);
        await motionPump(
          tester,
          active,
          (a) => FlameBorder(active: a, child: motionBox),
          reduced: reduced,
        );
        FlamePainter painter() =>
            motionPainter<FlamePainter>(tester, FlameBorder, foreground: true);
        expect(painter().ignite.value, 0);

        active.value = true;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        if (reduced) {
          expect(painter().ignite.value, 1);
          expect(tester.hasRunningAnimations, isFalse);
        } else {
          expect(painter().ignite.value, inExclusiveRange(0, 1));
        }

        await tester.pump(FlameBorder.igniteDuration);
        expect(painter().ignite.value, 1);
        expect(tester.hasRunningAnimations, !reduced);

        active.value = false;
        await tester.pump();
        await tester.pump(FlameBorder.igniteDuration);
        expect(painter().ignite.value, 0);
        expect(tester.hasRunningAnimations, isFalse);
        expect(tester.takeException(), isNull);
      });

      testWidgets('FlameBorder no bloquea los toques', (tester) async {
        var taps = 0;
        await motionPump(
          tester,
          ValueNotifier(true),
          (_) => FlameBorder(
            active: true,
            child: GestureDetector(onTap: () => taps++, child: motionBox),
          ),
          reduced: reduced,
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.byKey(const Key('content')));
        expect(taps, 1);
      });

      testWidgets('RadialFlash destella al dispararse y termina', (tester) async {
        final trigger = ValueNotifier(0);
        var completed = 0;
        await motionPump(
          tester,
          trigger,
          (t) => RadialFlash(trigger: t, onCompleted: () => completed++, child: motionBox),
          reduced: reduced,
        );
        trigger.value++;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        final progress = motionPainter<RadialFlashPainter>(tester, RadialFlash).progress.value;
        expect(progress, reduced ? 1 : inExclusiveRange(0, 1));

        await tester.pump(RadialFlash.duration);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(tester.hasRunningAnimations, isFalse);
        expect(completed, 1);
      });

      testWidgets('ShakeAndTint sacude y vuelve a su sitio', (tester) async {
        final trigger = ValueNotifier(0);
        var completed = 0;
        await motionPump(
          tester,
          trigger,
          (t) => ShakeAndTint(trigger: t, onCompleted: () => completed++, child: motionBox),
          reduced: reduced,
        );
        trigger.value++;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        final dx = motionTranslation(tester, ShakeAndTint);
        expect(dx, reduced ? 0 : isNot(0));

        await tester.pump(ShakeAndTint.duration);
        await tester.pump();
        expect(motionTranslation(tester, ShakeAndTint), 0);
        expect(tester.takeException(), isNull);
        expect(completed, 1);
      });

      testWidgets('PulseTint late una vez', (tester) async {
        final trigger = ValueNotifier(0);
        var completed = 0;
        await motionPump(
          tester,
          trigger,
          (t) => PulseTint(trigger: t, onCompleted: () => completed++, child: motionBox),
          reduced: reduced,
        );
        trigger.value++;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 175));
        expect(motionScale(tester, PulseTint), reduced ? 1 : greaterThan(1));

        await tester.pump(PulseTint.duration);
        await tester.pump();
        expect(motionScale(tester, PulseTint), 1);
        expect(tester.takeException(), isNull);
        expect(completed, 1);
      });

      testWidgets('DarkVignette oscurece mientras está activa', (tester) async {
        final active = ValueNotifier(false);
        await motionPump(
          tester,
          active,
          (a) => DarkVignette(active: a, child: motionBox),
          reduced: reduced,
        );
        AnimatedOpacity opacity() =>
            tester.widget<AnimatedOpacity>(find.byKey(const Key('dark-vignette')));
        expect(opacity().opacity, 0);
        expect(opacity().duration, reduced ? Duration.zero : DarkVignette.fadeDuration);

        active.value = true;
        await tester.pump();
        await tester.pump(DarkVignette.fadeDuration);
        await tester.pump(DarkVignette.fadeDuration);
        expect(opacity().opacity, 1);
        expect(tester.hasRunningAnimations, isFalse);
        expect(tester.takeException(), isNull);
      });
    });
  }
}
