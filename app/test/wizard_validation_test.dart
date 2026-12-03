import 'package:flutter/material.dart' hide Page;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/selection_grid.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'wizard_fixtures.dart';

void main() {
  group('validation of each step', () {
    testWidgets('an empty name blocks "Next" and shows the message', (tester) async {
      await pumpWizard(tester);

      expect(find.byKey(const Key('step-name')), findsOneWidget);
      await wizardNext(tester);

      expect(find.text('Introduce un nombre'), findsOneWidget);
      expect(find.byKey(const Key('step-name')), findsOneWidget);
      expect(find.byKey(const Key('step-race')), findsNothing);

      await wizardName(tester);
      await wizardNext(tester);
      expect(find.byKey(const Key('step-race')), findsOneWidget);
      expect(find.text('Introduce un nombre'), findsNothing);
    });

    testWidgets('race and subrace are required', (tester) async {
      await pumpWizard(tester);
      await wizardName(tester);
      await wizardNext(tester);

      await wizardNext(tester);
      expect(find.text('Elige una raza'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('race-elf')),
          matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == 'AppIcon'),
        ),
        findsNothing,
      );

      await wizardTap(tester, find.byKey(const Key('race-elf')));
      await wizardNext(tester);
      expect(find.text('Elige una subraza'), findsOneWidget);
      expect(find.byKey(const Key('step-race')), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('subrace-high-elf')));
      await wizardNext(tester);
      expect(find.byKey(const Key('step-class')), findsOneWidget);
    });

    testWidgets('class and subclass are required (cleric)', (tester) async {
      await pumpWizard(tester);
      await wizardName(tester);
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('race-human')));
      await wizardNext(tester);

      await wizardNext(tester);
      expect(find.text('Elige una clase'), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('class-cleric')));
      expect(find.byKey(const Key('subclass-life')), findsOneWidget);
      await wizardNext(tester);
      expect(find.text('Elige una subclase'), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('subclass-life')));
      await wizardNext(tester);
      expect(find.byKey(const Key('step-abilities')), findsOneWidget);
    });

    testWidgets('the standard array demands assigning the six scores', (tester) async {
      await pumpWizard(tester);
      await wizardName(tester);
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('race-human')));
      await wizardNext(tester);
      await wizardTap(tester, find.byKey(const Key('class-fighter')));
      await wizardNext(tester);

      await wizardTap(tester, find.text('Matriz'));
      await wizardTap(tester, find.byKey(const Key('wizard-array-str')));
      await wizardTap(tester, find.text('15').last);
      await wizardNext(tester);

      expect(find.text('Asigna las seis puntuaciones'), findsOneWidget);
      expect(find.byKey(const Key('step-abilities')), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('wizard-array-dex')));
      expect(find.byKey(const Key('wizard-array-dex-slot-0')), findsNothing);
      expect(find.byKey(const Key('wizard-array-dex-slot-1')), findsWidgets);
      await wizardTap(tester, find.byKey(const Key('wizard-array-dex-slot-1')).last);
      await wizardTap(tester, find.byKey(const Key('wizard-array-str')));
      expect(find.byKey(const Key('wizard-array-str-slot-0')), findsWidgets);
      expect(find.byKey(const Key('wizard-array-str-slot-1')), findsNothing);
    });

    testWidgets('the class skills must be exactly the ones to choose', (tester) async {
      await pumpWizard(tester);
      await wizardToBackground(tester);

      await wizardNext(tester);
      expect(find.text('Elige 2 habilidades'), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('skill-arcana')));
      await wizardNext(tester);
      expect(find.text('Elige 2 habilidades'), findsOneWidget);
      expect(find.text('Class skills 1/2'), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('skill-history')));
      await wizardTap(tester, find.byKey(const Key('skill-medicine')));
      expect(find.text('Class skills 2/2'), findsOneWidget);
      await wizardNext(tester);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
    });

    testWidgets('the background skills are disabled in the class list', (tester) async {
      await pumpWizard(tester);
      await wizardToBackground(tester);

      await wizardTap(tester, find.byKey(const Key('wizard-background')));
      await wizardTap(tester, find.text('Acolyte').last);

      expect(find.byKey(const Key('wizard-background-skills')), findsOneWidget);
      expect(tester.widget<SelectionTile>(find.byKey(const Key('skill-insight'))).onTap, isNull);
      expect(tester.widget<SelectionTile>(find.byKey(const Key('skill-religion'))).onTap, isNull);
      expect(tester.widget<SelectionTile>(find.byKey(const Key('skill-arcana'))).onTap, isNotNull);
    });

    test('state messages for cantrips, spells and scores', () {
      const wizard = ClassDetail(
        index: 'wizard',
        name: 'Wizard',
        isSpellcaster: true,
        spellcastingAbility: 'int',
        levels: [
          ClassLevel(level: 1, cantripsKnown: 3, spellSlots: [2, 0, 0, 0, 0, 0, 0, 0, 0]),
        ],
      );
      CharacterSpell spell(String index, int level) =>
          CharacterSpell(spellIndex: index, classIndex: 'wizard', level: level);
      var state = const WizardState(classDetail: wizard);
      final spellsStep = state.steps.indexOf(WizardStep.spells);
      expect(spellsStep, isNonNegative);

      state = state.copyWith(cantrips: [for (var i = 0; i < 4; i++) spell('c$i', 0)]);
      expect(state.validate(spellsStep), 'Como máximo 3 trucos');

      state = state.copyWith(
        cantrips: [spell('c1', 0)],
        leveledSpells: [spell('s1', 1), spell('s2', 1)],
        preparedSpells: {'s1', 's2'},
      );
      expect(state.maxSpells, wizardSpellbookSize);
      expect(state.maxPrepared, 1);
      expect(state.validate(spellsStep), 'Prepara como máximo 1 hechizo');

      state = state.copyWith(preparedSpells: {'s1'});
      expect(state.validate(spellsStep), isNull);

      state = state.copyWith(leveledSpells: [for (var i = 0; i < 7; i++) spell('s$i', 1)]);
      expect(state.validate(spellsStep), 'Como máximo 6 hechizos');
      state = state.copyWith(leveledSpells: [spell('s1', 1)]);

      state = state.copyWith(
        manualScores: {...state.manualScores, 'int': 21},
        method: AbilityMethod.manual,
      );
      expect(state.validate(state.steps.indexOf(WizardStep.abilities)), isNotNull);
    });
  });
}
