import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

void main() {
  testWidgets('the campaign card names every character of the player, active ones first', (
    tester,
  ) async {
    await pumpRealApp(
      tester,
      location: '/',
      fakes: AppFakes(
        campaigns: FakeCampaignsRepository(
          campaigns: [makeCampaign(id: 'c2', name: 'La Torre', myRole: CampaignRole.player)],
        ),
        characters: FakeCharactersRepository(
          characters: [
            makeCharacterJson(id: 'a', campaignId: 'c2', name: 'Clavija'),
            makeCharacterJson(id: 'b', campaignId: 'c2', name: 'Mirela', status: 'Active'),
            makeCharacterJson(id: 'c', campaignId: 'c2', name: 'Teodric', status: 'Active'),
            makeCharacterJson(
              id: 'd',
              campaignId: 'c2',
              name: 'Ortiga',
              ownerUserId: 'p2',
              status: 'Active',
            ),
          ],
        ),
      ),
    );

    final line = tester.widget<Text>(find.byKey(const Key('campaign-role-c2')));
    expect(line.data, 'Mirela · Teodric · Clavija');
  });
}
