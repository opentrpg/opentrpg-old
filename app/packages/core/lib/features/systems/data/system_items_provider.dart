import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../campaigns/data/campaign_detail_controller.dart';
import '../domain/game_system.dart';
import 'systems_repository.dart';

final systemItemsProvider = Provider.family<SystemItems, String?>((ref, systemId) {
  final systems = ref.watch(systemsProvider).value ?? const <GameSystem>[];
  final wanted = systemId == null || systemId.isEmpty ? null : systemId;
  for (final system in systems) {
    if (wanted == null ? system.isDefault : system.id == wanted) return system.items;
  }
  return wanted == null && systems.isNotEmpty ? systems.first.items : const SystemItems();
});

final campaignSystemItemsProvider = Provider.autoDispose.family<SystemItems, String>((
  ref,
  campaignId,
) {
  final systemId = ref.watch(
    campaignDetailControllerProvider(campaignId).select((campaign) => campaign.value?.systemId),
  );
  return ref.watch(systemItemsProvider(systemId));
});
