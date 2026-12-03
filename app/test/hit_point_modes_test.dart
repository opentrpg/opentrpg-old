import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/session/campaign_rules.dart';

import 'content_packs_catalog_fixtures.dart';
import 'content_packs_fixtures.dart';
import 'helpers/character_fakes.dart';
import 'helpers/hit_point_mode_fakes.dart';
import 'wizard_fixtures.dart';

const _settings = '/campaigns/c1/general/settings';

void main() {
  test('the campaign rules read the declared modes and which are allowed', () {
    final rules = CampaignRules.fromJson({
      'hitPointModes': [
        inventedHitPointModeJson('fixed', allowed: false),
        inventedHitPointModeJson('roll'),
        {'index': 'x', 'kind': 'other', 'name': 'Other'},
      ],
    });
    expect(rules.hitPointModes.map((m) => m.mode), [HpMode.fixed, HpMode.roll]);
    expect(rules.allowedHitPointModes.single.displayName, 'Invented dice way');
    expect(rules.isEmpty, isFalse);
    expect(const CampaignRules().isEmpty, isTrue);
  });

  testWidgets('the DM picks the allowed modes and at least one stays on', (tester) async {
    final characters = FakeCharactersRepository()
      ..campaignRulesById['c1'] = inventedHitPointRules();
    await pumpPackApp(tester, location: _settings, characters: characters);

    expect(find.text('Invented steady way'), findsOneWidget);
    expect(find.text('Invented dice way'), findsOneWidget);
    await tapByKey(tester, 'campaign-rules-hp-mode-fixed');
    expect(characters.hitPointModesSaves.single, ['roll']);
    final roll = find.byKey(const Key('campaign-rules-hp-mode-roll'));
    expect(tester.widget<FilterChip>(roll).selected, isTrue);
    expect(tester.widget<FilterChip>(roll).onSelected, isNull);

    await tapByKey(tester, 'campaign-rules-hp-mode-fixed');
    expect(characters.hitPointModesSaves.last, ['fixed', 'roll']);
  });

  testWidgets('without declared modes the section is not shown', (tester) async {
    await pumpPackApp(tester, location: _settings, characters: FakeCharactersRepository());
    expect(find.byKey(const Key('campaign-rules-hp-modes')), findsNothing);
  });

  testWidgets('the wizard offers the allowed modes by name and remembers the choice', (
    tester,
  ) async {
    final setup = await pumpWizard(tester, rules: inventedHitPointRules());
    await wizardName(tester);
    await wizardNext(tester);
    await wizardTap(tester, find.byKey(const Key('race-human')));
    await wizardNext(tester);
    expect(find.text('Invented steady way'), findsOneWidget);
    await wizardTap(tester, find.byKey(const Key('wizard-hp-mode-roll')));
    final state = setup.container.read(characterWizardControllerProvider(wizardArgs));
    expect(state.hpMode, HpMode.roll);
  });

  testWidgets('one allowed mode: the wizard shows no chooser', (tester) async {
    await pumpWizard(tester, rules: inventedHitPointRules(roll: false));
    await wizardName(tester);
    await wizardNext(tester);
    await wizardTap(tester, find.byKey(const Key('race-human')));
    await wizardNext(tester);
    expect(find.byKey(const Key('wizard-hp-mode')), findsNothing);
    expect(
      ProviderScope.containerOf(tester.element(find.byKey(const Key('step-class'))))
          .read(characterWizardControllerProvider(wizardArgs))
          .hpMode,
      HpMode.fixed,
    );
  });
}
