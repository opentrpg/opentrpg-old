import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/cache/stale_data.dart';
import '../../../core/characters/models.dart' show CharacterSummary;
import '../../../core/router/app_router.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../core/theme/icons.dart';
import '../../../core/ui/app_message.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/fitting_app_bar.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../characters/data/characters_controller.dart';
import '../data/items_controllers.dart';
import '../data/models.dart';
import '../data/shops_repository.dart';
import 'effective_item_page.dart';
import 'item_composer.dart';
import 'item_feedback.dart';
import 'shop_catalog_page.dart';
import 'shop_dialogs.dart';

const _shopMissing = 'La tienda no está disponible.';
const _shopClosed = 'La tienda está cerrada';

/// One shop: its items with prices and stock, the buy flow for players and the
/// management tools (open/closed, edit, items) for DMs.
class ShopPage extends ConsumerStatefulWidget {
  const ShopPage({super.key, required this.campaignId, required this.shopId});

  final String campaignId;
  final String shopId;

  @override
  ConsumerState<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends ConsumerState<ShopPage> {
  /// Character who buys, picked in the header ("Compras con …") or used in
  /// the last purchase; its money is shown in the header.
  String? _characterId;

  ShopController get _shop => ref.read(shopControllerProvider(widget.shopId).notifier);

  Future<void> _buy(Shop shop, ShopItem item, List<CharacterSummary> mine) async {
    final buyer = buyerOf(mine, _characterId);
    if (buyer == null) {
      showAppMessage(context, 'No tienes personajes en esta campaña para comprar.');
      return;
    }
    // The buyer is the one of the header: the dialog only asks the quantity.
    final choice = await showDialog<BuyChoice>(
      context: context,
      builder: (_) => BuyDialog(item: item, characters: [buyer]),
    );
    if (choice == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    TradeResult? result;
    final done = await runItemAction(
      context,
      () async {
        result = await _shop.buy(
          characterId: choice.characterId,
          shopItemId: item.id,
          quantity: choice.quantity,
        );
      },
      errors: const {
        400: 'No tienes suficiente dinero o no hay stock suficiente.',
        403: 'Ese personaje no es tuyo.',
        404: _shopMissing,
        409: _shopClosed,
      },
    );
    if (!done || !mounted) return;
    setState(() => _characterId = choice.characterId);
    final total = result?.transaction.totalCp ?? item.priceCp * choice.quantity;
    showAppMessageWith(
      messenger,
      'Compra realizada: ${item.effective.name} ×${choice.quantity} por '
      '${ref.read(campaignSystemUiProvider(widget.campaignId)).formatPrice(total)}.',
    );
  }

  Future<void> _setOpen(bool open) => runItemAction(
    context,
    () => _shop.edit(ShopPatch(isOpen: open)),
    success: open ? 'Tienda abierta.' : 'Tienda cerrada.',
  );

  Future<void> _editShop(Shop shop) async {
    final data = await showDialog<ShopFormData>(
      context: context,
      builder: (_) => ShopFormDialog(title: 'Editar tienda', initial: shop),
    );
    if (data == null || !mounted) return;
    await runItemAction(
      context,
      () => _shop.edit(
        ShopPatch(
          name: data.name,
          description: data.description ?? '',
          buybackPercent: data.buybackPercent,
        ),
      ),
      success: 'Tienda actualizada.',
    );
  }

  Future<void> _deleteShop(Shop shop) async {
    final confirmed = await confirmAction(
      context,
      title: 'Eliminar tienda',
      message: '¿Seguro que quieres eliminar "${shop.name}"? No se puede deshacer.',
      confirmLabel: 'Eliminar',
    );
    if (!confirmed || !mounted) return;
    final router = GoRouter.of(context);
    final done = await runItemAction(context, () => _shop.delete(), success: 'Tienda eliminada.');
    if (done && router.canPop()) router.pop();
  }

  Future<void> _editItem(ShopItem item) async {
    final patch = await showDialog<ShopItemPatch>(
      context: context,
      builder: (_) => ShopItemDialog(campaignId: widget.campaignId, item: item),
    );
    if (patch == null || !mounted) return;
    await runItemAction(
      context,
      () => _shop.updateItem(item.id, patch),
      success: 'Objeto actualizado.',
    );
  }

  Future<void> _removeItem(ShopItem item) async {
    final confirmed = await confirmAction(
      context,
      title: 'Quitar objeto',
      message: '¿Quitar "${item.effective.name}" de la tienda?',
      confirmLabel: 'Quitar',
    );
    if (!confirmed || !mounted) return;
    await runItemAction(
      context,
      () => _shop.removeItem(item.id),
      success: 'Objeto quitado de la tienda.',
    );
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

    return Scaffold(
      appBar: fittingTitleAppBar(
        context,
        title: shop.value?.name ?? 'Tienda',
        titleKey: const Key('shop-title'),
        actionCount: isDm && shop.hasValue ? 3 : 1,
        actions: [
          IconButton(
            key: const Key('shop-transactions'),
            tooltip: 'Transacciones',
            onPressed: () => context.push(AppRoutes.transactions(widget.campaignId)),
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          if (isDm && shop.hasValue)
            OfflineAware(
              builder: (context, canWrite) => IconButton(
                key: const Key('shop-add-catalog'),
                tooltip: 'Añadir del catálogo',
                onPressed: canWrite ? _addFromCatalog : null,
                icon: const Icon(Icons.playlist_add),
              ),
            ),
          if (isDm && shop.hasValue)
            PopupMenuButton<String>(
              key: const Key('shop-menu'),
              onSelected: (value) =>
                  value == 'edit' ? _editShop(shop.requireValue) : _deleteShop(shop.requireValue),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Editar tienda')),
                PopupMenuItem(value: 'delete', child: Text('Eliminar tienda')),
              ],
            ),
        ],
      ),
      floatingActionButton: isDm && shop.hasValue
          ? OfflineAwareFab(
              fabKey: const Key('shop-add-item'),
              onPressed: _addItem,
              icon: const Icon(Icons.add),
              label: const Text('Añadir objeto'),
            )
          : null,
      body: OfflineBannerLayout(
        scopes: [staleTree(ShopsRepository.shopPath(widget.shopId))],
        child: shop.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ItemsErrorView(
            error: error,
            byStatus: const {404: _shopMissing},
            onRetry: () => ref.invalidate(shopControllerProvider(widget.shopId)),
          ),
          data: (data) => _ShopBody(
            system: system,
            shop: data,
            isDm: isDm,
            mine: mine,
            characterId: _characterId,
            onBuyer: (id) => setState(() => _characterId = id),
            onBuy: (item) => _buy(data, item, mine),
            onSetOpen: _setOpen,
            onEditItem: _editItem,
            onRemoveItem: _removeItem,
            onOpenDetail: _openDetail,
          ),
        ),
      ),
    );
  }
}

/// The character who buys: the one picked ([characterId]), or the first of
/// the user's characters in the campaign ([mine]); null without any.
CharacterSummary? buyerOf(List<CharacterSummary> mine, String? characterId) =>
    mine.where((c) => c.id == characterId).firstOrNull ?? mine.firstOrNull;

class _ShopBody extends ConsumerWidget {
  const _ShopBody({
    required this.system,
    required this.shop,
    required this.isDm,
    required this.mine,
    required this.characterId,
    required this.onBuyer,
    required this.onBuy,
    required this.onSetOpen,
    required this.onEditItem,
    required this.onRemoveItem,
    required this.onOpenDetail,
  });

