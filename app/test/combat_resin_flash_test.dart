import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/glitter_burst.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/combat_rows.dart';
import 'package:opentrpg_dnd5e/dice/d20_rolls.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

import 'dice_test.dart' show SequenceRandom;

void main() {
  group('natural 20 flash', () {
    Future<void> pumpResult(WidgetTester tester, int face, {required bool reduced}) async {
      final result = DiceExpression.parse('1d20+5').roll(SequenceRandom.always(face));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: MotionScope(
            reduced: reduced,
            child: Scaffold(
              body: DiceResultView(
                result: result,
                system: const Dnd5eUi(),
                rollContext: const RollContext(kind: Dnd5eRollKind.attack),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    final glitter = find.byKey(const Key('dice-success-glitter'));

    testWidgets('a natural 20 flashes once in under 600 ms', (tester) async {
      await pumpResult(tester, 20, reduced: false);
      expect(glitter, findsOneWidget);
      final state = tester.state<GlitterBurstState>(glitter);
      expect(state.animating, isTrue);
      expect(GlitterBurst.duration, lessThan(const Duration(milliseconds: 600)));
      await tester.pump(const Duration(milliseconds: 600));
      expect(state.animating, isFalse);
      await tester.pump(const Duration(milliseconds: 100));
      expect(state.animating, isFalse);
    });

    testWidgets('with reduced motion it appears static', (tester) async {
      await pumpResult(tester, 20, reduced: true);
      final state = tester.state<GlitterBurstState>(glitter);
      expect(state.animating, isFalse);
      expect(state.still, isTrue);
    });

    for (final reduced in [false, true]) {
      testWidgets(
        'the flashes do not cover the label, in the text font${reduced ? ' (reduced)' : ''}',
        (tester) async {
          await pumpResult(tester, 20, reduced: reduced);
          await tester.pump(const Duration(milliseconds: 200));
          final clip = find.byKey(const Key('dice-success-clip'));
          expect(find.descendant(of: clip, matching: glitter), findsOneWidget);
          final label = find.byKey(const Key('dice-natural'));
          expect(tester.getRect(clip).overlaps(tester.getRect(label)), isFalse);
          final style = tester.widget<Text>(label).style!;
          final theme = AppTheme.dark().textTheme;
          expect(style.fontFamily, isNot('Cinzel'));
          expect(style.fontFamily, theme.labelLarge!.fontFamily);
          expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
        },
      );
    }

    testWidgets('another roll does not flash', (tester) async {
      await pumpResult(tester, 19, reduced: false);
      expect(glitter, findsNothing);
    });
  });

  group('long descriptions', () {
    testWidgets(
      'a 2,000 character feature does not enlarge the card and "View more" shows it whole',
      (tester) async {
        final long = List.filled(
          60,
          'Frase ficticia de ejemplo para el rasgo.',
        ).join(' ').substring(0, 2000);
        tester.view.physicalSize = const Size(400, 860);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: Scaffold(
              body: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  CombatGroup(
                    key: const Key('long-group'),
                    title: 'Rasgos',
                    children: [
                      CombatActionRow(
                        title: 'Rasgo de ejemplo',
                        cost: '1 / 1',
                        subtitle: long,
                        subtitleKey: const Key('long-feature'),
                        action: FilledButton.tonal(
                          key: const Key('long-use'),
                          onPressed: () {},
                          child: const Text('Usar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        final card = find.descendant(
          of: find.byKey(const Key('long-group')),
          matching: find.byType(RuneCard),
        );
        expect(tester.getSize(card).height, lessThan(260));
        final text = tester.widget<Text>(find.byKey(const Key('long-feature')));
        expect(text.maxLines, 3);
        expect(text.overflow, TextOverflow.ellipsis);
        expect(tester.getRect(find.byKey(const Key('long-use'))).bottom, lessThan(860));
        expect(find.text('1 / 1'), findsOneWidget);

        final more = find.byKey(const Key('long-feature-more'));
        expect(tester.getSize(more).height, greaterThanOrEqualTo(48));
        await tester.tap(more);
        await tester.pumpAndSettle();
        final sheet = find.byKey(const Key('rules-text-sheet'));
        expect(sheet, findsOneWidget);
        expect(find.descendant(of: sheet, matching: find.text('Rasgo de ejemplo')), findsOneWidget);
        expect(find.descendant(of: sheet, matching: find.byType(SelectableText)), findsOneWidget);
        expect(tester.widget<SelectableText>(find.byType(SelectableText)).data, long);
      },
    );

    testWidgets('a short description does not offer "View more"', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CombatActionRow(
              title: 'Rasgo breve',
              subtitle: 'Una línea.',
              subtitleKey: Key('short-feature'),
            ),
          ),
        ),
      );
      expect(find.text('Una línea.'), findsOneWidget);
      expect(find.byKey(const Key('short-feature-more')), findsNothing);
    });
  });
}
