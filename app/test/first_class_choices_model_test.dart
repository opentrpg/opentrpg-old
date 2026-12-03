import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'helpers/character_fakes.dart';
import 'first_class_choices_fixtures.dart';

void main() {
  final l = lookupDnd5eLocalizations(const Locale('en'));

  group('model', () {
    test('a class choice carries its class, level, set and requirement', () {
      final choice = OriginChoice.fromJson(
        makeOriginChoiceJson(
          key: 'class.expertise',
          name: 'Expertise',
          kind: 'Expertise',
          source: 'class',
          classIndex: 'rogue',
          level: 1,
          setId: 'conjunto',
          requires: {'choiceKey': 'class.padre', 'index': 'opcion'},
          warning: 'Solo 1 de 2.',
        ),
      );
      expect(choice.isClassChoice, isTrue);
      expect(choice.kind, OriginChoiceKind.traitOption, reason: 'a list of options');
      expect(choice.kindName, 'Expertise');
      expect((choice.classIndex, choice.level, choice.setId), ('rogue', 1, 'conjunto'));
      expect(choice.requires, (choiceKey: 'class.padre', index: 'opcion'));
      expect(choice.warning, 'Solo 1 de 2.');

      final tool = OriginChoice.fromJson(makeOriginChoiceJson(kind: 'Tool', source: 'class'));
      expect(tool.kind, OriginChoiceKind.tool);
      final race = OriginChoice.fromJson(makeOriginChoiceJson());
      expect((race.isClassChoice, race.classIndex, race.requires), (false, null, null));
    });

    test('the class says whether it asks for level 1 choices', () {
      expect(
        ClassDetail.fromJson({
          'index': 'fighter',
          'name': 'Fighter',
          'levels': [
            {'level': 1},
          ],
          'hasLevelOneChoices': true,
        }).hasLevelOneChoices,
        isTrue,
      );
      expect(
        ClassDetail.fromJson({
          'index': 'wizard',
          'name': 'Wizard',
          'levels': [
            {'level': 1},
          ],
        }).hasLevelOneChoices,
        isFalse,
      );
    });

    test('the origin step appears for the class and changes its title', () {
      const plain = WizardState();
      expect(plain.needsOriginStep, isFalse);
      final fighter = plain.copyWith(classDetail: fighterWithChoices);
      expect(fighter.needsOriginStep, isTrue);
      expect(fighter.steps, contains(WizardStep.origin));
      expect(fighter.originStepTitleOf(l), 'Your class');
      expect(fighter.originStepLabelOf(l), 'Class choices');

      final both = fighter.copyWith(
        race: const RaceDetail(
          index: 'half-elf',
          name: 'Half-Elf',
          speed: 30,
          choices: OriginChoiceSpec(kinds: {'skills'}),
        ),
      );
      expect(both.originStepTitleOf(l), 'Your origin and your class');
      expect(both.originStepLabelOf(l), 'Origin and class choices');
    });

    test('a language class choice is asked in the step and the one of an option waits', () {
      final state = WizardState(
        originPlan: OriginChoices.fromJson(
          makeOriginChoicesJson([
            ...firstClassChoicesJson(),
            makeOriginChoiceJson(
              key: 'class.idioma',
              name: 'Idioma de ejemplo',
              kind: 'Language',
              source: 'class',
              freeText: true,
              options: const [],
            ),
            makeOriginChoiceJson(key: 'race.languages', kind: 'Language', required: 0),
          ]),
        ),
      );
      expect(state.originChoices.map((c) => c.key), [
        'class.fighting-style',
        'class.estilo-arma-weapon',
        'class.gaming-set',
        'class.idioma',
      ]);
      expect(
        state.visibleOriginChoices.map((c) => c.key),
        isNot(contains('class.estilo-arma-weapon')),
      );

      final picked = state.copyWith(
        originAnswers: {
          'class.fighting-style': const OriginAnswer(picks: ['estilo-arma']),
          'class.estilo-arma-weapon': const OriginAnswer(picks: ['longsword']),
        },
      );
      expect(picked.visibleOriginChoices.map((c) => c.key), contains('class.estilo-arma-weapon'));

      final changed = picked.copyWith(
        originAnswers: {
          ...picked.originAnswers,
          'class.fighting-style': const OriginAnswer(picks: ['estilo-defensa']),
        },
      );
      final answers = {for (final a in changed.toOriginAnswers()) a.key: a.selected};
      expect(answers['class.fighting-style'], ['estilo-defensa']);
      expect(answers['class.estilo-arma-weapon'], isEmpty);
    });
  });
}
