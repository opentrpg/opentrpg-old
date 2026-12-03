import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/typography.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../core/ui/money_tap.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import 'stash_items_list.dart';
import '../../../core/theme/row_icon.dart';

enum _StashAction { edit, giveTo, remove }

class StashContent extends StatelessWidget {
  const StashContent({
    super.key,
    required this.system,
    required this.stash,
    required this.isDm,
    required this.canTake,
    required this.onAdjustGold,
    required this.onSplitGold,
    required this.onPlayersCanTake,
    required this.onTake,
    required this.onGiveTo,
    required this.onEdit,
    required this.onRemove,
  });

  final GameSystemUi system;
  final PartyStash stash;
  final bool isDm;
  final bool canTake;
  final VoidCallback onAdjustGold;
  final VoidCallback onSplitGold;
  final ValueChanged<bool> onPlayersCanTake;
  final ValueChanged<StashItem> onTake;
  final ValueChanged<StashItem> onGiveTo;
  final ValueChanged<StashItem> onEdit;
  final ValueChanged<StashItem> onRemove;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final currency = system.currencyTerm(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (system.usesMoney)
          Row(
            children: [
              const AppIcon(AppIcons.coins, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: MoneyTap(
                    minorUnits: stash.money,
                    system: system,
                    child: Text(
                      system.formatMoney(stash.money),
                      key: const Key('stash-gold'),
                      style: theme.textTheme.titleSmall?.merge(AppTypography.numeric),
                    ),
                  ),
                ),
              ),
              if (isDm) ...[
                OfflineAware(
                  builder: (context, canWrite) => IconButton(
                    key: const Key('stash-gold-add'),
                    tooltip: strings.sessionStashMoneyAdd(currency.noun, currency.capitalized),
                    onPressed: canWrite ? onAdjustGold : null,
                    icon: const AppIcon(AppIcons.coins),
                  ),
                ),
                OfflineAware(
                  builder: (context, canWrite) => IconButton(
                    key: const Key('stash-gold-split'),
                    tooltip: strings.sessionStashSplitTitle(currency.noun, currency.capitalized),
                    onPressed: canWrite && stash.money > 0 ? onSplitGold : null,
                    icon: const AppIcon(AppIcons.users),
                  ),
                ),
              ],
            ],
          ),
        if (isDm)
          OfflineAware(
            builder: (context, canWrite) => SwitchListTile(
              key: const Key('stash-players-can-take'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(strings.sessionStashPlayersTake),
              value: stash.playersCanTakeFromStash,
              onChanged: canWrite ? onPlayersCanTake : null,
            ),
          ),
        if (stash.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              strings.sessionStashEmpty,
              key: const Key('stash-empty'),
              style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
            ),
          ),
        if (stash.items.isNotEmpty)
          StashItemsList(
            system: system,
            items: stash.items,
            tileOf: (item) => _stashTile(context, item),
          ),
      ],
    );
  }

  Widget _stashTile(BuildContext context, StashItem item) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final details = [
      system.itemCategoryLabel(item.item.category),
      if (item.charges != null)
        strings.sessionStashCharges(item.charges!, item.chargesMax ?? item.charges!),
      ?item.notes,
    ].join(' · ');
    return ListTile(
      key: Key('stash-item-${item.id}'),
      contentPadding: EdgeInsets.zero,
      leading: RowIcon(
        system.itemCategoryIcon(item.item.category, subcategory: item.item.subcategory),
      ),
      title: Text(item.item.name),
      subtitle: Text(details),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '×${item.quantity}',
            key: Key('stash-qty-${item.id}'),
            style: theme.textTheme.titleSmall,
          ),
          if (isDm)
            OfflineAware(
              builder: (context, canWrite) => PopupMenuButton<_StashAction>(
                key: Key('stash-menu-${item.id}'),
                enabled: canWrite,
                onSelected: (action) => switch (action) {
                  _StashAction.edit => onEdit(item),
                  _StashAction.giveTo => onGiveTo(item),
                  _StashAction.remove => onRemove(item),
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: _StashAction.edit, child: Text(strings.sessionStashEdit)),
                  PopupMenuItem(
                    value: _StashAction.giveTo,
                    child: Text(strings.sessionStashGiveTitle),
                  ),
                  PopupMenuItem(
                    value: _StashAction.remove,
                    child: Text(strings.sessionStashRemove),
                  ),
                ],
              ),
            )
          else if (canTake) ...[
            const SizedBox(width: 8),
            OfflineAware(
              builder: (context, canWrite) => FilledButton.tonal(
                key: Key('stash-take-${item.id}'),
                style: tonalButtonStyle(context),
                onPressed: canWrite ? () => onTake(item) : null,
                child: Text(strings.sessionStashTake),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
