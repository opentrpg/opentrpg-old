import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import '../../characters/data/characters_controller.dart';
import '../data/campaigns_controller.dart';
import '../domain/campaign_models.dart';

class UnassignedCharactersBanner extends ConsumerWidget {
  const UnassignedCharactersBanner({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(campaignDetailControllerProvider(campaignId)).value?.myRole;
    if (role != CampaignRole.owner) return const SizedBox.shrink();
    final count =
        ref
            .watch(campaignCharactersControllerProvider(campaignId))
            .value
            ?.where((c) => c.isAwaitingAssignment)
            .length ??
        0;
    if (count == 0) return const SizedBox.shrink();
    return ReservedGold(reason: GoldReason.pending, child: _banner(context, count));
  }

  Widget _banner(BuildContext context, int count) {
    final tokens = context.tokens;
    return Material(
      key: const Key('unassigned-characters-banner'),
      color: Color.alphaBlend(tokens.oldGold.withValues(alpha: 0.18), tokens.stone),
      child: InkWell(
        onTap: () => context.push(AppRoutes.assignCharacters(campaignId)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.person_search_outlined, size: 20, color: tokens.oldGold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.unassignedBannerText(count),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: tokens.bone),
                ),
              ),
              Text(
                context.l10n.unassignedBannerAction,
                style: TextStyle(color: tokens.oldGoldText),
              ),
              Icon(Icons.chevron_right, color: tokens.oldGoldText),
            ],
          ),
        ),
      ),
    );
  }
}
