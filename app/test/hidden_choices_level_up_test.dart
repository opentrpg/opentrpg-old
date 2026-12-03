import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_dnd5e/characters/data/level_up_controller.dart';

import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'hidden_choices_fixtures.dart';

void main() {
  group('level up: what is hidden is not sent', () {
    Future<ProviderContainer> load() async {
      final characters = FakeCharactersRepository(
        characters: [makeCharacterJson(id: 'ch1', status: 'Active', pendingLevelUpTo: 3)],
      );
      characters.levelUpPlans[''] = hiddenLevelUpPlan(hiddenLevelUpChoices());
      final container = ProviderContainer(overrides: [...fakeCharactersOverrides(characters)]);
      addTearDown(container.dispose);
      container.listen(levelUpControllerProvider('ch1'), (_, _) {});
      await pumpEventQueue();
      return container;
    }

    test('the expertise in a skill that is no longer chosen is discarded', () async {
      final container = await load();
      final provider = levelUpControllerProvider('ch1');
      final controller = container.read(provider.notifier);
      LevelUpState state() => container.read(provider);
      controller.setHitPoints('5');
      controller.toggleOption(state().choiceOf('skills')!, 'arcana');
      controller.toggleOption(state().choiceOf('expertise')!, 'arcana');
      expect(state().selectionOf('expertise').selected, ['arcana']);

      controller.toggleOption(state().choiceOf('skills')!, 'arcana');
      expect(state().selectionOf('expertise').selected, isEmpty);
      final sent = {for (final a in state().request.choices) a.key: a.selected};
      expect(sent['expertise'], isEmpty, reason: 'a required choice travels empty');
    });

    test('the choice of an option that is no longer chosen is discarded', () async {
      final container = await load();
      final provider = levelUpControllerProvider('ch1');
      final controller = container.read(provider.notifier);
      LevelUpState state() => container.read(provider);
      controller.setHitPoints('5');
      controller.toggleOption(state().choiceOf('style')!, 'estilo-arma');
      controller.toggleOption(state().choiceOf('style-weapon')!, 'longsword');
      expect(state().selectionOf('style-weapon').selected, ['longsword']);

      controller.toggleOption(state().choiceOf('style')!, 'estilo-defensa');
      expect(state().choiceOf('style-weapon'), isNull);
      expect(state().selections.containsKey('style-weapon'), isFalse);
      final sent = {for (final a in state().request.choices) a.key: a.selected};
      expect(sent['style'], ['estilo-defensa']);
      expect(sent.containsKey('style-weapon'), isFalse);
    });
  });

  group('server errors', () {
    test('problemErrors and problemMessage read the detail and the field errors', () {
      final error = dioError(
        400,
        data: {
          'title': 'Datos no válidos.',
          'status': 400,
          'detail': '<arcana> no es una opción de <Pericia>.',
          'errors': {
            'Choices': ['Faltan 2 elecciones.', '<arcana> no es una opción de <Pericia>.'],
            'Name': 'Demasiado largo.',
          },
        },
      );
      expect(problemErrors(error), {
        'Choices': ['Faltan 2 elecciones.', '<arcana> no es una opción de <Pericia>.'],
        'Name': ['Demasiado largo.'],
      });
      expect(
        problemMessage(error),
        '<arcana> no es una opción de <Pericia>.\nFaltan 2 elecciones.\nDemasiado largo.',
      );
      expect(problemMessage(dioError(400, data: {'title': 'x'})), isNull);
      expect(problemMessage(dioError(500)), isNull);
      expect(problemErrors(dioError(null)), isEmpty);

      expect(
        describeLevelUpError(
          dioError(
            400,
            data: {
              'errors': {
                'HitPointsRolled': ['Entre 1 y 8.'],
              },
            },
          ),
        ),
        'Entre 1 y 8.',
      );
      expect(
        describeLevelUpError(dioError(400)),
        'The data sent is not valid for this character.',
      );
    });
  });
}
