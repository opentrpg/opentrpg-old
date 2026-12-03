import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/optional_rules.dart';
import 'package:opentrpg_dnd5e/session/campaign_rules.dart';

import 'content_packs_catalog_fixtures.dart';
import 'content_packs_fixtures.dart';
import 'helpers/character_fakes.dart';
import 'helpers/content_pack_fakes.dart';

void main() {
  group('campaign settings', () {
    testWidgets('the owner enables a pack and it is saved with PUT', (tester) async {
      final (:packs, catalog: _, router: _) = await pumpPackApp(
        tester,
        location: '/campaigns/c1/general/settings',
      );

      expect(find.byKey(const Key('campaign-packs')), findsOneWidget);
      expect(find.byKey(const Key('campaign-pack-srd-on')), findsOneWidget);
      expect(find.text('Base'), findsOneWidget);
      expect(find.text('Version 5.1 · Always on'), findsOneWidget);
      final tile = find.byKey(const Key('campaign-pack-$examplePackId'));
      expect(tester.widget<SwitchListTile>(tile).value, isFalse);
      expect(find.byKey(const Key('campaign-packs-save')), findsNothing);

      await tapAndSettle(tester, tile);
      expect(tester.widget<SwitchListTile>(tile).value, isTrue);
      await tapByKey(tester, 'campaign-packs-save');

      expect(packs.saved.single.campaignId, 'c1');
      expect(packs.saved.single.packIds, {examplePackId});
      expect(find.text('Campaign packs saved.'), findsOneWidget);
      expect(find.byKey(const Key('campaign-packs-save')), findsNothing);
      expect(tester.widget<SwitchListTile>(tile).value, isTrue);
    });

    testWidgets('starter feats are one more optional rule, saved with PUT', (tester) async {
      final characters = FakeCharactersRepository()
        ..campaignRulesById['c1'] = const CampaignRules(
          optionalRules: [
            OptionalRule(
              index: 'test-starter-feats',
              kind: starterFeatsRuleKind,
              name: 'Invented starter feats',
            ),
          ],
        );
      await pumpPackApp(
        tester,
        location: '/campaigns/c1/general/settings',
        enabled: {examplePackId},
        characters: characters,
      );

      expect(find.text('Content and rules'), findsOneWidget);
      expect(find.text('Invented starter feats'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('optional-rule-test-starter-feats-switch')));
      expect(characters.rulesSaves.single, 'c1');
      expect(characters.optionalRulesSaves.single.single.toJson(), {
        'index': 'test-starter-feats',
        'enabled': true,
      });
    });

    testWidgets('warns about a required pack and enables it with one tap', (tester) async {
      final (:packs, catalog: _, router: _) = await pumpPackApp(
        tester,
        location: '/campaigns/c1/general/settings',
        packs: const [srdCampaignPack, packNeedingBestiary, bestiaryPack],
      );

      expect(find.text('Version 1.0.0 · Requires: Bestiario de Ejemplo'), findsOneWidget);
      await tapByKey(tester, 'campaign-pack-$examplePackId');

      expect(find.byKey(const Key('campaign-pack-missing-$examplePackId')), findsOneWidget);
      expect(
        find.text('“Reinos de Ejemplo” requires “Bestiario de Ejemplo”: enable it too.'),
        findsOneWidget,
      );
      expect(
        tester.widget<FilledButton>(find.byKey(const Key('campaign-packs-save'))).onPressed,
        isNull,
      );

      await tapByKey(tester, 'campaign-pack-enable-required-$examplePackId');
      expect(find.byKey(const Key('campaign-pack-missing-$examplePackId')), findsNothing);
      expect(
        tester.widget<SwitchListTile>(find.byKey(const Key('campaign-pack-$bestiaryPackId'))).value,
        isTrue,
      );

      await tapByKey(tester, 'campaign-packs-save');
      expect(packs.saved.single.packIds, {examplePackId, bestiaryPackId});
    });

    testWidgets('the server error is shown in Spanish', (tester) async {
      final (:packs, catalog: _, router: _) = await pumpPackApp(
        tester,
        location: '/campaigns/c1/general/settings',
      );
      packs.saveError = campaignPacksInvalid(
        'missing-requirement',
        "El paquete 'Reinos de Ejemplo' requiere 'Otro': actívalo también.",
      );

      await tapByKey(tester, 'campaign-pack-$examplePackId');
      await tapByKey(tester, 'campaign-packs-save');

      expect(
        find.text("El paquete 'Reinos de Ejemplo' requiere 'Otro': actívalo también."),
        findsOneWidget,
      );
      expect(find.byKey(const Key('campaign-packs-save')), findsOneWidget);
    });

    testWidgets('discard goes back to what was saved', (tester) async {
      await pumpPackApp(
        tester,
        location: '/campaigns/c1/general/settings',
        enabled: {examplePackId},
      );
      final tile = find.byKey(const Key('campaign-pack-$examplePackId'));
      expect(tester.widget<SwitchListTile>(tile).value, isTrue);

      await tapAndSettle(tester, tile);
      expect(tester.widget<SwitchListTile>(tile).value, isFalse);
      await tapByKey(tester, 'campaign-packs-discard');

      expect(tester.widget<SwitchListTile>(tile).value, isTrue);
      expect(find.byKey(const Key('campaign-packs-save')), findsNothing);
    });
  });
}
