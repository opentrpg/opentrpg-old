import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/realtime/character_delta.dart';
import '../../../core/systems/system_registry.dart';
import '../../items/data/items_controllers.dart';
import 'character_cues.dart';
import 'characters_controller.dart';

final campaignCharactersChangedProvider = Provider.autoDispose.family<Object, String>(
  (ref, campaignId) => Object(),
);

void refreshCampaignCharacters(Ref ref, String campaignId, String? characterId) {
  final list = campaignCharactersControllerProvider(campaignId);
  if (characterId == null) {
    ref.invalidate(characterControllerProvider);
    ref.invalidate(inventoryControllerProvider);
    ref.invalidate(list);
  } else {
    ref.invalidate(characterControllerProvider(characterId));
    ref.invalidate(inventoryControllerProvider(characterId));
    if (ref.exists(list)) ref.read(list.notifier).refreshEntry(characterId);
  }
  ref.invalidate(campaignCharactersChangedProvider(campaignId));
}

typedef CharacterDeltaEvent = ({String characterId, CharacterDelta delta});

class CharacterDeltaFeed extends Notifier<CharacterDeltaEvent?> {
  CharacterDeltaFeed(this.campaignId);

  final String campaignId;

  @override
  CharacterDeltaEvent? build() => null;

  void publish(CharacterDeltaEvent event) => state = event;
}

final characterDeltaFeedProvider = NotifierProvider.autoDispose
    .family<CharacterDeltaFeed, CharacterDeltaEvent?, String>(CharacterDeltaFeed.new);

void applyCharacterDelta(Ref ref, String campaignId, String characterId, CharacterDelta delta) {
  final patch = ref.read(campaignSystemUiProvider(campaignId)).deltaPatch;
  final list = campaignCharactersControllerProvider(campaignId);
  if (ref.exists(list) && !ref.read(list.notifier).applyDelta(characterId, delta, patch)) {
    ref.read(list.notifier).refreshEntry(characterId);
  }
  final sheet = characterControllerProvider(characterId);
  if (ref.exists(sheet)) {
    final before = ref.read(sheet).value;
    if (ref.read(sheet.notifier).applyDelta(delta, patch)) {
      cueCharacterChange(ref, campaignId, before, ref.read(sheet).value, delta);
    } else {
      ref.invalidate(sheet);
      ref.invalidate(inventoryControllerProvider(characterId));
    }
  }
  final feed = characterDeltaFeedProvider(campaignId);
  if (ref.exists(feed)) ref.read(feed.notifier).publish((characterId: characterId, delta: delta));
}
