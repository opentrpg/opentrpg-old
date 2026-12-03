import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/requirements/requirement.dart';
import 'package:opentrpg_core/core/ui/breakdown.dart';
import 'package:opentrpg_core/core/ui/requirement_chips.dart';

import 'helpers/requirement_chips_helpers.dart';

void main() {
  testWidgets('what is not met is dimmed, says what is missing and does not offer the use button', (
    tester,
  ) async {
    await pumpRequirement(
      tester,
      Column(
        children: [
          ConditionedEntry(
            key: const Key('entry-ok'),
            keyPrefix: 'ok',
            gm: 'DM',
            title: 'Reflejo de ejemplo',
            trigger: 'Cuando una criatura que ves te impacta',
            requirements: const [Requirement(label: 'Nivel 3', state: RequirementState.met)],
            uses: const ElementUses(current: 1, max: 2, recharge: 'ShortRest'),
            action: FilledButton(onPressed: () {}, child: const Text('Usar')),
          ),
          ConditionedEntry(
            key: const Key('entry-no'),
            keyPrefix: 'no',
            gm: 'DM',
            title: 'Maestría de ejemplo',
            requirements: const [
              Requirement(label: 'Nivel 7', state: RequirementState.unmet, reason: 'Tienes 3'),
            ],
            action: FilledButton(onPressed: () {}, child: const Text('Usar')),
          ),
        ],
      ),
    );
    expect(find.text('Usar'), findsOneWidget);
    expect(find.byKey(const Key('ok-trigger')), findsOneWidget);
    expect(find.textContaining('Triggers: '), findsOneWidget);
    expect(find.text('Uses: 1 of 2 · Short rest'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('entry-no')), matching: find.byType(Opacity)),
      findsWidgets,
    );
    expect(
      find.descendant(of: find.byKey(const Key('entry-ok')), matching: find.byType(Opacity)),
      findsNothing,
    );
    expect(find.text('Missing: Nivel 7 (tienes 3)'), findsOneWidget);
    expect(
      find.ancestor(of: find.text('Missing: Nivel 7 (tienes 3)'), matching: find.byType(Opacity)),
      findsNothing,
    );
  });

  testWidgets('a custom recharge shows its text and an unknown one its raw value', (tester) async {
    await pumpRequirement(
      tester,
      const Column(
        children: [
          ElementUsesLine(
            key: Key('custom'),
            uses: ElementUses(current: 1, max: 1, recharge: 'Custom', rechargeText: 'Al alba roja'),
            title: 'Aguijón de ejemplo',
          ),
          ElementUsesLine(
            key: Key('never'),
            uses: ElementUses(current: 0, max: 1, recharge: 'Never'),
            title: 'Amuleto de ejemplo',
            statKey: 'never',
          ),
        ],
      ),
    );
    expect(find.text('Uses: 1 of 1 · Al alba roja'), findsOneWidget);
    expect(find.text('Uses: 0 of 1 · Manual'), findsOneWidget);
    expect(
      ElementUses.maybeFromJson({'max': 2, 'recharge': 'Custom', 'rechargeText': ' X '})!
          .rechargeText,
      'X',
    );
  });

  testWidgets('the "Available now" filter is 48 dp and announces the change', (tester) async {
    var selected = false;
    await pumpRequirement(
      tester,
      StatefulBuilder(
        builder: (context, setState) =>
            AvailableNowFilter(selected: selected, onChanged: (v) => setState(() => selected = v)),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('available-now'))).height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('Available now'));
    await tester.pump();
    expect(selected, isTrue);
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('"Uses: 2 of 3" has no gap before the maximum with breakdown at ${scale}x', (
      tester,
    ) async {
      await pumpRequirement(
        tester,
        ElementUsesLine(
          uses: const ElementUses(
            current: 2,
            max: 3,
            recharge: 'LongRest',
            maxBreakdown: ValueBreakdown(
              total: 3,
              parts: [BreakdownPart(source: 'ability', label: 'Carisma', value: 3)],
            ),
          ),
          title: 'Inspiración de ejemplo',
        ),
        scale: scale,
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find
            .descendant(of: find.byKey(const Key('uses-line')), matching: find.byType(RichText))
            .first,
      );
      const before = 'Uses: 2 of ';
      final placeholder = paragraph.localToGlobal(
        paragraph.getOffsetForCaret(const TextPosition(offset: before.length), Rect.zero),
      );
      final value = tester.getTopLeft(find.text('3'));
      expect(value.dx, moreOrLessEquals(placeholder.dx, epsilon: 0.5));
      expect(find.textContaining(' · Long rest', findRichText: true), findsOneWidget);

      await tester.tap(find.byKey(const Key('stat-uses')));
      await tester.pumpAndSettle();
      expect(find.text('Uses of Inspiración de ejemplo'), findsOneWidget);
      expect(find.text('Carisma'), findsOneWidget);
    });
  }
}
