import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'hidden_choices_kit_fixtures.dart';
import 'hidden_choices_fixtures.dart';

void main() {
  group('creation wizard: what is hidden is not sent', () {
    test('an expertise in a skill that is no longer offered is discarded', () {
      final state = WizardState(
        originPlan: OriginChoices.fromJson(makeOriginChoicesJson(hiddenClassPlan())),
        originAnswers: {
          'class.expertise': const OriginAnswer(picks: ['arcana']),
          'class.style': const OriginAnswer(picks: ['estilo-defensa']),
        },
      );
      expect(hiddenPicks(state)['class.expertise'], ['arcana']);

      final replanned = state.copyWith(
        originPlan: OriginChoices.fromJson(
          makeOriginChoicesJson(hiddenClassPlan(expertise: ['athletics', 'history'])),
        ),
      );
      expect(replanned.prunedOriginAnswers['class.expertise']?.picks, isEmpty);
      expect(hiddenPicks(replanned)['class.expertise'], isEmpty);
      expect(hiddenPicks(replanned)['class.style'], [
        'estilo-defensa',
      ], reason: 'what is visible stays');
    });

    test('an option with a requirement and a choice with a requirement are discarded together', () {
      final state = WizardState(
        originPlan: OriginChoices.fromJson(makeOriginChoicesJson(hiddenClassPlan())),
        originAnswers: {
          'class.skills': const OriginAnswer(picks: ['stealth']),
          'class.expertise': const OriginAnswer(picks: ['stealth']),
          'class.style': const OriginAnswer(picks: ['estilo-arma']),
          'class.style-weapon': const OriginAnswer(picks: ['longsword']),
        },
      );
      expect(hiddenPicks(state)['class.expertise'], ['stealth']);
      expect(hiddenPicks(state)['class.style-weapon'], ['longsword']);

      final changed = state.copyWith(
        originAnswers: {
          ...state.originAnswers,
          'class.skills': const OriginAnswer(picks: ['deception']),
          'class.style': const OriginAnswer(picks: ['estilo-defensa']),
        },
      );
      final pruned = changed.prunedOriginAnswers;
      expect(pruned['class.expertise']?.picks, isEmpty);
      expect(pruned.containsKey('class.style-weapon'), isFalse);
      expect(hiddenPicks(changed)['class.expertise'], isEmpty);
      expect(hiddenPicks(changed)['class.style-weapon'], isEmpty);
    });

    test('the controller cleans the state as soon as something stops being shown', () async {
      final characters = FakeCharactersRepository()
        ..originPlan = makeOriginChoicesJson(hiddenClassPlan());
      final fakes = AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
        characters: characters,
        catalog: hiddenCatalog(),
      );
      final container = ProviderContainer(overrides: fakes.overrides);
      addTearDown(container.dispose);
      final provider = characterWizardControllerProvider(hiddenArgs);
      container.listen(provider, (_, _) {});
      final controller = container.read(provider.notifier);
      WizardState state() => container.read(provider);
      OriginChoice choice(String key) => state().originChoices.firstWhere((c) => c.key == key);

      controller.setName('Brunhild');
      await controller.selectClass('rogue');
      await controller.loadOrigin();
      expect(state().originPlan, isNotNull);

      controller.toggleOriginOption(choice('class.skills'), 'stealth');
      controller.toggleOriginOption(choice('class.expertise'), 'stealth');
      controller.toggleOriginOption(choice('class.style'), 'estilo-arma');
      controller.toggleOriginOption(choice('class.style-weapon'), 'longsword');
      expect(state().originAnswers['class.expertise']?.picks, ['stealth']);
      expect(state().originAnswers['class.style-weapon']?.picks, ['longsword']);

      controller.toggleOriginOption(choice('class.skills'), 'stealth');
      expect(state().originAnswers['class.expertise']?.picks, isEmpty);
      controller.toggleOriginOption(choice('class.style'), 'estilo-defensa');
      expect(state().originAnswers.containsKey('class.style-weapon'), isFalse);
      expect(hiddenPicks(state())['class.style-weapon'], isEmpty);

      controller.toggleOriginOption(choice('class.expertise'), 'arcana');
      characters.originPlan = makeOriginChoicesJson(hiddenClassPlan(expertise: ['athletics']));
      await controller.loadOrigin();
      expect(state().originAnswers['class.expertise']?.picks, isEmpty);
      expect(hiddenPicks(state())['class.expertise'], isEmpty);
    });
  });
}
