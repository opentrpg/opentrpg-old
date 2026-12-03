import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/optional_rules.dart';
import 'package:opentrpg_dnd5e/session/campaign_rules.dart';

import 'helpers/character_fakes.dart';
import 'origin_choices_fixtures.dart';

void main() {
  group('campaign starter feat', () {
    Map<String, dynamic> starterChoice() => makeOriginChoiceJson(
      key: 'campaign.starterFeat',
      name: 'Dote inicial',
      kind: 'Feat',
      source: 'campaign',
      required: 0,
      options: [
        {
          'index': 'ejemplo-chispa',
          'name': 'Chispa de ejemplo',
          'eligible': true,
          'description': ['Una dote inicial ficticia.'],
        },
      ],
    );

    CampaignRules starterRule({required bool enabled}) => CampaignRules(
      optionalRules: [
        OptionalRule(
          index: 'test-starter-feats',
          kind: starterFeatsRuleKind,
          name: 'Invented starter feats',
          enabled: enabled,
        ),
      ],
    );
    final enabled = starterRule(enabled: true);

    testWidgets('with the setting on the optional step appears and saves the feat', (tester) async {
      final characters = await originToBackground(
        tester,
        choices: [...halfElfChoicesJson(withLanguages: false), starterChoice()],
        rules: enabled,
      );
      await originNext(tester);
      expect(find.byKey(const Key('step-origin')), findsOneWidget);
      expect(find.text('Step 7 of 10 · Race and background choices'), findsOneWidget);
      expect(find.text('Chispa de ejemplo'), findsNothing);
      await originTap(tester, find.byKey(const Key('origin-option-race.abilityBonuses-str')));
      await originTap(tester, find.byKey(const Key('origin-option-race.abilityBonuses-wis')));
      await originTap(tester, find.byKey(const Key('origin-option-race.skills-perception')));
      await originNext(tester);

      expect(find.byKey(const Key('step-starter-feat')), findsOneWidget);
      expect(find.text('Step 8 of 10 · Starter feat'), findsOneWidget);
      expect(find.text('Campaign · optional'), findsOneWidget);
      await originTap(
        tester,
        find.byKey(const Key('origin-option-campaign.starterFeat-ejemplo-chispa')),
      );
      await originNext(tester);

      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
      expect(characters.originSaves.last.last, {
        'key': 'campaign.starterFeat',
        'selected': {'feat': 'ejemplo-chispa'},
      });
    });

    testWidgets('a feat that removes saving throws asks which and subtracts class skills', (
      tester,
    ) async {
      final choice = makeOriginChoiceJson(
        key: 'campaign.starterFeat',
        name: 'Dote inicial',
        kind: 'Feat',
        source: 'campaign',
        required: 0,
        options: [
          {
            'index': 'ejemplo-renuncia',
            'name': 'Renuncia de ejemplo',
            'eligible': true,
            'description': ['Una dote inicial ficticia.'],
            'removeSavingThrows': {
              'choose': 1,
              'from': ['str', 'con'],
            },
            'skillChoicesDelta': -1,
          },
        ],
      );
      final characters = await originToBackground(
        tester,
        race: 'human',
        choices: [choice],
        rules: enabled,
      );
      await originNext(tester);
      expect(find.byKey(const Key('step-starter-feat')), findsOneWidget);
      expect(find.byKey(const Key('origin-removed-saves-title')), findsNothing);

      await originTap(
        tester,
        find.byKey(const Key('origin-option-campaign.starterFeat-ejemplo-renuncia')),
      );
      expect(find.byKey(const Key('origin-removed-save-str')), findsOneWidget);
      expect(find.byKey(const Key('origin-removed-save-dex')), findsNothing);
      expect(find.byKey(const Key('origin-skill-delta')), findsOneWidget);

      await originNext(tester);
      expect(
        find.text('Dote inicial: choose the saving throw you lose with Renuncia de ejemplo'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('step-starter-feat')), findsOneWidget);

      await originTap(tester, find.byKey(const Key('origin-removed-save-con')));
      await originNext(tester);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
      expect(characters.originSaves.last.last, {
        'key': 'campaign.starterFeat',
        'selected': {
          'feat': 'ejemplo-renuncia',
          'removedSavingThrows': ['con'],
        },
      });

      for (
        var i = 0;
        i < 5 && find.byKey(const Key('wizard-skills-counter')).evaluate().isEmpty;
        i++
      ) {
        await originTap(tester, find.byKey(const Key('wizard-back')));
      }
      expect(find.text('Class skills 1/1'), findsOneWidget);
      expect(find.byKey(const Key('wizard-skills-delta')), findsOneWidget);
    });

    testWidgets('it is optional: it continues without choosing any', (tester) async {
      await originToBackground(tester, race: 'human', choices: [starterChoice()], rules: enabled);
      await originNext(tester);
      expect(find.byKey(const Key('step-origin')), findsNothing);
      expect(find.byKey(const Key('step-starter-feat')), findsOneWidget);
      await originNext(tester);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
    });

    testWidgets('without the setting on there is no step', (tester) async {
      await originToBackground(
        tester,
        race: 'human',
        choices: [starterChoice()],
        rules: starterRule(enabled: false),
      );
      await originNext(tester);
      expect(find.byKey(const Key('step-starter-feat')), findsNothing);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
    });
  });
}
