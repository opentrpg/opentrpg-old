import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('NPC: the DM levels it up with the wizard', () {
    Future<void> sheet(WidgetTester tester, {required CampaignRole role, String? owner}) async {
      final characters = FakeCharactersRepository(
        characters: [levelUpCharacterJson(pendingLevelUpTo: null)..['ownerUserId'] = owner],
      );
      characters.levelUpPlans[''] = levelUpPlanJson();
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
          characters: characters,
        ),
        size: const Size(800, 2400),
      );
    }

    testWidgets('on an NPC, "Level up to 3" opens the wizard without a granted level', (
      tester,
    ) async {
      await sheet(tester, role: CampaignRole.dm);
      final button = find.byKey(const Key('character-level-up'));
      expect(button, findsOneWidget);
      expect(find.text('Level up to 3'), findsOneWidget);

      await levelUpTap(tester, button);
      expect(find.byKey(const Key('levelup-page')), findsOneWidget);
      expect(find.byKey(const Key('levelup-load-error')), findsNothing);
    });

    testWidgets(
      'a character with a player is levelled by the player: the DM does not see the button',
      (tester) async {
        await sheet(tester, role: CampaignRole.dm, owner: 'u2');
        expect(find.byKey(const Key('character-level-up')), findsNothing);
      },
    );

    testWidgets('a player does not see the button on an NPC', (tester) async {
      await sheet(tester, role: CampaignRole.player);
      expect(find.byKey(const Key('character-level-up')), findsNothing);
    });
  });
}
