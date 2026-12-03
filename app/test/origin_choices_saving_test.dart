import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';
import 'package:opentrpg_dnd5e/characters/ui/wizard/character_wizard_page.dart';

import 'helpers/fakes.dart';
import 'origin_choices_fixtures.dart';

void main() {
  group('race and background choices in creation', () {
    testWidgets('on submit the choices are saved again after the complete sheet', (tester) async {
      final characters = await originToBackground(
        tester,
        choices: halfElfChoicesJson(withLanguages: false),
      );
      await originNext(tester);
      await originTap(tester, find.byKey(const Key('origin-option-race.abilityBonuses-str')));
      await originTap(tester, find.byKey(const Key('origin-option-race.abilityBonuses-dex')));
      await originTap(tester, find.byKey(const Key('origin-option-race.skills-insight')));
      await originNext(tester);
      expect(characters.originSaves, hasLength(1));

      await originNext(tester);
      await originTap(tester, find.byKey(const Key('wizard-submit')));

      expect(characters.created, hasLength(1), reason: 'the draft is reused');
      expect(characters.patches, hasLength(2));
      expect(characters.patches.last.proficiencies, isNotNull);
      expect(characters.originSaves, hasLength(2));
      expect(characters.originSaves.last.first['selected'], ['str', 'dex']);
    });

    testWidgets('a failure to save keeps the step and shows the reason', (tester) async {
      final characters = await originToBackground(
        tester,
        choices: halfElfChoicesJson(withLanguages: false),
      );
      characters.originSaveError = dioError(
        400,
        data: {'detail': 'La habilidad ya la tienes.', 'code': 'x'},
      );
      await originNext(tester);
      await originTap(tester, find.byKey(const Key('origin-option-race.abilityBonuses-str')));
      await originTap(tester, find.byKey(const Key('origin-option-race.abilityBonuses-dex')));
      await originTap(tester, find.byKey(const Key('origin-option-race.skills-insight')));
      await originNext(tester);

      expect(find.byKey(const Key('step-origin')), findsOneWidget);
      expect(find.text('La habilidad ya la tienes.'), findsOneWidget);
    });

    testWidgets('discarding the wizard deletes the created draft', (tester) async {
      final characters = await originToBackground(tester, pushed: true);
      await originNext(tester);
      expect(characters.created, hasLength(1));

      final state = ProviderScope.containerOf(tester.element(find.byType(CharacterWizardPage)))
          .read(characterWizardControllerProvider(originArgs));
      expect(state.originChoices.map((c) => c.key), ['race.abilityBonuses', 'race.skills']);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('wizard-discard')));
      await tester.pumpAndSettle();
      expect(characters.deleted, ['new1']);
    });

    testWidgets('a race without choices adds neither the step nor a draft', (tester) async {
      final characters = await originToBackground(tester, race: 'human');
      await originNext(tester);
      expect(find.byKey(const Key('step-origin')), findsNothing);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
      expect(characters.created, isEmpty);
    });
  });
}
