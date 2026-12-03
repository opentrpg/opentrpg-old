import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';

PreferredSizeWidget shopCatalogAppBar(
  BuildContext context, {
  required int count,
  required List<ShopPreset> presets,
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
          for (final p in presets)
            PopupMenuItem(key: Key('shop-preset-${p.id}'), value: p, child: Text(p.label)),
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
