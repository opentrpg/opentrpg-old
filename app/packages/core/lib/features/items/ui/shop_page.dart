import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/cache/stale_data.dart';
import '../../../core/characters/models.dart' show CharacterSummary;
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/fitting_app_bar.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../characters/data/characters_controller.dart';
import '../../characters/data/last_character_controller.dart';
import '../data/items_controllers.dart';
import '../data/models.dart';
import '../data/shops_repository.dart';
import 'effective_item_page.dart';
import 'item_feedback.dart';
import 'shop_actions.dart';
import 'shop_body.dart';
import 'shop_catalog_page.dart';
import 'shop_item_add_page.dart';
import '../../../core/alerts/alert_screens.dart';

export 'shop_body.dart' show buyerOf;
export 'shop_item_add_page.dart';

class ShopPage extends ConsumerStatefulWidget {
  const ShopPage({super.key, required this.campaignId, required this.shopId, this.characterId});

  final String campaignId;
  final String shopId;
  final String? characterId;

  @override
  ConsumerState<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends ConsumerState<ShopPage> {
  late String? _characterId =
      widget.characterId ?? ref.read(lastCharacterProvider(widget.campaignId));

  ShopController get _shop => ref.read(shopControllerProvider(widget.shopId).notifier);

  Future<void> _buy(ShopItem item, List<CharacterSummary> mine) async {
    final id = await buyFromShop(
      context,
      ref,
      shop: _shop,
      campaignId: widget.campaignId,
      item: item,
      buyer: buyerOf(mine, _characterId),
    );
    if (id != null && mounted) setState(() => _characterId = id);
  }

  Future<void> _addItem() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => ShopItemAddPage(campaignId: widget.campaignId, shopId: widget.shopId),
    ),
  );

  Future<void> _addFromCatalog() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => ShopCatalogAddPage(campaignId: widget.campaignId, shopId: widget.shopId),
    ),
  );

  void _openDetail(ShopItem item) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => EffectiveItemPage(campaignId: widget.campaignId, effective: item.effective),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final shop = ref.watch(shopControllerProvider(widget.shopId));
    final campaign = ref.watch(campaignDetailControllerProvider(widget.campaignId)).value;
    final isDm = campaign?.myRole.isAtLeastDm ?? false;
    final system = ref.watch(campaignSystemUiProvider(widget.campaignId));
    final auth = ref.watch(authControllerProvider);
    final myUserId = auth is AuthSignedIn ? auth.user.id : '';
    final mine = [
      for (final c
          in ref.watch(campaignCharactersControllerProvider(widget.campaignId)).value ??
              const <CharacterSummary>[])
        if (c.ownerUserId == myUserId) c,
    ];

    return AlertScreenMarker(
      screen: AlertScreens.shops(widget.campaignId),
      child: Scaffold(
        appBar: fittingTitleAppBar(
          context,
          title: shop.value?.name ?? l.shopDefaultTitle,
          titleKey: const Key('shop-title'),
          actionCount: isDm && shop.hasValue ? 3 : 1,
          actions: [
            IconButton(
              key: const Key('shop-transactions'),
              tooltip: l.transactionsTitle,
              onPressed: () => context.push(AppRoutes.transactions(widget.campaignId)),
              icon: const Icon(Icons.receipt_long_outlined),
            ),
            if (isDm && shop.hasValue)
              OfflineAware(
                builder: (context, canWrite) => IconButton(
                  key: const Key('shop-add-catalog'),
                  tooltip: l.shopAddFromCatalog,
                  onPressed: canWrite ? _addFromCatalog : null,
                  icon: const Icon(Icons.playlist_add),
                ),
              ),
            if (isDm && shop.hasValue)
              PopupMenuButton<String>(
                key: const Key('shop-menu'),
                onSelected: (value) => value == 'edit'
                    ? editShop(context, _shop, shop.requireValue)
                    : deleteShop(context, _shop, shop.requireValue),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text(l.shopEditTitle)),
                  PopupMenuItem(value: 'delete', child: Text(l.shopDeleteTitle)),
                ],
              ),
          ],
        ),
        floatingActionButton: isDm && shop.hasValue
            ? OfflineAwareFab(
                fabKey: const Key('shop-add-item'),
                onPressed: _addItem,
                icon: const Icon(Icons.add),
                label: Text(l.shopAddItem),
              )
            : null,
        body: OfflineBannerLayout(
          scopes: [staleTree(ShopsRepository.shopPath(widget.shopId))],
          child: shop.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ItemsErrorView(
              error: error,
              byStatus: {404: l.shopMissing},
              onRetry: () => ref.invalidate(shopControllerProvider(widget.shopId)),
            ),
            data: (data) => ShopBody(
              system: system,
              shop: data,
              isDm: isDm,
              mine: mine,
              characterId: _characterId,
              onBuyer: (id) => setState(() => _characterId = id),
              onBuy: (item) => _buy(item, mine),
              onSetOpen: (open) => setShopOpen(context, _shop, open),
              onEditItem: (item) => editShopItem(context, _shop, widget.campaignId, item),
              onRemoveItem: (item) => removeShopItem(context, _shop, item),
              onOpenDetail: _openDetail,
            ),
          ),
        ),
      ),
    );
  }
}
