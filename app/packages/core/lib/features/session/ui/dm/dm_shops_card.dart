import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/components.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/offline_widgets.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../campaigns/domain/campaign_models.dart';
import '../../../items/data/items_controllers.dart';
import '../../../items/data/models.dart' show ShopSummary;
import '../session_feedback.dart';

class DmShopsCard extends ConsumerWidget {
  const DmShopsCard({super.key, required this.campaign});

  final CampaignDetail campaign;

  Future<void> _toggle(BuildContext context, WidgetRef ref, ShopSummary shop, bool open) {
    final strings = context.l10n;
    return runTableAction(
      context,
      () => ref.read(shopsControllerProvider(campaign.id).notifier).setOpen(shop.id, open),
      success: open
          ? strings.sessionDmShopOpened(shop.name)
          : strings.sessionDmShopClosed(shop.name),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final shops = ref.watch(shopsControllerProvider(campaign.id));
    return ParchmentCard(
      key: const Key('dm-shops'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(AppIcons.coins, color: context.tokens.boneMuted),
              const SizedBox(width: 8),
              Expanded(child: Text(strings.sessionDmShops, style: theme.textTheme.titleMedium)),
            ],
          ),
          shops.when(
            skipLoadingOnReload: true,
            loading: () => const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => TextButton(
              onPressed: () => ref.invalidate(shopsControllerProvider(campaign.id)),
              child: Text(strings.sessionShopsError),
            ),
            data: (list) => list.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(strings.sessionDmNoShops),
                  )
                : Column(
                    children: [
                      for (final shop in list)
                        OfflineAware(
                          builder: (context, canWrite) => SwitchListTile(
                            key: Key('dm-shop-${shop.id}'),
                            contentPadding: EdgeInsets.zero,
                            title: Text(shop.name),
                            subtitle: Text(
                              shop.isOpen
                                  ? strings.sessionDmShopOpen
                                  : strings.sessionDmShopClosedState,
                            ),
                            value: shop.isOpen,
                            onChanged: canWrite
                                ? (open) => _toggle(context, ref, shop, open)
                                : null,
                            secondary: IconButton(
                              key: Key('dm-shop-open-${shop.id}'),
                              tooltip: strings.sessionDmShopOpenTooltip,
                              onPressed: () => context.push(AppRoutes.shop(campaign.id, shop.id)),
                              icon: const AppIcon(AppIcons.treasure),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
