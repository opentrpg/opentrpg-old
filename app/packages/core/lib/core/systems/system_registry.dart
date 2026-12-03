import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/campaigns/data/campaigns_controller.dart';
import '../../features/characters/data/characters_controller.dart';
import '../../features/systems/domain/game_system.dart';
import 'game_system_ui.dart';
import 'unsupported_system_ui.dart';

final gameSystemsProvider = Provider<List<GameSystemUi>>((ref) => const []);

final gameSystemUiProvider = Provider.family<GameSystemUi, String>((ref, systemId) {
  for (final system in ref.watch(gameSystemsProvider)) {
    if (system.id == systemId) return system;
  }
  return UnsupportedSystemUi(systemId);
});

final defaultGameSystemUiProvider = Provider<GameSystemUi>((ref) {
  final systems = ref.watch(gameSystemsProvider);
  for (final system in systems) {
    if (system.id == defaultGameSystemId) return system;
  }
  return systems.isEmpty ? const UnsupportedSystemUi(defaultGameSystemId) : systems.first;
});

final campaignSystemUiProvider = Provider.autoDispose.family<GameSystemUi, String>((
  ref,
  campaignId,
) {
  final systemId = ref.watch(
    campaignDetailControllerProvider(campaignId).select((campaign) => campaign.value?.systemId),
  );
  return systemId == null
      ? ref.watch(defaultGameSystemUiProvider)
      : ref.watch(gameSystemUiProvider(systemId));
});

final characterSystemUiProvider = Provider.autoDispose.family<GameSystemUi, String>((
  ref,
  characterId,
) {
  final campaignId = ref.watch(
    characterControllerProvider(characterId).select((character) => character.value?.campaignId),
  );
  return campaignId == null
      ? ref.watch(defaultGameSystemUiProvider)
      : ref.watch(campaignSystemUiProvider(campaignId));
});
