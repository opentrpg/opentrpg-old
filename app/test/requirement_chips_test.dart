import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/requirements/requirement.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/core/ui/requirement_chips.dart';

import 'helpers/requirement_chips_helpers.dart';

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
    expect(requirementSamples.map((r) => requirementText(r, 'DM')), [
      'Nivel 3',
      'Missing: Nivel 5 (tienes 3)',
      'Haber cruzado el mar de ejemplo · The DM decides',
      'Fuerza 13 · No data',
    ]);
    expect(requirementSemantics(requirementSamples[0], 'DM'), 'Met: Nivel 3');
  });

  for (final scale in [1.0, 1.3]) {
    for (final dark in [true, false]) {
      testWidgets('los chips se ven enteros a ${scale}x (${dark ? 'oscuro' : 'claro'})', (
        tester,
      ) async {
        await pumpRequirement(
          tester,
          const RequirementChips(requirementSamples, gm: 'DM'),
          scale: scale,
          theme: dark ? AppTheme.dark() : AppTheme.light(),
        );
        final context = tester.element(find.byType(RequirementChips));
        final tokens = context.tokens;
        expect(find.byIcon(Icons.check), findsOneWidget);
        expect(find.byIcon(Icons.close), findsOneWidget);
        expect(find.byIcon(Icons.question_mark), findsOneWidget);
        expect(find.byIcon(Icons.remove), findsOneWidget);
        expect(find.text('Missing: Nivel 5 (tienes 3)'), findsOneWidget);
        expect(find.text('Haber cruzado el mar de ejemplo · The DM decides'), findsOneWidget);
        expect(find.text('Fuerza 13 · No data'), findsOneWidget);
        Color colorOf(String text) => tester.widget<Text>(find.text(text)).style!.color!;
        expect(colorOf('Nivel 3'), tokens.mossText);
        expect(colorOf('Missing: Nivel 5 (tienes 3)'), tokens.bloodText);
        expect(colorOf('Fuerza 13 · No data'), isNot(tokens.bloodText));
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
}
