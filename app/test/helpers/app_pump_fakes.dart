import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/activity/activity_repository.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/content_packs/data/campaign_content_packs_repository.dart';
import 'package:opentrpg_core/features/items/data/campaign_items_repository.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/features/items/data/shops_repository.dart';
import 'package:opentrpg_core/features/session/data/messages_repository.dart';
import 'package:opentrpg_core/features/session/data/rest_requests_repository.dart';
import 'package:opentrpg_core/features/session/data/stash_repository.dart';
import 'package:opentrpg_core/features/sessions/data/sessions_controllers.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/session/data/party_repository.dart';

import 'catalog_fakes.dart';
import 'character_fakes.dart';
import 'content_pack_fakes.dart';
import 'fakes.dart';
import 'item_fakes.dart';
import 'party_fakes.dart';
import 'session_fakes.dart';

class AppFakes {
  factory AppFakes({
    FakeCampaignsRepository? campaigns,
    FakeCharactersRepository? characters,
    FakeInventoryRepository? inventory,
    FakeShopsRepository? shops,
    FakeCampaignItemsRepository? campaignItems,
    FakeCatalogRepository? catalog,
    FakeSessionsRepository? sessions,
    FakePartyRepository? party,
    FakeStashRepository? stash,
    FakeMessagesRepository? messages,
    FakeRestRequestsRepository? restRequests,
    FakeCampaignContentPacksRepository? contentPacks,
  }) {
    final items = inventory ?? FakeInventoryRepository();
    return AppFakes._(
      campaigns: campaigns ?? FakeCampaignsRepository(campaigns: [makeCampaign()]),
      characters: characters ?? FakeCharactersRepository(),
      inventory: items,
      shops: shops ?? FakeShopsRepository(inventory: items),
      campaignItems: campaignItems ?? FakeCampaignItemsRepository(),
      catalog: catalog ?? FakeCatalogRepository(),
      sessions: sessions ?? FakeSessionsRepository(),
      party: party ?? FakePartyRepository(),
      stash: stash ?? FakeStashRepository(inventory: items),
      messages: messages ?? FakeMessagesRepository(),
      restRequests: restRequests ?? FakeRestRequestsRepository(),
      contentPacks: contentPacks ?? FakeCampaignContentPacksRepository(),
    );
  }

  AppFakes._({
    required this.campaigns,
    required this.characters,
    required this.inventory,
    required this.shops,
    required this.campaignItems,
    required this.catalog,
    required this.sessions,
    required this.party,
    required this.stash,
    required this.messages,
    required this.restRequests,
    required this.contentPacks,
  });

  final FakeCampaignsRepository campaigns;
  final FakeCharactersRepository characters;
  final FakeInventoryRepository inventory;
  final FakeShopsRepository shops;
  final FakeCampaignItemsRepository campaignItems;
  final FakeCatalogRepository catalog;
  final FakeSessionsRepository sessions;
  final FakePartyRepository party;
  final FakeStashRepository stash;
  final FakeMessagesRepository messages;
  final FakeRestRequestsRepository restRequests;
  final FakeCampaignContentPacksRepository contentPacks;

  final FakeActivityRepository activity = FakeActivityRepository();

  List<Override> get overrides => [
    campaignsRepositoryProvider.overrideWithValue(campaigns),
    ...fakeCharactersOverrides(characters),
    inventoryRepositoryProvider.overrideWithValue(inventory),
    shopsRepositoryProvider.overrideWithValue(shops),
    campaignItemsRepositoryProvider.overrideWithValue(campaignItems),
    catalogRepositoryProvider.overrideWithValue(catalog),
    sessionsOverride(sessions),
    sessionsClockProvider.overrideWithValue(() => sessionsTestNow),
    partyRepositoryProvider.overrideWithValue(party),
    stashRepositoryProvider.overrideWithValue(stash),
    messagesRepositoryProvider.overrideWithValue(messages),
    restRequestsRepositoryProvider.overrideWithValue(restRequests),
    campaignContentPacksRepositoryProvider.overrideWithValue(contentPacks),
    activityRepositoryProvider.overrideWithValue(activity),
    fakeSystemsOverride(),
    dnd5eSystemsOverride(),
  ];
}

class FakeActivityRepository implements ActivityRepository {
  final entries = <ActivityEntry>[];

  @override
  Future<void> log(
    String campaignId, {
    String? characterId,
    required ActivityKind kind,
    required String title,
    String? detail,
  }) async => entries.insert(
    0,
    ActivityEntry(
      id: 'a${entries.length}',
      kind: kind,
      title: title,
      detail: detail,
      characterId: characterId,
    ),
  );

  @override
  Future<List<ActivityEntry>> list(String campaignId) async => List.of(entries);
}