  final GameSystemUi system;
  final Shop shop;
  final bool isDm;
  final List<CharacterSummary> mine;
  final String? characterId;
  final ValueChanged<String> onBuyer;
  final ValueChanged<ShopItem> onBuy;
  final ValueChanged<bool> onSetOpen;
  final ValueChanged<ShopItem> onEditItem;
  final ValueChanged<ShopItem> onRemoveItem;
  final ValueChanged<ShopItem> onOpenDetail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    // The character who buys: the one picked in the header (or of the last
    // purchase), or the first of the user's characters in the campaign.
    final buyer = buyerOf(mine, characterId);
    final money = buyer == null
        ? null
        : ref.watch(inventoryControllerProvider(buyer.id)).value?.copperPieces;
    final description = shop.description;

    final list = ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (description != null && description.isNotEmpty) Text(description),
              const SizedBox(height: 4),
              Text(
                'Recompra ${shop.buybackPercent} %',
                key: const Key('shop-buyback-label'),
                style: theme.textTheme.bodySmall,
              ),
              if (!shop.isOpen)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Chip(
                    key: Key('shop-closed-chip'),
                    label: Text('Cerrada'),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
        ),
        if (isDm)
          SwitchListTile(
            key: const Key('shop-open-switch'),
            title: const Text('Tienda abierta'),
            value: shop.isOpen,
            onChanged: onSetOpen,
          ),
        if (shop.items.isEmpty)
          EmptyState(
            key: const Key('shop-empty'),
            icon: AppIcons.treasure,
            title: 'Esta tienda no tiene objetos',
            message: isDm
                ? 'Añade objetos del catálogo o crea uno con "Añadir objeto".'
                : 'Cuando el DM ponga objetos a la venta, los verás aquí.',
          ),
        for (final item in shop.items)
          _ShopItemTile(
            item: item,
            system: system,
            isDm: isDm,
            canBuy: !isDm || mine.isNotEmpty,
            shopOpen: shop.isOpen,
            buyerName: buyer?.name,
            money: money,
            // What the buyer is missing to pay for one, or null when it can
            // (or its money is not known yet: the server has the last word).
            missing: money == null || item.priceCp <= money ? null : item.priceCp - money,
            onBuy: onBuy,
            onEdit: onEditItem,
            onRemove: onRemoveItem,
            onOpenDetail: onOpenDetail,
          ),
      ],
    );

    if (buyer == null) return list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Fixed header: the money of the character who buys, always in view.
        DecoratedBox(
          key: const Key('shop-money-header'),
          decoration: BoxDecoration(
            color: tokens.stone,
            border: Border(bottom: BorderSide(color: tokens.rune.withValues(alpha: 0.8))),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: 'Tienes '),
                      TextSpan(
                        text: money == null ? '…' : system.formatMoney(money),
                        style: AppTypography.numeric,
                      ),
                    ],
                  ),
                  key: const Key('shop-money'),
                  style: theme.textTheme.bodyLarge?.copyWith(color: tokens.bone),
                ),
                if (mine.length > 1) _BuyerPicker(mine: mine, buyer: buyer, onChanged: onBuyer),
              ],
            ),
          ),
        ),
        Expanded(child: list),
      ],
    );
  }
}

