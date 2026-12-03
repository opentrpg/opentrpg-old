import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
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
      expect(find.text('Versión 5.1 · Siempre activo'), findsOneWidget);
      final tile = find.byKey(const Key('campaign-pack-$examplePackId'));
      expect(tester.widget<SwitchListTile>(tile).value, isFalse);
      expect(find.byKey(const Key('campaign-packs-save')), findsNothing);

      await tapAndSettle(tester, tile);
      expect(tester.widget<SwitchListTile>(tile).value, isTrue);
      await tapByKey(tester, 'campaign-packs-save');

      expect(packs.saved.single.campaignId, 'c1');
      expect(packs.saved.single.packIds, {examplePackId});
      expect(find.text('Paquetes de la campaña guardados.'), findsOneWidget);
      expect(find.byKey(const Key('campaign-packs-save')), findsNothing);
      expect(tester.widget<SwitchListTile>(tile).value, isTrue);
    });

    testWidgets('without starter feats in the packs there is no switch', (tester) async {
      await pumpPackApp(tester, location: '/campaigns/c1/general/settings');

      expect(find.text('Contenido y reglas'), findsOneWidget);
      expect(find.byKey(const Key('campaign-rules-starter-feats')), findsNothing);
    });

    testWidgets('the starter feats switch is saved with PUT', (tester) async {
      final characters = FakeCharactersRepository()
        ..campaignRulesById['c1'] = const CampaignRules(starterFeatsAvailable: true);
      await pumpPackApp(
        tester,
        location: '/campaigns/c1/general/settings',
        enabled: {examplePackId},
        characters: characters,
      );

      final toggle = find.byKey(const Key('campaign-rules-starter-feats'));
      expect(find.text('Starter feats'), findsOneWidget);
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);

      await tapAndSettle(tester, toggle);
      expect(characters.rulesSaves.single, (campaignId: 'c1', starterFeatsEnabled: true));
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
      expect(find.text('Starter feats enabled.'), findsOneWidget);
    });

    testWidgets('warns about a required pack and enables it with one tap', (tester) async {
      final (:packs, catalog: _, router: _) = await pumpPackApp(
        tester,
        location: '/campaigns/c1/general/settings',
        packs: const [srdCampaignPack, packNeedingBestiary, bestiaryPack],
      );

      expect(find.text('Versión 1.0.0 · Requiere: Bestiario de Ejemplo'), findsOneWidget);
      await tapByKey(tester, 'campaign-pack-$examplePackId');

      expect(find.byKey(const Key('campaign-pack-missing-$examplePackId')), findsOneWidget);
      expect(
        find.text('«Reinos de Ejemplo» requiere «Bestiario de Ejemplo»: actívalo también.'),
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
