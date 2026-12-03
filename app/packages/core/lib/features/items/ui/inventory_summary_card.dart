import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/theme/typography.dart';
import '../../../core/ui/money_tap.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import '../domain/items_format.dart';

class InventorySummaryCard extends StatelessWidget {
  const InventorySummaryCard({
    super.key,
    required this.system,
    required this.inventory,
    required this.overweight,
    required this.onEditMoney,
  });

  final GameSystemUi system;
  final Inventory inventory;
  final bool overweight;
  final VoidCallback onEditMoney;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final limits = system.inventoryLimits(inventory);
    final capacity = limits.carryCapacity;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (system.usesMoney)
              Row(
                children: [
                  const Icon(Icons.savings_outlined),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: MoneyTap(
                        minorUnits: inventory.money,
                        system: system,
                        child: Text(
                          system.formatMoney(inventory.money),
                          key: const Key('inventory-money'),
                          style: theme.textTheme.titleMedium?.merge(
                            AppTypography.numeric.copyWith(
                              fontWeight: FontWeight.w700,
                              fontVariations: const [FontVariation.weight(700)],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  OfflineAware(
                    builder: (context, canWrite) => IconButton(
                      key: const Key('inventory-money-edit'),
                      tooltip: l.inventoryMoneyEdit,
                      onPressed: !canWrite ? null : onEditMoney,
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ),
                ],
              ),
            Text(
              capacity == null
                  ? l.inventoryWeightOnly(system.formatWeight(inventory.totalWeight))
                  : l.inventoryWeight(
                      formatPlainNumber(inventory.totalWeight),
                      system.formatWeight(capacity),
                    ),
              key: const Key('inventory-weight'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: overweight ? theme.colorScheme.error : null,
              ),
            ),
            if (system.maxBoundItems > 0)
              Text(
                system.bindingLabel(
                  BindingText.summary,
                  count: limits.boundCount,
                  max: system.maxBoundItems,
                ),
                key: const Key('inventory-bound'),
                style: theme.textTheme.bodyMedium,
              ),
          ],
        ),
      ),
    );
  }
}
