import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/rest_animations.dart';
import 'package:opentrpg_core/core/motion/rest_celebration.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/combat_support.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/vitals_section.dart';

import 'helpers/character_fakes.dart';

import 'game_motion_fixtures.dart';

void main() {
  group('animations without reducing', () {
    final base = CharacterDetail.fromJson(
      makeCharacterJson(status: 'Active', temporaryHitPoints: 0, combat: makeCombatJson()),
    );
    CharacterDetail withHp(int hp) => CharacterDetail.fromJson(
      makeCharacterJson(
        status: 'Active',
        hitPointsCurrent: hp,
        temporaryHitPoints: 0,
        combat: makeCombatJson(),
      ),
    );

    testWidgets('the hit point card shakes when it goes down and returns to its place', (
      tester,
    ) async {
      final character = ValueNotifier(base);
      addTearDown(character.dispose);
      await tester.pumpWidget(
        motionHarness(
          ValueListenableBuilder<CharacterDetail>(
            valueListenable: character,
            builder: (_, c, _) =>
                SingleChildScrollView(child: HpStrip(character: c, canEdit: false)),
          ),
        ),
      );
      expect(motionShakeOffset(tester), 0);

      character.value = withHp(12);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      expect(motionShakeOffset(tester), isNot(0));

      await tester.pumpAndSettle();
      expect(motionShakeOffset(tester), 0);

      character.value = withHp(18);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      expect(motionShakeOffset(tester), 0);
      await tester.pumpAndSettle();
    });

    for (final reduced in [false, true]) {
      testWidgets('a spent pip is crossed out (${reduced ? 'reduced' : 'all'})', (tester) async {
        final filled = ValueNotifier(3);
        addTearDown(filled.dispose);
        await tester.pumpWidget(
          motionHarness(
            ValueListenableBuilder<int>(
              valueListenable: filled,
              builder: (_, n, _) => PipRow(total: 3, filled: n),
            ),
            reduced: reduced,
          ),
        );
        PipPainter painterOf(int index) =>
            tester
                    .widget<CustomPaint>(
                      find
                          .descendant(
                            of: find.byType(Pip).at(index),
                            matching: find.byType(CustomPaint),
                          )
                          .first,
                    )
                    .painter!
                as PipPainter;

        expect(painterOf(2).spending, isFalse);
        filled.value = 2;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        expect(painterOf(2).spending, reduced ? isFalse : isTrue);
        expect(painterOf(1).spending, isFalse);

        await tester.pump(Pip.strokeDuration);
        expect(painterOf(2).spending, isFalse);
        expect(tester.widget<Pip>(find.byType(Pip).at(2)).filled, isFalse);
      });
    }

    testWidgets('the campfire of a rest covers the screen and withdraws by itself', (tester) async {
      await tester.pumpWidget(
        motionHarness(
          Builder(
            builder: (context) => TextButton(
              key: const Key('play'),
              onPressed: () => showRestCelebration(
                context,
                const RestOption(key: 'short', label: 'short', icon: AppIcons.campfire),
              ),
              child: const Text('Descansar'),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('play')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('rest-celebration-short')), findsOneWidget);
      await tester.tap(find.byKey(const Key('play')));

      await tester.pump(CampfireBurst.duration);
      await tester.pumpAndSettle();
      expect(find.byType(CampfireBurst), findsNothing);
    });
  });
}
