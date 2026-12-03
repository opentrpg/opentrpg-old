import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../items/data/items_controllers.dart';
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
