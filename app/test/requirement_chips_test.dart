import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/requirements/requirement.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/core/ui/breakdown.dart';
import 'package:opentrpg_core/core/ui/requirement_chips.dart';

/// Phase 38: the requirement chips of the core, their four states told apart
/// without color, the trigger line and the dimmed entries without action.

const _all = [
  Requirement(label: 'Nivel 3', state: RequirementState.met),
  Requirement(label: 'Nivel 5', state: RequirementState.unmet, reason: 'Tienes 3'),
  Requirement(label: 'Haber cruzado el mar de ejemplo', state: RequirementState.judged),
  Requirement(label: 'Fuerza 13', state: RequirementState.unknown),
];

Future<void> _pump(WidgetTester tester, Widget child, {double scale = 1, ThemeData? theme}) async {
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

void main() {
  test('el estado se lee del servidor y lo desconocido nunca es "no cumple"', () {
    final parsed = requirementsFromJson([
      {'label': 'Nivel 5', 'state': 'unmet', 'reason': 'Tienes 3'},
      {'label': 'Fuerza 13', 'state': 'met', 'reason': 'Tienes 14'},
      {'label': 'Texto', 'state': 'judged'},
      {'label': 'Algo', 'state': 'raro'},
      {'label': 'Sin estado'},
      'no es un objeto',
    ]);
    expect(parsed.map((r) => r.state), [
      RequirementState.unmet,
      RequirementState.met,
      RequirementState.judged,
      RequirementState.unknown,
      RequirementState.unknown,
    ]);
    expect(parsed[0].reason, 'Tienes 3');
    expect(parsed[1].reason, isNull, reason: 'el motivo solo viaja con unmet');
    expect(requirementsFromJson(null), isEmpty);
    expect(isAvailableNow(parsed), isFalse);
    expect(isAvailableNow(parsed.where((r) => !r.isUnmet)), isTrue);
    expect(triggerFromJson('  Cuando\n te impactan  '), 'Cuando te impactan');

    final uses = ElementUses.maybeFromJson({
      'current': 2,
      'max': 5,
      'recharge': 'LongRest',
      'maxBreakdown': {
        'total': 5,
        'parts': [
          {'source': 'ability', 'label': 'Carisma', 'value': 3},
          {'source': 'class', 'label': 'Mitad de nivel', 'value': 2},
        ],
      },
    })!;
    expect((uses.current, uses.max, uses.maxBreakdown!.parts.length), (2, 5, 2));
  });

  test('los cuatro estados se distinguen por el texto, no solo por el color', () {
    expect(_all.map(requirementText), [
      'Nivel 3',
      'Falta: Nivel 5 (tienes 3)',
      'Haber cruzado el mar de ejemplo · Lo decide el DM',
      'Fuerza 13 · Sin datos',
    ]);
    expect(requirementSemantics(_all[0]), 'Cumple: Nivel 3');
  });

  for (final scale in [1.0, 1.3]) {
    for (final dark in [true, false]) {
      testWidgets('los chips se ven enteros a ${scale}x (${dark ? 'oscuro' : 'claro'})', (
        tester,
      ) async {
        await _pump(
          tester,
          const RequirementChips(_all),
          scale: scale,
          theme: dark ? AppTheme.dark() : AppTheme.light(),
        );
        final context = tester.element(find.byType(RequirementChips));
        final tokens = context.tokens;
        // Marks that read without color: check, cross, question mark, dash.
        expect(find.byIcon(Icons.check), findsOneWidget);
        expect(find.byIcon(Icons.close), findsOneWidget);
        expect(find.byIcon(Icons.question_mark), findsOneWidget);
        expect(find.byIcon(Icons.remove), findsOneWidget);
        expect(find.text('Falta: Nivel 5 (tienes 3)'), findsOneWidget);
        expect(find.text('Haber cruzado el mar de ejemplo · Lo decide el DM'), findsOneWidget);
        expect(find.text('Fuerza 13 · Sin datos'), findsOneWidget);
        // Each state in its text color.
        Color colorOf(String text) => tester.widget<Text>(find.text(text)).style!.color!;
        expect(colorOf('Nivel 3'), tokens.mossText);
        expect(colorOf('Falta: Nivel 5 (tienes 3)'), tokens.bloodText);
        expect(colorOf('Fuerza 13 · Sin datos'), isNot(tokens.bloodText));
        // Never cut: no ellipsis and no line limit.
        for (final text in tester.widgetList<Text>(
          find.descendant(of: find.byType(RequirementChips), matching: find.byType(Text)),
        )) {
          expect(text.maxLines, isNull);
          expect(text.overflow, isNot(TextOverflow.ellipsis));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('lo no cumplido se atenúa, dice qué falta y no ofrece el botón de uso', (
    tester,
  ) async {
    await _pump(
      tester,
      Column(
        children: [
          ConditionedEntry(
            key: const Key('entry-ok'),
            keyPrefix: 'ok',
            title: 'Reflejo de ejemplo',
            trigger: 'Cuando una criatura que ves te impacta',
            requirements: const [Requirement(label: 'Nivel 3', state: RequirementState.met)],
            uses: const ElementUses(current: 1, max: 2, recharge: 'ShortRest'),
            rechargeLabel: (_) => 'Descanso corto',
            action: FilledButton(onPressed: () {}, child: const Text('Usar')),
          ),
          ConditionedEntry(
            key: const Key('entry-no'),
            keyPrefix: 'no',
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
    expect(find.textContaining('Se activa: '), findsOneWidget);
    expect(find.text('Usos: 1 de 2 · Descanso corto'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('entry-no')), matching: find.byType(Opacity)),
      findsWidgets,
    );
    expect(
      find.descendant(of: find.byKey(const Key('entry-ok')), matching: find.byType(Opacity)),
      findsNothing,
    );
    expect(find.text('Falta: Nivel 7 (tienes 3)'), findsOneWidget);
    // The chips of an unavailable entry are not dimmed: they say what is missing.
    expect(
      find.ancestor(of: find.text('Falta: Nivel 7 (tienes 3)'), matching: find.byType(Opacity)),
      findsNothing,
    );
  });

  testWidgets('el filtro "Disponibles ahora" mide 48 dp y avisa del cambio', (tester) async {
    var selected = false;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) =>
            AvailableNowFilter(selected: selected, onChanged: (v) => setState(() => selected = v)),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('available-now'))).height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('Disponibles ahora'));
    await tester.pump();
    expect(selected, isTrue);
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('"Usos: 2 de 3" sin hueco antes del máximo con desglose a ${scale}x', (
      tester,
    ) async {
      await _pump(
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
          rechargeLabel: (_) => 'Descanso largo',
        ),
        scale: scale,
      );
      // The line is one paragraph; the maximum sits right after "de ", one
      // space away like any other word (no side padding of its own).
      final paragraph = tester.renderObject<RenderParagraph>(
        find
            .descendant(of: find.byKey(const Key('uses-line')), matching: find.byType(RichText))
            .first,
      );
      const before = 'Usos: 2 de ';
      final placeholder = paragraph.localToGlobal(
        paragraph.getOffsetForCaret(const TextPosition(offset: before.length), Rect.zero),
      );
      final value = tester.getTopLeft(find.text('3'));
      expect(value.dx, moreOrLessEquals(placeholder.dx, epsilon: 0.5));
      // Text continues after it.
      expect(find.textContaining(' · Descanso largo', findRichText: true), findsOneWidget);

      // The breakdown still opens with a tap.
      await tester.tap(find.byKey(const Key('stat-uses')));
      await tester.pumpAndSettle();
      expect(find.text('Usos de Inspiración de ejemplo'), findsOneWidget);
      expect(find.text('Carisma'), findsOneWidget);
    });
  }
}
