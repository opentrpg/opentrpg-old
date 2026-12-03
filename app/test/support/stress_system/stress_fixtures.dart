import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

import '../../helpers/app_pump.dart';
import '../../helpers/fakes.dart';
import '../../helpers/item_fakes.dart';
import '../../helpers/session_fakes.dart';

Map<String, dynamic> stressCharacterJson({int stress = 1}) => {
  'id': 'ch1',
  'campaignId': 'c1',
  'ownerUserId': 'u1',
  'ownerDisplayName': 'Usuario Demo',
  'name': 'Vex',
  'status': 'Active',
  'stress': stress,
  'sheet': const <String, dynamic>{},
};

AppFakes stressFakes({CampaignRole role = CampaignRole.player, FakeSessionsRepository? sessions}) {
  final inventory = FakeInventoryRepository(
    items: {
      'ch1': [
        const CharacterItem(
          id: 'it1',
          effective: EffectiveItem(name: 'Rope', category: 'gear'),
        ),
      ],
    },
  );
  return AppFakes(
    campaigns: FakeCampaignsRepository(
      campaigns: [
        makeCampaign(
          name: 'Night Shift',
          description: 'A crew in trouble.',
          myRole: role,
          systemId: 'stress',
        ),
      ],
    ),
    inventory: inventory,
    sessions: sessions,
  );
}
