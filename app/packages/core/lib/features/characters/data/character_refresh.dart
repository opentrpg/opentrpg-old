import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../items/data/items_controllers.dart';
import 'characters_controller.dart';

final campaignCharactersChangedProvider = Provider.autoDispose.family<Object, String>(
  (ref, campaignId) => Object(),
);

void refreshCampaignCharacters(Ref ref, String campaignId, String? characterId) {
  if (characterId == null) {
    ref.invalidate(characterControllerProvider);
    ref.invalidate(inventoryControllerProvider);
  } else {
    ref.invalidate(characterControllerProvider(characterId));
    ref.invalidate(inventoryControllerProvider(characterId));
  }
  ref.invalidate(campaignCharactersControllerProvider(campaignId));
  ref.invalidate(campaignCharactersChangedProvider(campaignId));
}
