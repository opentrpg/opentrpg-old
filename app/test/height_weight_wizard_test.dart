import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';
import 'package:opentrpg_dnd5e/characters/data/wizard/wizard_state.dart';
import 'package:opentrpg_dnd5e/characters/data/wizard/wizard_state_scores.dart';
import 'package:opentrpg_dnd5e/characters/ui/wizard/character_wizard_page.dart';

import 'height_weight_fixtures.dart';

void main() {
  group('wizard', () {
    testWidgets('rolling fills height and weight with the subrace table', (tester) async {
      await pumpHeightWeight(tester, location: '/campaigns/c1/characters/new');
      await tester.enterText(find.byKey(const Key('wizard-name')), 'Merlina');
      await tapHeightWeight(tester, find.byKey(const Key('wizard-next')));

      await tapHeightWeight(tester, find.byKey(const Key('race-folk')));
      await tapHeightWeight(tester, find.byKey(const Key('subrace-short-folk')));
      await tapHeightWeight(tester, find.byKey(const Key('basics-roll-height-weight')));
      expect(fieldText(tester, 'basics-height'), '58');
      expect(fieldText(tester, 'basics-weight'), '164');
      expect(find.text('Height 2d8 = 8 → 4\' 10" · Weight 2d4 = 8 → 164 lb'), findsOneWidget);
      expect(find.text('4\' 10" (147 cm) · 164 lb (74 kg)'), findsOneWidget);
      await tapHeightWeight(tester, find.byKey(const Key('subrace-tall-folk')));
      await tapHeightWeight(tester, find.byKey(const Key('basics-roll-height-weight')));
      expect(fieldText(tester, 'basics-height'), '68');
      expect(fieldText(tester, 'basics-weight'), '128');

      final container = ProviderScope.containerOf(tester.element(find.byType(CharacterWizardPage)));
      final state = container.read(characterWizardControllerProvider(wizardArgs));
      expect((state.heightInches, state.weightPounds), (68, 128));
    });

    test('create sends height and weight inside system, nothing when both are empty', () {
      expect(const WizardState(heightText: '68', weightText: '128').creationSystem, {
        'heightInches': 68,
        'weightPounds': 128,
      });
      expect(const WizardState(weightText: '128').creationSystem, {'weightPounds': 128});
      expect(const WizardState().creationSystem, isNull);
    });

    testWidgets('without a table there are only fields and an out of range value blocks the step', (
      tester,
    ) async {
      await pumpHeightWeight(tester, location: '/campaigns/c1/characters/new');
      await tester.enterText(find.byKey(const Key('wizard-name')), 'Merlina');
      await tapHeightWeight(tester, find.byKey(const Key('wizard-next')));
      await tapHeightWeight(tester, find.byKey(const Key('race-human')));

      expect(find.byKey(const Key('basics-height')), findsOneWidget);
      expect(find.byKey(const Key('basics-roll-height-weight')), findsNothing);
      expect(
        find.text('This race has no height and weight table; type them by hand.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('basics-no-height-weight-table')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('basics-height')), '250');
      await tapHeightWeight(tester, find.byKey(const Key('wizard-next')));
      expect(find.text('The height must be a whole number between 1 and 200 inches'), findsWidgets);
      expect(find.byKey(const Key('step-race')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('basics-height')), '70');
      await tapHeightWeight(tester, find.byKey(const Key('wizard-next')));
      expect(find.byKey(const Key('step-race')), findsNothing);
    });
  });
}
