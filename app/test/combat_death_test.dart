import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';
import 'combat_fixtures.dart';

FakeCharactersRepository _dead() {
  final json = makeCharacterJson(
    status: 'Active',
    ownerUserId: 'u1',
    hitPointsCurrent: 0,
    temporaryHitPoints: 0,
    combat: makeCombatJson(),
  );
  json
    ..['isDead'] = true
    ..['deathSaveFailures'] = 3;
  return FakeCharactersRepository(characters: [json]);
}

void main() {
  group('death', () {
    testWidgets('the sheet shows a dead character without death saves nor healing', (tester) async {
      await pumpCombat(tester, characters: _dead());

      expect(find.byKey(const Key('dead-label')), findsOneWidget);
      expect(find.text('Dead'), findsOneWidget);
      expect(find.byKey(const Key('death-failure-0')), findsNothing);
      expect(find.byKey(const Key('roll-death-save')), findsNothing);
      expect(find.byKey(const Key('death-save-banner')), findsNothing);
      expect(tester.widget<FilledButton>(find.byKey(const Key('hp-adjust'))).onPressed, isNull);
      expect(find.byKey(const Key('revive')), findsNothing);
    });

    testWidgets('the DM returns the character to life from the sheet', (tester) async {
      final characters = _dead();
      await pumpCombat(tester, characters: characters, role: CampaignRole.dm);

      await tapCombat(tester, 'revive');

      expect(characters.revives, ['ch1']);
      expect(find.byKey(const Key('dead-notice')), findsNothing);
      expect(find.text('Thorin is back to life.'), findsOneWidget);
    });

    testWidgets('the DM table marks the dead and returns them to life', (tester) async {
      final characters = FakeCharactersRepository(
        isDm: true,
        characters: [makeCharacterJson(status: 'Active')],
      );
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.owner)]),
          characters: characters,
          party: FakePartyRepository(
            members: [makePartyMember(hitPointsCurrent: 0, deathSaveFailures: 3, isDead: true)],
          ),
        ),
      );

      expect(tester.widget<Text>(find.byKey(const Key('party-death-ch1'))).data, 'Dead');
      await tapCombat(tester, find.byKey(const Key('party-member-ch1')));
      expect(find.byKey(const Key('dead-notice')), findsOneWidget);
      await tapCombat(tester, find.byKey(const Key('revive')));
      expect(characters.revives, ['ch1']);
    });
  });
}
