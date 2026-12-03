import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/level_up_controller.dart';

import 'helpers/character_fakes.dart';
import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('LevelUpController', () {
    Future<(ProviderContainer, FakeCharactersRepository)> load(Map<String, dynamic> plan) async {
      final characters = FakeCharactersRepository(characters: [levelUpCharacterJson()]);
      characters.levelUpPlans[''] = plan;
      final container = ProviderContainer(overrides: [...fakeCharactersOverrides(characters)]);
      addTearDown(container.dispose);
      container.listen(levelUpControllerProvider('ch1'), (_, _) {});
      await pumpEventQueue();
      return (container, characters);
    }

    test('Confirm is enabled only with every choice complete', () async {
      final (container, _) = await load(archetypeLevelUpPlan());
      final provider = levelUpControllerProvider('ch1');
      final controller = container.read(provider.notifier);
      LevelUpState state() => container.read(provider);

      expect(state().plan, isNotNull);
      expect(controller.canConfirm, isFalse);
      controller.setHitPoints('8');
      expect(controller.canConfirm, isFalse, reason: 'the subclass is missing');

      final subclass = state().choiceOf('subclass')!;
      controller.toggleOption(subclass, 'tactician');
      expect(state().steps.map((s) => s.id), [
        'class',
        'hp',
        'choice-subclass',
        'choice-maneuvers',
        'review',
      ]);
      final maneuvers = state().choiceOf('maneuvers')!;
      controller.toggleOption(maneuvers, 'feint');
      controller.toggleOption(maneuvers, 'parry');
      expect(controller.canConfirm, isFalse);
      expect(state().validateChoice(maneuvers), 'Choose 3 options');

      controller.toggleOption(maneuvers, 'sweep');
      expect(controller.canConfirm, isTrue);
      expect(state().request.toJson()['choices'], [
        {
          'key': 'subclass',
          'selected': ['tactician'],
        },
        {
          'key': 'maneuvers',
          'selected': ['feint', 'parry', 'sweep'],
        },
      ]);

      controller.toggleOption(subclass, 'champion');
      expect(state().choiceOf('maneuvers'), isNull);
      expect(state().selections.containsKey('maneuvers'), isFalse);
      expect(controller.canConfirm, isTrue);
    });

    test('a choice with nothing to pick nor replace is neither a step nor counted', () async {
      final plan = archetypeLevelUpPlan();
      plan['choices'] = [
        ...plan['choices'] as List,
        levelUpChoiceJson('formulas', 'Formulas', 'OptionSet', choose: 0),
      ];
      final (container, _) = await load(plan);
      final state = container.read(levelUpControllerProvider('ch1'));

      expect(state.steps.map((s) => s.id), ['class', 'hp', 'choice-subclass', 'review']);
      expect(state.choiceOf('formulas'), isNull);
    });

    test('a replacement asks for one more option and travels in replaced', () async {
      final (container, _) = await load(
        levelUpPlanJson(
          choices: [
            levelUpChoiceJson(
              'cantrips',
              'Cantrips',
              'CantripsKnown',
              choose: 0,
              replace: replaceEveryLevelJson,
              options: [levelUpOptionJson('mage-hand', 'Mage Hand', spellLevel: 0)],
              known: [
                {'index': 'light', 'name': 'Light'},
              ],
            ),
          ],
        ),
      );
      final provider = levelUpControllerProvider('ch1');
      final controller = container.read(provider.notifier);
      LevelUpState state() => container.read(provider);
      controller.setHitPoints('3');
      final cantrips = state().choiceOf('cantrips')!;
      expect(state().neededPicks(cantrips), 0);
      expect(controller.canConfirm, isTrue, reason: 'replacing is optional');
      expect(state().request.choices, isEmpty);

      controller.setReplaced(cantrips, 'light');
      expect(state().neededPicks(cantrips), 1);
      expect(controller.canConfirm, isFalse);
      controller.toggleOption(cantrips, 'mage-hand');
      expect(controller.canConfirm, isTrue);
      expect(state().request.toJson()['choices'], [
        {
          'key': 'cantrips',
          'selected': ['mage-hand'],
          'replaced': ['light'],
        },
      ]);

      controller.setReplaced(cantrips, null);
      expect(state().selectionOf('cantrips').selected, isEmpty);
    });

    test('a replace count of 2 lets two known picks be replaced at once', () async {
      final (container, _) = await load(
        levelUpPlanJson(
          choices: [
            levelUpChoiceJson(
              'cantrips',
              'Cantrips',
              'CantripsKnown',
              choose: 0,
              replace: {...replaceEveryLevelJson, 'count': 2},
              options: [
                levelUpOptionJson('mage-hand', 'Mage Hand', spellLevel: 0),
                levelUpOptionJson('shocking-grasp', 'Shocking Grasp', spellLevel: 0),
              ],
              known: [
                {'index': 'light', 'name': 'Light'},
                {'index': 'message', 'name': 'Message'},
                {'index': 'mending', 'name': 'Mending'},
              ],
            ),
          ],
        ),
      );
      final controller = container.read(levelUpControllerProvider('ch1').notifier);
      LevelUpState state() => container.read(levelUpControllerProvider('ch1'));
      final cantrips = state().choiceOf('cantrips')!;
      controller.toggleReplaced(cantrips, 'light');
      controller.toggleReplaced(cantrips, 'message');
      controller.toggleReplaced(cantrips, 'mending');
      expect(state().selectionOf('cantrips').replaced, ['light', 'message']);
      expect(state().neededPicks(cantrips), 2);
      controller.toggleReplaced(cantrips, 'light');
      expect(state().selectionOf('cantrips').replaced, ['message']);
    });

    test('changing class requests the plan again', () async {
      final (container, characters) = await load(archetypeLevelUpPlan());
      characters.levelUpPlans['rogue'] = {...archetypeLevelUpPlan(), 'classIndex': 'rogue'};
      final controller = container.read(levelUpControllerProvider('ch1').notifier);
      await controller.selectClass('rogue');
      expect(characters.levelUpPlanRequests, [null, 'rogue']);
      expect(container.read(levelUpControllerProvider('ch1')).plan!.classIndex, 'rogue');
    });
  });
}