/// "Compras con [Brenna ▾]": the character who buys, when the user has several
/// in the campaign. Picking another one recomputes what each row can buy.
class _BuyerPicker extends StatelessWidget {
  const _BuyerPicker({required this.mine, required this.buyer, required this.onChanged});

  final List<CharacterSummary> mine;
  final CharacterSummary buyer;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text('Compras con ', style: theme.textTheme.bodyMedium),
        Flexible(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              key: const Key('shop-buyer'),
              value: buyer.id,
              isExpanded: true,
              style: controlTextStyle(context),
              items: [
                for (final c in mine)
                  DropdownMenuItem(
                    key: Key('shop-buyer-${c.id}'),
                    value: c.id,
                    child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (id) {
                if (id != null && id != buyer.id) onChanged(id);
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// A row of the shop: name, price (tabular figures) and stock, and a tonal
/// "Comprar". An item the buyer cannot pay for stays in the list, dimmed,
/// with what is missing, and its "Comprar" disabled: a tap on it explains
/// why (the buyer is picked in the header).
class _ShopItemTile extends StatelessWidget {
  const _ShopItemTile({
    required this.item,
    required this.system,
    required this.isDm,
    required this.canBuy,
    required this.shopOpen,
    required this.buyerName,
    required this.money,
    required this.missing,
    required this.onBuy,
    required this.onEdit,
    required this.onRemove,
    required this.onOpenDetail,
  });

  final ShopItem item;
  final GameSystemUi system;
  final bool isDm;
  final bool canBuy;
  final bool shopOpen;
  final String? buyerName;
  final int? money;
  final int? missing;
  final ValueChanged<ShopItem> onBuy;
  final ValueChanged<ShopItem> onEdit;
  final ValueChanged<ShopItem> onRemove;
  final ValueChanged<ShopItem> onOpenDetail;

  /// "Comprar" (or "Agotado"); disabled when the buyer cannot pay for one
  /// ([short]), and then a tap on it says why.
  Widget _buyButton(BuildContext context, int? short) {
    final button = FilledButton.tonal(
      key: Key('shop-buy-${item.id}'),
      style: tonalButtonStyle(context),
      onPressed: item.soldOut || !shopOpen || short != null ? null : () => onBuy(item),
      child: Text(item.soldOut ? 'Agotado' : 'Comprar'),
    );
    final have = money;
    if (short == null || have == null) return button;
    final who = buyerName ?? 'Tu personaje';
    return Tooltip(
      key: Key('shop-buy-why-${item.id}'),
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 4),
      message:
          '$who tiene ${system.formatMoney(have)} y esto cuesta '
          '${system.formatPrice(item.priceCp)}: le faltan '
          '${system.formatShortfall(short, item.priceCp)}.',
      child: button,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final short = item.soldOut ? null : missing;
    Widget faded(Widget child) => short == null ? child : Opacity(opacity: 0.6, child: child);
    return ListTile(
      key: Key('shop-item-${item.id}'),
      onTap: () => onOpenDetail(item),
      title: faded(
        Text(
          system.itemDisplayName(
            item.effective.name,
            index: item.effective.index,
            raw: item.effective.raw,
          ),
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          faded(
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: system.formatPrice(item.priceCp), style: AppTypography.numeric),
                  TextSpan(text: ' · ${item.isUnlimited ? 'Stock ∞' : 'Stock ${item.stock}'}'),
                ],
              ),
              key: Key('shop-item-info-${item.id}'),
            ),
          ),
          if (short != null)
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Te faltan '),
                  TextSpan(
                    // In the unit of the price, rounded up; a coin never
                    // parts from its amount ("263 po" on one line).
                    text: system
                        .formatShortfall(short, item.priceCp)
                        .replaceAllMapped(RegExp(r'(\d) '), (m) => '${m[1]} '),
                    style: AppTypography.numeric,
                  ),
                ],
              ),
              key: Key('shop-item-short-${item.id}'),
              style: theme.textTheme.bodySmall?.copyWith(color: context.tokens.boneMuted),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canBuy) _buyButton(context, short),
          if (isDm)
            PopupMenuButton<String>(
              key: Key('shop-item-menu-${item.id}'),
              onSelected: (value) => value == 'edit' ? onEdit(item) : onRemove(item),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Editar')),
                PopupMenuItem(value: 'remove', child: Text('Quitar')),
              ],
            ),
        ],
      ),
    );
  }
}

/// DM page to add an item to a shop: template plus overrides (or from
/// scratch), price in gp and stock.
class ShopItemAddPage extends ConsumerWidget {
  const ShopItemAddPage({super.key, required this.campaignId, required this.shopId});

  final String campaignId;
  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Añadir a la tienda')),
      body: ItemComposer(
        campaignId: campaignId,
        mode: ComposerMode.shop,
        submitLabel: 'Añadir a la tienda',
        onSubmit: (item) async {
          final done = await runItemAction(
            context,
            () => ref
                .read(shopControllerProvider(shopId).notifier)
                .addItem(
                  ShopItemInput(
                    templateId: item.templateId,
                    overrides: item.overrides,
                    priceCp: item.priceCp,
                    stock: item.stock,
                  ),
                ),
            success: 'Objeto añadido a la tienda.',
          );
          if (done && context.mounted) Navigator.of(context).pop();
          return done;
        },
      ),
    );
  }
}
