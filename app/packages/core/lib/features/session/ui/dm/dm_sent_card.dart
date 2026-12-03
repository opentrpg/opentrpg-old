import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/systems/table_delivery.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/styled_card.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/arrow_text.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../sessions/domain/session_dates.dart';
import '../../data/table_deliveries.dart';

class DmSentCard extends ConsumerWidget {
  const DmSentCard({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final deliveries = ref.watch(tableDeliveriesProvider(campaignId));
    return StyledCard(
      key: const Key('dm-sent'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIcon(AppIcons.seal, color: context.tokens.boneMuted),
              const SizedBox(width: 8),
              Expanded(child: Text(strings.sessionDmSent, style: theme.textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 4),
          if (deliveries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                strings.sessionDmSentEmpty,
                style: theme.textTheme.bodySmall?.copyWith(color: context.tokens.boneMuted),
              ),
            )
          else
            for (final d in deliveries) DeliveryLine(delivery: d),
        ],
      ),
    );
  }
}

class DeliveryLine extends StatelessWidget {
  const DeliveryLine({super.key, required this.delivery});

  final TableDelivery delivery;

  @override
  Widget build(BuildContext context) {
    final d = delivery;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Padding(
      key: Key('dm-sent-${d.key}'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(
            d.icon,
            size: 20,
            color: d.kind == DeliveryKind.message ? tokens.arcaneText : tokens.boneMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ArrowText(
                  context.l10n.sessionDmSentLine(d.title, d.characterName),
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  deliveryStages(context, d),
                  style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String deliveryStages(BuildContext context, TableDelivery d) {
  final strings = context.l10n;
  final locale = Localizations.localeOf(context);
  String at(DateTime value) {
    final local = value.toLocal();
    final now = DateTime.now();
    final today = local.year == now.year && local.month == now.month && local.day == now.day;
    return today ? formatTime(local) : formatNumericDateTime(local, locale);
  }

  final seen = d.seenAt;
  final completed = d.completedAt;
  return [
    strings.sessionDmSentAt(at(d.sentAt)),
    if (seen != null)
      d.kind == DeliveryKind.message
          ? strings.sessionDmReadAt(at(seen))
          : strings.sessionDmSeenAt(at(seen)),
    if (completed != null) strings.sessionDmCompletedAt(at(completed)),
  ].join(' · ');
}
