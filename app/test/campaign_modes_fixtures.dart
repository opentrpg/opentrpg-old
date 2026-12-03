import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' show Condition;
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/party_fakes.dart';

AppFakes buildCampaignFakes({
  CampaignRole role = CampaignRole.owner,
  FakePartyRepository? party,
  FakeStashRepository? stash,
  FakeMessagesRepository? messages,
  FakeShopsRepository? shops,
  FakeInventoryRepository? inventory,
}) => AppFakes(
  campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
  party: party,
  stash: stash,
  messages: messages,
  shops: shops,
  inventory: inventory,
  catalog: FakeCatalogRepository(
    conditionList: const [
      Condition(index: 'poisoned', name: 'Envenenado'),
      Condition(index: 'prone', name: 'Derribado'),
    ],
  ),
);

FakePartyRepository buildPartyRepository() => FakePartyRepository(
  members: [
    makePartyMember(
      temporaryHitPoints: 3,
      conditions: const [CharacterCondition(index: 'poisoned')],
      concentratingOnSpellIndex: 'bless',
    ),
    makePartyMember(
      id: 'ch2',
      name: 'Elara',
      ownerUserId: 'p2',
      classIndex: 'wizard',
      hitPointsCurrent: 0,
      hitPointsMax: 14,
      deathSaveFailures: 1,
    ),
  ],
);

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
