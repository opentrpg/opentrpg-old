import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/character_tabs.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';

import 'pending_sequence_fixtures.dart';

void main() {
  group('models', () {
    test('the detail reads invalidChoices, restRollsPending and the rolls of the resource', () {
      final c = CharacterDetail.fromJson(
        sequenceCharacter(invalid: [sequenceInvalidFeat()], rollsPending: true),
      );
      expect(c.invalidChoices.single.item.name, 'Grappler');
      expect(c.invalidChoices.single.replaceKey, 'replace.grappler');
      expect(c.invalidChoices.single.classIndex, 'fighter');
      expect(c.restRollsPending, isTrue);
      final portent = c.combat.resources.single;
      expect(portent.rollsPending, isTrue);
      expect(portent.rollOnRest!.count, 2);
      expect(portent.rollOnRest!.sides, 20);
    });

    test('InvalidChoices reads the replacements with the same format as the level up', () {
      final plan = InvalidChoices.fromJson(sequenceInvalidPlan());
      expect(plan.invalid, hasLength(2));
      expect(plan.choices.first.isReplacement, isTrue);
      expect(plan.choices.first.kind, LevelChoiceKind.asiOrFeat);
      expect(plan.choices.first.option('sturdy')!.abilityIncrease!.needsPick, isTrue);
    });
  });

  group('invalid replacements', () {
    testWidgets('they open from To do, can be closed and ask for one option per choice', (
      tester,
    ) async {
      final (:characters, hub: _, :router) = await sequencePump(
        tester,
        sequenceCharacter(invalid: [sequenceInvalidFeat(), sequenceInvalidStyle()]),
      );
      expect(locationOf(router), sequencePlayerRoute);
      await sequenceOpen(tester, 'invalid-choices');
      expect(locationOf(router), sequenceInvalidRoute);
      expect(find.byKey(const Key('invalid-choices')), findsOneWidget);
      expect(find.text('Requiere Fuerza 13.'), findsOneWidget);

      await sequenceTapKey(tester, 'wizard-close');
      expect(locationOf(router), sequencePlayerRoute);
      await sequenceOpen(tester, 'invalid-choices');

      FilledButton confirm() =>
          tester.widget<FilledButton>(find.byKey(const Key('invalid-choices-confirm')));
      expect(confirm().onPressed, isNull);

      await sequenceTapKey(tester, 'replace-option-replace.dueling-defense');
      expect(confirm().onPressed, isNull, reason: 'the feat is missing');
      await sequenceTapKey(tester, 'replace-option-replace.grappler-sturdy');
      expect(confirm().onPressed, isNull, reason: 'the feat asks for the ability');
      await sequenceTapKey(tester, 'replace-ability-replace.grappler-con');
      expect(confirm().onPressed, isNotNull);

      await sequenceTapKey(tester, 'invalid-choices-confirm');

      expect(characters.invalidReplacements.single, [
        {
          'key': 'replace.grappler',
          'selected': {'feat': 'sturdy', 'ability': 'con'},
        },
        {
          'key': 'replace.dueling',
          'selected': ['defense'],
        },
      ]);
      expect(locationOf(router), sequencePlayerRoute);
    });

    testWidgets('a server error shows inline and the screen stays', (tester) async {
      final (:characters, hub: _, :router) = await sequencePump(
        tester,
        sequenceCharacter(invalid: [sequenceInvalidStyle()]),
        plan: sequenceStylePlan(),
      );
      await sequenceOpen(tester, 'invalid-choices');
      expect(locationOf(router), sequenceInvalidRoute);
      await sequenceTapKey(tester, 'replace-option-replace.dueling-archery');
      characters.error = dioError(400, data: {'detail': 'Ya tienes esa opción.'});
      await sequenceTapKey(tester, 'invalid-choices-confirm');
      expect(find.text('Ya tienes esa opción.'), findsOneWidget);
      expect(locationOf(router), sequenceInvalidRoute);
    });

    testWidgets('the sheet warns while there are invalid choices', (tester) async {
      final json = sequenceCharacter(invalid: [sequenceInvalidFeat()]);
      final c = CharacterDetail.fromJson(json);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SummaryTab(character: c)),
        ),
      );
      expect(find.byKey(const Key('invalid-choices-notice')), findsOneWidget);
      expect(find.text('Grappler: Requiere Fuerza 13.'), findsOneWidget);

      final clean = CharacterDetail.fromJson(sequenceCharacter());
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SummaryTab(character: clean)),
        ),
      );
      expect(find.byKey(const Key('invalid-choices-notice')), findsNothing);
    });
  });
}
