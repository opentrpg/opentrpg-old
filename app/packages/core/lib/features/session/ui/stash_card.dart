import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_registry.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../data/session_controllers.dart';
import 'session_feedback.dart';
import 'stash_actions.dart';
import 'stash_content.dart';

class PartyStashCard extends ConsumerWidget {
  const PartyStashCard({
    super.key,
    required this.campaign,
    this.characters = const [],
    this.takerCharacterId,
  });

  final CampaignDetail campaign;
  final List<TableCharacter> characters;
  final String? takerCharacterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final isDm = campaign.myRole.isAtLeastDm;
    final stash = ref.watch(stashControllerProvider(campaign.id));
    final actions = StashActions(
      campaign: campaign,
      characters: characters,
      takerCharacterId: takerCharacterId,
    );

    return ParchmentCard(
      key: const Key('stash-card'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(AppIcons.treasure, color: tokens.boneMuted),
              const SizedBox(width: 8),
              Expanded(child: Text(strings.sessionStashTitle, style: theme.textTheme.titleMedium)),
              if (isDm)
                OfflineAware(
                  builder: (context, canWrite) => IconButton(
                    key: const Key('stash-add'),
                    tooltip: strings.sessionStashAddTitle,
                    onPressed: canWrite ? () => actions.add(context) : null,
                    icon: const AppIcon(AppIcons.treasure),
                  ),
                ),
            ],
          ),
          stash.when(
            skipLoadingOnReload: true,
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(describeTableError(error)),
                TextButton(
                  onPressed: () => ref.invalidate(stashControllerProvider(campaign.id)),
                  child: Text(strings.sessionRetry),
                ),
              ],
            ),
            data: (data) => StashContent(
              system: ref.watch(campaignSystemUiProvider(campaign.id)),
              stash: data,
              isDm: isDm,
              canTake: !isDm && data.playersCanTakeFromStash && takerCharacterId != null,
              onAdjustGold: () => actions.adjustMoney(context, ref),
              onSplitGold: () => actions.splitMoney(context, ref),
              onPlayersCanTake: (value) => actions.setPlayersCanTake(context, ref, value),
              onTake: (item) => actions.take(context, ref, item),
              onGiveTo: (item) => actions.giveTo(context, ref, item),
              onEdit: (item) => actions.edit(context, ref, item),
              onRemove: (item) => actions.remove(context, ref, item),
            ),
          ),
        ],
      ),
    );
  }
}
