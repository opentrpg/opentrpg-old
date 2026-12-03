import 'package:flutter/material.dart';

import '../../../l10n/core_l10n.dart';
import 'shop_catalog_labels.dart';
import 'shop_presets.dart';

PreferredSizeWidget shopCatalogAppBar(
  BuildContext context, {
  required int count,
  required ValueChanged<ShopPreset> onPreset,
  required VoidCallback onClear,
}) {
  final l = context.l10n;
  return AppBar(
    title: Text(l.shopAddFromCatalog),
    actions: [
      PopupMenuButton<ShopPreset>(
        key: const Key('shop-catalog-presets'),
        tooltip: l.shopCatalogPresets,
        icon: const Icon(Icons.storefront_outlined),
        onSelected: onPreset,
        itemBuilder: (_) => [
          for (final p in ShopPreset.values)
            PopupMenuItem(
              key: Key('shop-preset-${p.name}'),
              value: p,
              child: Text(shopPresetLabel(l, p)),
            ),
        ],
      ),
      if (count > 0)
        IconButton(
          key: const Key('shop-catalog-clear'),
          tooltip: l.shopCatalogClearSelection,
          icon: const Icon(Icons.deselect),
          onPressed: onClear,
        ),
    ],
  );
}

class ShopCatalogSubmitBar extends StatelessWidget {
  const ShopCatalogSubmitBar({
    super.key,
    required this.count,
    required this.busy,
    required this.onSubmit,
  });

  final int count;
  final bool busy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          key: const Key('shop-catalog-submit'),
          onPressed: count == 0 || busy ? null : onSubmit,
          icon: const Icon(Icons.add_shopping_cart),
          label: Text(switch (count) {
            0 => l.shopCatalogSubmitNone,
            1 => l.shopCatalogSubmitOne,
            _ => l.shopCatalogSubmitMany(count),
          }),
        ),
      ),
    );
  }
}
