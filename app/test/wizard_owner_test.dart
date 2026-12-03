import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

import 'wizard_fixtures.dart';

void main() {
  group('owner', () {
    testWidgets('a player does not choose an owner', (tester) async {
      await pumpWizard(tester);
      expect(find.byKey(const Key('wizard-owner')), findsNothing);
    });

    testWidgets('the DM selector starts at NPC and offers only players, without "Yo"', (
      tester,
    ) async {
      await pumpWizard(tester, role: CampaignRole.dm);

      expect(find.text('NPC (no player)'), findsOneWidget);
      await wizardTap(tester, find.byKey(const Key('wizard-owner')));
      expect(find.text('Yo (por defecto)'), findsNothing);
      expect(find.text('Usuario Demo'), findsNothing);
      await wizardTap(tester, find.text('Beto').last);

      final state = ProviderScope.containerOf(tester.element(find.byKey(const Key('step-name'))))
          .read(characterWizardControllerProvider(wizardArgs));
      expect(state.owner, (userId: 'p2'));
    });

    testWidgets('a DM chooses the owner and can arrive with ownerUserId', (tester) async {
      final setup = await pumpWizard(
        tester,
        role: CampaignRole.dm,
        location: '/campaigns/c1/characters/new?ownerUserId=p2',
      );

      expect(find.byKey(const Key('wizard-owner')), findsOneWidget);
      expect(find.text('Beto'), findsOneWidget);
      const args = (campaignId: 'c1', ownerUserId: 'p2');
      expect(setup.container.read(characterWizardControllerProvider(args)).owner, (userId: 'p2'));

      await wizardTap(tester, find.byKey(const Key('wizard-owner')));
      await wizardTap(tester, find.text('NPC (no player)').last);
      final state = setup.container.read(characterWizardControllerProvider(args));
      expect(state.owner, (userId: null));
    });
  });
}
