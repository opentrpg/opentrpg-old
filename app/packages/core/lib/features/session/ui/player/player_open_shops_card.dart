import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/reserved_gold.dart';
import '../../../../core/theme/textures.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../items/data/items_controllers.dart';

class PlayerOpenShopsCard extends ConsumerWidget {
  const PlayerOpenShopsCard({super.key, required this.campaignId, required this.characterId});

  final String campaignId;
  final String characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final shops = ref.watch(shopsControllerProvider(campaignId));
    final open = [
      for (final s in shops.value ?? const [])
        if (s.isOpen) s,
    ];
    return RuneCard(
      key: const Key('player-shops'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ReservedGold(
                reason: GoldReason.pending,
                child: Badge(
                  key: const Key('player-shops-dot'),
                  isLabelVisible: open.isNotEmpty,
                  child: AppIcon(AppIcons.coins, color: context.tokens.boneMuted),
                ),
              ),
              const SizedBox(width: 8),
              Text(strings.sessionPlayerOpenShops, style: theme.textTheme.titleMedium),
            ],
          ),
          if (shops.isLoading && shops.value == null)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (shops.hasError && shops.value == null)
            TextButton(
              onPressed: () => ref.invalidate(shopsControllerProvider(campaignId)),
              child: Text(strings.sessionShopsError),
            )
          else if (open.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(strings.sessionPlayerNoShops, key: const Key('player-shops-empty')),
            )
          else
            for (final shop in open)
              ListTile(
                key: Key('player-shop-${shop.id}'),
                contentPadding: EdgeInsets.zero,
                leading: const AppIcon(AppIcons.treasure),
                title: Text(shop.name),
                subtitle: shop.description == null || shop.description!.isEmpty
                    ? null
                    : Text(shop.description!, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    context.push(AppRoutes.shop(campaignId, shop.id, characterId: characterId)),
              ),
        ],
      ),
    );
  }
}
