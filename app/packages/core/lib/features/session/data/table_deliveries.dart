import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/icons.dart';
import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';
import 'messages_controller.dart';

const tableDeliveriesShown = 10;

final tableDeliveriesProvider = Provider.autoDispose.family<List<TableDelivery>, String>((
  ref,
  campaignId,
) {
  final l = lookupCoreLocalizations(deviceLocale());
  final messages = ref.watch(messagesControllerProvider(campaignId)).value ?? const [];
  final system = ref.watch(campaignSystemUiProvider(campaignId));
  final all = [
    for (final m in messages)
      if (m.sentAt != null)
        TableDelivery(
          key: 'message:${m.id}',
          kind: DeliveryKind.message,
          icon: AppIcons.envelope,
          title: l.todoMessage,
          characterId: m.characterId,
          characterName: m.characterName,
          sentAt: m.sentAt!,
          seenAt: m.readAt,
        ),
    ...system.tableDeliveries(ref, campaignId),
  ]..sort((a, b) => b.sentAt.compareTo(a.sentAt));
  return all.take(tableDeliveriesShown).toList();
});
