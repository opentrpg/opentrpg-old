import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import '../l10n/dnd5e_l10n.dart';
import 'data/party_repository.dart';
import 'level_grant.dart';

export 'level_grant.dart';

final levelGrantsProvider = FutureProvider.autoDispose.family<List<LevelGrant>, String>(
  (ref, campaignId) => ref.watch(partyRepositoryProvider).levelGrants(campaignId),
  retry: (_, _) => null,
);

List<TableDelivery> levelGrantDeliveries(Ref ref, String campaignId) {
  final grants = ref.watch(levelGrantsProvider(campaignId)).value ?? const <LevelGrant>[];
  final l = lookupDnd5eLocalizations(deviceLocale());
  return [
    for (final g in grants)
      TableDelivery(
        key: 'level:${g.id}',
        kind: DeliveryKind.task,
        icon: AppIcons.levelUp,
        title: l.partyMemberLevelUp(g.level),
        characterId: g.characterId,
        characterName: g.characterName,
        sentAt: g.grantedAt,
        seenAt: g.seenAt,
        completedAt: g.completedAt,
      ),
  ];
}
