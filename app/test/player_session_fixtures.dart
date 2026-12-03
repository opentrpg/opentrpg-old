import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/party_fakes.dart';

final swordItem = makeCharacterItem(id: 'sword', equipped: true);
final potionItem = makeCharacterItem(
  id: 'potion',
  templateId: 't-potion',
  quantity: 2,
  effective: makeEffective(name: 'Potion of Healing', category: 'Consumable', damageDice: null),
);
final ropeItem = makeCharacterItem(
  id: 'rope',
  templateId: 't-rope',
  effective: makeEffective(name: 'Rope', category: 'AdventuringGear', damageDice: null),
);
final wandItem = makeCharacterItem(
  id: 'wand',
  templateId: 't-wand',
  charges: 7,
  effective: makeEffective(name: 'Wand of Magic Missiles', category: 'MagicItem', damageDice: null),
);

Future<AppFakes> pumpPlayerSession(
  WidgetTester tester, {
  List<Map<String, dynamic>>? characters,
  FakeInventoryRepository? inventory,
  FakeStashRepository? stash,
  FakeMessagesRepository? messages,
  bool playersCanTake = false,
  List<Override> overrides = const [],
  FakeRealtimeHub? realtime,
}) async {
  final items =
      inventory ??
      FakeInventoryRepository(
        items: {
          'ch1': [swordItem, potionItem, ropeItem, wandItem],
        },
      );
  final fakes = AppFakes(
    campaigns: FakeCampaignsRepository(
      campaigns: [
        makeCampaign(myRole: CampaignRole.player, playersCanTakeFromStash: playersCanTake),
      ],
    ),
    characters: FakeCharactersRepository(
      characters:
          characters ??
          [
            makeCharacterJson(status: 'Active', combat: makeCombatJson()),
            makeCharacterJson(id: 'ch2', name: 'Elara', ownerUserId: 'p2', status: 'Active'),
          ],
    ),
    inventory: items,
    stash: stash ?? FakeStashRepository(inventory: items, playersCanTake: playersCanTake),
    messages: messages,
  );
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/player',
    fakes: fakes,
    overrides: overrides,
    realtime: realtime,
  );
  return fakes;
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openDetailView(WidgetTester tester) =>
    tapAndSettle(tester, find.byKey(const Key('player-subview-detail')));
