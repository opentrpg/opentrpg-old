import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/activity/activity_repository.dart';
import '../../features/activity/dm_feed.dart';
import '../../features/campaigns/data/campaigns_controller.dart';
import '../../features/characters/data/character_refresh.dart';
import '../../features/characters/data/characters_controller.dart';
import '../../features/content_packs/data/campaign_content_packs_controller.dart';
import '../../features/items/data/items_controllers.dart';
import '../../features/maps/data/maps_controllers.dart';
import '../../features/session/data/session_controllers.dart';
import '../../features/sessions/data/sessions_controllers.dart';
import '../catalog/catalog_sources.dart';
import '../systems/system_registry.dart';
import 'realtime_events.dart';

class CampaignRefresher {
  CampaignRefresher(this.ref, this.campaignId);

  final Ref ref;
  final String campaignId;

  void handle(CampaignEvent event) {
    switch (event) {
      case CharacterUpdated(
        characterId: final String characterId,
        delta: final CharacterDelta delta,
      ):
        applyCharacterDelta(ref, campaignId, characterId, delta);
      case CharacterUpdated(:final characterId):
        _refreshCharacters(characterId);
      case ShopUpdated(:final entityId):
        ref.invalidate(shopsControllerProvider(campaignId));
        entityId == null
            ? ref.invalidate(shopControllerProvider)
            : ref.invalidate(shopControllerProvider(entityId));
      case PartyStashUpdated():
        ref.invalidate(stashControllerProvider(campaignId));
      case ChangeRequestUpdated():
        ref.invalidate(changeRequestsControllerProvider);
      case ChangeRequestResolved(:final characterId):
        ref.invalidate(changeRequestsControllerProvider);
        _refreshCharacters(characterId);
      case InvitationReceived():
        ref.invalidate(myInvitationsControllerProvider);
      case MembersUpdated():
        ref.invalidate(campaignInvitationsProvider(campaignId));
        ref.invalidate(myInvitationsControllerProvider);
        ref.read(campaignDetailControllerProvider(campaignId).notifier).refreshMembers();
      case MessageReceived():
        ref.invalidate(messagesControllerProvider(campaignId));
        ref.invalidate(unreadMessagesCountProvider(campaignId));
      case MessageRead():
        ref.invalidate(messagesControllerProvider(campaignId));
      case SessionUpdated(:final entityId):
        _refreshSessions(entityId);
      case RestRequestUpdated(:final characterId):
        ref.invalidate(restRequestsControllerProvider(campaignId));
        _refreshCharacters(characterId);
      case MembershipRemoved():
        ref.invalidate(campaignsControllerProvider);
      case CampaignUpdated():
        _refreshContentPacks();
      case MapUpdated():
        refreshMaps();
      case MapFogUpdated(:final entityId):
        ref.invalidate(mapsControllerProvider(campaignId));
        entityId == null
            ? ref.invalidate(mapDetailControllerProvider)
            : ref.invalidate(mapDetailControllerProvider(entityId));
      case ActivityLogged(:final entityId):
        ref.invalidate(activityHistoryProvider(campaignId));
        final outcomes = ref.read(campaignSystemUiProvider(campaignId)).rollOutcomes;
        unawaited(ref.read(dmFeedProvider.notifier).onActivity(campaignId, entityId, outcomes));
      case SyncGap():
        refreshAll();
      case UnknownCampaignEvent():
        ref.read(campaignSystemUiProvider(campaignId)).onRealtimeEvent(ref, event);
    }
  }

  void _refreshContentPacks() {
    ref.invalidate(campaignContentPacksControllerProvider(campaignId));
    ref.read(campaignCatalogRevisionProvider(campaignId).notifier).bump();
    _refreshCharacters(null);
  }

  void refreshMaps() {
    ref.invalidate(mapsControllerProvider(campaignId));
    ref.invalidate(mapDetailControllerProvider);
  }

  void _refreshCharacters(String? characterId) =>
      refreshCampaignCharacters(ref, campaignId, characterId);

  void _refreshSessions(String? sessionId) {
    ref.invalidate(sessionsControllerProvider(campaignId));
    sessionId == null
        ? ref.invalidate(sessionControllerProvider)
        : ref.invalidate(sessionControllerProvider(sessionId));
    ref.invalidate(journalControllerProvider(campaignId));
    ref.invalidate(mySessionsControllerProvider);
  }

  void refreshAll() {
    _refreshCharacters(null);
    ref.invalidate(restRequestsControllerProvider(campaignId));
    ref.invalidate(shopsControllerProvider(campaignId));
    ref.invalidate(shopControllerProvider);
    ref.invalidate(stashControllerProvider(campaignId));
    ref.invalidate(changeRequestsControllerProvider);
    ref.invalidate(messagesControllerProvider(campaignId));
    ref.invalidate(unreadMessagesCountProvider(campaignId));
    _refreshSessions(null);
    refreshMaps();
    ref.invalidate(campaignContentPacksControllerProvider(campaignId));
    ref.read(campaignCatalogRevisionProvider(campaignId).notifier).bump();
    ref.invalidate(activityHistoryProvider(campaignId));
    ref.read(campaignSystemUiProvider(campaignId)).onRealtimeRefresh(ref, campaignId);
  }
}
