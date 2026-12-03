import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'content_packs_catalog_fixtures.dart';
import 'content_packs_fixtures.dart';
import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/content_pack_fakes.dart';
import 'helpers/fakes.dart';

void main() {
  group('flow', () {
    testWidgets('enabling the pack makes the wizard offer the new class', (tester) async {
      final (packs: _, catalog: _, :router) = await pumpPackApp(
        tester,
        location: '/campaigns/c1/characters/new',
      );

      Future<void> toClassStep() async {
        await tester.enterText(find.byKey(const Key('wizard-name')), 'Merlina');
        await tester.pumpAndSettle();
        await tapByKey(tester, 'wizard-next');
        await tapByKey(tester, 'race-human');
        await tapByKey(tester, 'wizard-next');
        expect(find.byKey(const Key('step-class')), findsOneWidget);
      }

      await toClassStep();
      expect(find.byKey(const Key('class-fighter')), findsOneWidget);
      expect(find.byKey(Key('class-${alchemistSummary.index}')), findsNothing);

      router.go('/campaigns/c1/general/settings');
      await tester.pumpAndSettle();
      await tapByKey(tester, 'campaign-pack-$examplePackId');
      await tapByKey(tester, 'campaign-packs-save');

      router.go('/campaigns/c1/characters/new');
      await tester.pumpAndSettle();
      await toClassStep();
      expect(find.byKey(const Key('class-fighter')), findsOneWidget);
      expect(find.byKey(Key('class-${alchemistSummary.index}')), findsOneWidget);

      await tapByKey(tester, 'class-${alchemistSummary.index}');
      await tapByKey(tester, 'wizard-next');
      expect(find.byKey(const Key('step-class')), findsNothing);
    });
  });

  group('creating a campaign', () {
    testWidgets('after creating it opens Content and continues to the detail', (tester) async {
      final campaigns = FakeCampaignsRepository();
      final contentPacks = FakeCampaignContentPacksRepository(
        packs: const [srdCampaignPack, examplePack],
      );
      final router = await pumpRealApp(
        tester,
        location: '/',
        fakes: AppFakes(campaigns: campaigns, contentPacks: contentPacks),
      );

      await tapByKey(tester, 'campaigns-new');
      await tester.enterText(find.byKey(const Key('campaign-name')), 'Campaña de ejemplo');
      await tapByKey(tester, 'campaign-form-submit');

      expect(find.byKey(const Key('campaign-content-setup')), findsOneWidget);
      expect(locationOf(router), '/campaigns/c1/content-setup');
      expect(find.text('Content and rules'), findsOneWidget);
      await tapByKey(tester, 'campaign-pack-$examplePackId');
      await tapByKey(tester, 'campaign-packs-save');
      expect(contentPacks.saved.single.campaignId, 'c1');
      expect(contentPacks.saved.single.packIds, {examplePackId});

      await tapByKey(tester, 'campaign-content-setup-continue');
      expect(find.byKey(const Key('campaign-content-setup')), findsNothing);
      expect(locationOf(router), startsWith('/campaigns/c1'));
      expect(locationOf(router), isNot('/campaigns/c1/content-setup'));
    });
  });

  group('character sheet', () {
    Map<String, dynamic> invalidJson({String code = 'pack-disabled'}) => {
      'replaceKey': 'replace.reinos-ejemplo-dote',
      'classIndex': null,
      'key': 'origin-feat',
      'level': 1,
      'setId': 'feats',
      'item': {'index': 'reinos-ejemplo-dote', 'name': 'Dote de ejemplo'},
      'reason': '',
      'code': code,
    };

    testWidgets('a choice from a disabled pack explains it', (tester) async {
      final characters = FakeCharactersRepository(
        characters: [
          makeCharacterJson(status: 'Active', invalidChoices: [invalidJson()]),
        ],
      );
      characters.invalidPlans['ch1'] = {
        'characterId': 'ch1',
        'invalid': [invalidJson()],
        'choices': <Object>[],
      };
      final (packs: _, catalog: _, :router) = await pumpPackApp(
        tester,
        location: '/characters/ch1',
        role: CampaignRole.dm,
        characters: characters,
      );

      expect(find.text('There are choices from a disabled pack'), findsOneWidget);
      expect(
        find.text(
          'Dote de ejemplo: This content belongs to a content pack that is disabled in the campaign.',
        ),
        findsOneWidget,
      );

      router.push('/characters/ch1/invalid-choices');
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('invalid-choices-intro'))).data,
        startsWith('The DM has disabled the content pack'),
      );
    });

    testWidgets('choices whose content a pack update changed or removed explain it', (tester) async {
      final changed = invalidJson(code: 'content-changed');
      final removed = {
        ...invalidJson(code: 'content-removed'),
        'item': {'index': 'reinos-ejemplo-estilo', 'name': 'Estilo de ejemplo'},
      };
      final characters = FakeCharactersRepository(
        characters: [
          makeCharacterJson(status: 'Active', invalidChoices: [changed, removed]),
        ],
      );
      characters.invalidPlans['ch1'] = {
        'characterId': 'ch1',
        'invalid': [changed, removed],
        'choices': <Object>[],
      };
      final (packs: _, catalog: _, :router) = await pumpPackApp(
        tester,
        location: '/characters/ch1',
        role: CampaignRole.dm,
        characters: characters,
      );

      expect(
        find.text('There are choices whose content was removed or changed in a pack update'),
        findsOneWidget,
      );
      expect(
        find.text('Dote de ejemplo: A new version of its content pack changed it after you chose it.'),
        findsOneWidget,
      );
      expect(
        find.text('Estilo de ejemplo: A new version of its content pack removed it.'),
        findsOneWidget,
      );

      router.push('/characters/ch1/invalid-choices');
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('invalid-choices-intro'))).data,
        startsWith('A new version of a content pack removed or changed'),
      );
    });
  });
}
